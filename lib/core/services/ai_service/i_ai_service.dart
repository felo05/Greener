import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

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

  /// Starts a new plant-only chat with Gemini. Each chat keeps its own
  /// history, so follow-up questions have context.
  IPlantChat startPlantChat();
}

/// A conversation about plants. Messages on other topics are refused.
abstract class IPlantChat {
  /// Sends [text] (and an optional [image]) and returns the reply, written in
  /// the language with [languageCode] ('en', 'ar').
  Future<Either<Failure, PlantChatReply>> send(String text,
      {Uint8List? image, String languageCode = 'en'});

  /// Sends [image] with the ready-made prompt for [task].
  Future<Either<Failure, PlantChatReply>> sendPhotoTask(
      Uint8List image, PlantPhotoTask task,
      {String languageCode = 'en'});
}

/// The AI's answer: Markdown [text], or [offTopic] when the message wasn't
/// about plants and the AI declined to answer it.
class PlantChatReply extends Equatable {
  const PlantChatReply(this.text) : offTopic = false;
  const PlantChatReply.offTopic()
      : text = '',
        offTopic = true;

  final String text;
  final bool offTopic;

  @override
  List<Object?> get props => [text, offTopic];
}
