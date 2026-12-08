import 'dart:typed_data';

import 'package:dartz/dartz.dart';

import 'package:greener/core/utils/failure.dart';

abstract class IAiService {
  /// Average sunlight hours and watering period for a plant, shaped as
  /// `{sunlight_duration: num, average_watering_period: {value: num, unit: String}}`.
  ///
  /// Never fails: falls back to sensible defaults when the AI is unavailable
  /// or returns something unparsable.
  Future<Map<String, dynamic>> getPlantCareSchedule(String? plantName);

  /// Markdown diagnosis (disease, cause, prevention, treatment) for a photo of
  /// a diseased plant, written in the language with [languageCode] ('en',
  /// 'ar').
  Future<Either<Failure, String>> analyzePlantDisease(Uint8List image,
      {String languageCode = 'en'});
}
