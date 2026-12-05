import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart';

import '../error/failure.dart';
import '../interface/i_ai_service.dart';

/// [IAiService] backed by Gemini through Firebase AI Logic.
///
/// Requests go through Firebase, so no Gemini API key ships in the app.
/// Firebase decides which project is billed, and can be protected with App
/// Check. All prompts live here.
class GeminiAiService implements IAiService {
  GeminiAiService(this._ai);

  final FirebaseAI _ai;

  /// Fast, inexpensive multimodal model; text and image input.
  static const String _model = 'gemini-3.5-flash-lite';

  static const Map<String, dynamic> _defaultCareSchedule = {
    'sunlight_duration': 6,
    'average_watering_period': {'value': 2, 'unit': 'times per week'},
  };

  static const String _diseasePrompt =
      "Analyze this image of a diseased plant and provide the following information:\n"
      "1- Identify the disease or pest affecting the plant.\n"
      "2- Explain the cause of the disease (e.g., fungal, bacterial, viral, or pest infestation).\n"
      "3- Recommend effective prevention methods to protect similar plants from this issue.\n"
      "4- Provide detailed treatment options, including organic and chemical solutions, to restore plant health.";

  /// Structured output: the model must return JSON matching this schema, so
  /// there's no need to strip code fences or prose from the reply.
  late final GenerativeModel _careModel = _ai.generativeModel(
    model: _model,
    generationConfig: GenerationConfig(
      responseMimeType: 'application/json',
      responseSchema: Schema.object(properties: {
        'sunlight_duration': Schema.number(
            description: 'Average hours of direct sunlight per day'),
        'average_watering_period': Schema.object(properties: {
          'value': Schema.number(),
          'unit': Schema.enumString(
              enumValues: ['times per day', 'times per week']),
        }),
      }),
    ),
  );

  late final GenerativeModel _diseaseModel =
      _ai.generativeModel(model: _model);

  @override
  Future<Map<String, dynamic>> getPlantCareSchedule(String? plantName) async {
    if (plantName == null || plantName.trim().isEmpty) {
      return Map<String, dynamic>.from(_defaultCareSchedule);
    }
    try {
      final response = await _careModel.generateContent([
        Content.text('For the plant "$plantName", give the average sunlight '
            'duration in hours per day and the average watering period.'),
      ]);
      final parsed = parseCareSchedule(response.text);
      if (parsed != null) return parsed;
    } catch (e) {
      debugPrint('Care schedule request failed, using defaults: $e');
    }
    return Map<String, dynamic>.from(_defaultCareSchedule);
  }

  @override
  Future<Either<Failure, String>> analyzePlantDisease(Uint8List image) async {
    try {
      final response = await _diseaseModel.generateContent([
        Content.multi([
          InlineDataPart(imageMimeType(image), image),
          const TextPart(_diseasePrompt),
        ]),
      ]);
      final output = response.text;
      if (output == null || output.trim().isEmpty) {
        return const Left(ServerFailure('No response from the AI service'));
      }
      return Right(output);
    } on QuotaExceeded {
      return const Left(
          ServerFailure('The AI service is busy, please try again later'));
    } on FirebaseAIException catch (e) {
      debugPrint('Firebase AI error: ${e.message}');
      return const Left(
          ServerFailure('Could not analyze the image, please try again'));
    } catch (e) {
      return Left(mapExceptionToFailure(e,
          fallbackMessage: 'Could not analyze the image, please try again'));
    }
  }

  /// Validates the model's JSON reply; returns null if it isn't usable.
  @visibleForTesting
  static Map<String, dynamic>? parseCareSchedule(String? text) {
    if (text == null) return null;
    // Structured output returns bare JSON; still tolerate stray prose.
    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');
    if (start == -1 || end <= start) return null;
    try {
      final decoded = jsonDecode(text.substring(start, end + 1));
      if (decoded is Map<String, dynamic> &&
          decoded['sunlight_duration'] is num &&
          decoded['average_watering_period'] is Map) {
        return decoded;
      }
    } on FormatException {
      return null;
    }
    return null;
  }

  /// MIME type from the file signature; Gemini needs the real type and the
  /// image picker may return JPEG, PNG, WebP or HEIC.
  @visibleForTesting
  static String imageMimeType(Uint8List bytes) {
    bool startsWith(List<int> sig, [int offset = 0]) {
      if (bytes.length < offset + sig.length) return false;
      for (var i = 0; i < sig.length; i++) {
        if (bytes[offset + i] != sig[i]) return false;
      }
      return true;
    }

    if (startsWith([0x89, 0x50, 0x4E, 0x47])) return 'image/png';
    if (startsWith([0x52, 0x49, 0x46, 0x46]) &&
        startsWith([0x57, 0x45, 0x42, 0x50], 8)) {
      return 'image/webp';
    }
    if (startsWith([0x66, 0x74, 0x79, 0x70], 4) &&
        (startsWith([0x68, 0x65, 0x69, 0x63], 8) || // heic
            startsWith([0x68, 0x65, 0x69, 0x78], 8) || // heix
            startsWith([0x6D, 0x69, 0x66, 0x31], 8))) {
      return 'image/heic';
    }
    return 'image/jpeg';
  }
}
