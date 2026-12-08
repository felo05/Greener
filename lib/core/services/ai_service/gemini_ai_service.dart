import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart';

import '../crashlytics_service/i_crashlytics_service.dart';

import '../../utils/failure.dart';
import 'i_ai_service.dart';
import '../../utils/image_mime_type.dart';
import '../crashlytics_service/report_failure.dart';

/// [IAiService] backed by Gemini through Firebase AI Logic.
///
/// Requests go through Firebase, so no Gemini API key ships in the app.
/// Firebase decides which project is billed, and can be protected with App
/// Check. All prompts live here.
class GeminiAiService implements IAiService {
  GeminiAiService(this._ai, this._crashlytics);

  final FirebaseAI _ai;
  final ICrashlyticsService _crashlytics;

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

  static const String _identifyPrompt =
      "Identify the plant in this image and provide the following information:\n"
      "1- Its common name and scientific name, and how confident you are.\n"
      "2- A short description: plant family, origin, and how to recognize it.\n"
      "3- A care guide: light, watering, soil, temperature and humidity.\n"
      "4- Whether it is toxic to people or pets, and any useful growing tips.\n"
      "If the image does not show a plant, say so briefly instead.";

  /// The diagnosis request, asking for the answer in the app's language.
  @visibleForTesting
  static String diseasePrompt(String languageCode) =>
      _inLanguage(_diseasePrompt, languageCode);

  /// The identification request, asking for the answer in the app's language.
  @visibleForTesting
  static String identifyPrompt(String languageCode) =>
      _inLanguage(_identifyPrompt, languageCode);

  static String _inLanguage(String prompt, String languageCode) {
    final language = switch (languageCode) {
      'ar' => 'Arabic',
      _ => 'English',
    };
    return '$prompt\nWrite the whole answer in $language.';
  }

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

  late final GenerativeModel _photoModel = _ai.generativeModel(model: _model);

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
    } catch (e, stack) {
      await _crashlytics.recordNonFatal(e, stack,
          reason: 'Care schedule request failed, using defaults');
    }
    return Map<String, dynamic>.from(_defaultCareSchedule);
  }

  @override
  Future<Either<Failure, String>> analyzePlantDisease(Uint8List image,
          {String languageCode = 'en'}) =>
      _askAboutPhoto(image, diseasePrompt(languageCode),
          reason: 'Disease analysis failed');

  @override
  Future<Either<Failure, String>> identifyPlant(Uint8List image,
          {String languageCode = 'en'}) =>
      _askAboutPhoto(image, identifyPrompt(languageCode),
          reason: 'Plant identification failed');

  /// Sends [image] with [prompt] and returns the model's Markdown reply.
  Future<Either<Failure, String>> _askAboutPhoto(Uint8List image, String prompt,
      {required String reason}) async {
    try {
      final response = await _photoModel.generateContent([
        Content.multi([
          InlineDataPart(imageMimeType(image), image),
          TextPart(prompt),
        ]),
      ]);
      final output = response.text;
      if (output == null || output.trim().isEmpty) {
        return const Left(ServerFailure('errors.ai_no_response'));
      }
      return Right(output);
    } on QuotaExceeded {
      return const Left(ServerFailure('errors.ai_busy'));
    } on FirebaseAIException catch (e, stack) {
      await _crashlytics.recordNonFatal(e, stack, reason: reason);
      return const Left(ServerFailure('errors.ai_failed'));
    } catch (e, stack) {
      return Left(await _crashlytics.reportFailure(e, stack,
          reason: reason, fallbackMessage: 'errors.ai_failed'));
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
}
