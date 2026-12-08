import 'dart:typed_data';

import 'package:dartz/dartz.dart';

import 'package:greener/core/utils/failure.dart';

/// What a photo is sent to the AI for.
enum PlantPhotoTask {
  /// Disease or pest, its cause, prevention and treatment.
  diagnose,

  /// Which plant it is, and how to care for it.
  identify,
}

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

  /// Markdown answer naming the plant in the photo (common and scientific
  /// names) with a short description and care guide, written in the language
  /// with [languageCode] ('en', 'ar').
  Future<Either<Failure, String>> identifyPlant(Uint8List image,
      {String languageCode = 'en'});
}
