import 'dart:convert';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:flutter_gemini/flutter_gemini.dart';

import '../error/failure.dart';
import '../interface/i_ai_service.dart';

/// [IAiService] backed by Google Gemini. All prompts live here.
class GeminiAiService implements IAiService {
  GeminiAiService(this._gemini);

  final Gemini _gemini;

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

  @override
  Future<Map<String, dynamic>> getPlantCareSchedule(String? plantName) async {
    try {
      final response = await _gemini.prompt(parts: [
        Part.text(
            "For $plantName, provide the average sunlight duration in hours and the average watering period as a JSON object in the following format: {sunlight_duration: number, average_watering_period: {value: number, unit: times per [day/week]}}. Return only the JSON object without any additional text or formatting.")
      ]);
      final parsed = _extractJsonObject(response?.output);
      if (parsed != null &&
          parsed['sunlight_duration'] is num &&
          parsed['average_watering_period'] is Map) {
        return parsed;
      }
    } catch (_) {
      // Fall through to defaults.
    }
    return Map<String, dynamic>.from(_defaultCareSchedule);
  }

  @override
  Future<Either<Failure, String>> analyzePlantDisease(Uint8List image) async {
    try {
      final response = await _gemini.prompt(parts: [
        Part.uint8List(image),
        Part.text(_diseasePrompt),
      ]);
      final output = response?.output;
      if (output == null || output.trim().isEmpty) {
        return const Left(ServerFailure('No response from the AI service'));
      }
      return Right(output);
    } catch (e) {
      return Left(mapExceptionToFailure(e,
          fallbackMessage: 'Could not analyze the image, please try again'));
    }
  }

  /// Pulls the first `{...}` block out of a model reply, tolerating ```json
  /// fences or leading/trailing prose.
  Map<String, dynamic>? _extractJsonObject(String? text) {
    if (text == null) return null;
    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');
    if (start == -1 || end <= start) return null;
    final decoded = jsonDecode(text.substring(start, end + 1));
    return decoded is Map<String, dynamic> ? decoded : null;
  }
}
