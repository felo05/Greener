import 'dart:io';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/ai_service/i_ai_service.dart';
import '../../../core/utils/failure.dart';

part 'plant_chat_state.dart';

/// Holds a plant-only chat with the AI: the messages shown, and whether a
/// reply is on its way.
class PlantChatCubit extends Cubit<PlantChatState> {
  PlantChatCubit(this._ai)
      : _chat = _ai.startPlantChat(),
        super(const PlantChatState());

  final IAiService _ai;
  IPlantChat _chat;

  /// The last message sent, so a failed one can be retried.
  _Request? _lastRequest;

  /// Bumped by [clear], so a reply to a cleared chat is dropped.
  int _generation = 0;

  /// Sends a question typed by the user, or picked from the suggestions.
  Future<void> ask(String text, {String languageCode = 'en'}) {
    final question = text.trim();
    if (question.isEmpty) return Future.value();
    return _send(_Request(question, languageCode: languageCode));
  }

  /// Sends the photo at [imagePath]. With a [task], the AI gets that task's
  /// ready-made prompt and [text] is only what the chat shows; without one,
  /// [text] is the question about the photo.
  Future<void> askAboutPhoto(String imagePath,
      {required String text,
      PlantPhotoTask? task,
      String languageCode = 'en'}) {
    return _send(_Request(text.trim(),
        imagePath: imagePath, task: task, languageCode: languageCode));
  }

  /// Sends the last message again after it failed.
  Future<void> retry() async {
    final request = _lastRequest;
    if (request == null || state.sending) return;
    final messages = [...state.messages];
    // Drop the error and the question; sending again puts the question back.
    if (messages.isNotEmpty && messages.last.isError) messages.removeLast();
    if (messages.isNotEmpty && messages.last.isUser) messages.removeLast();
    emit(state.copyWith(messages: messages));
    await _send(request);
  }

  /// Starts over with an empty chat; the AI forgets the conversation too.
  void clear() {
    _generation++;
    _chat = _ai.startPlantChat();
    _lastRequest = null;
    emit(const PlantChatState());
  }

  Future<void> _send(_Request request) async {
    if (state.sending) return;
    _lastRequest = request;
    final generation = _generation;
    emit(PlantChatState(
      messages: [
        ...state.messages,
        ChatMessage.user(request.text, imagePath: request.imagePath),
      ],
      sending: true,
    ));

    final Either<Failure, PlantChatReply> result;
    final imagePath = request.imagePath;
    if (imagePath == null) {
      result =
          await _chat.send(request.text, languageCode: request.languageCode);
    } else {
      final Uint8List bytes;
      try {
        bytes = await File(imagePath).readAsBytes();
      } on FileSystemException {
        return _finish(
            generation, const ChatMessage.error('errors.read_photo_failed'));
      }
      final image = bytes;
      final task = request.task;
      result = task == null
          ? await _chat.send(request.text,
              image: image, languageCode: request.languageCode)
          : await _chat.sendPhotoTask(image, task,
              languageCode: request.languageCode);
    }

    _finish(
      generation,
      result.fold(
        (failure) => ChatMessage.error(failure.message),
        (reply) => reply.offTopic
            ? const ChatMessage.offTopic()
            : ChatMessage.assistant(reply.text),
      ),
    );
  }

  void _finish(int generation, ChatMessage reply) {
    if (isClosed || generation != _generation) return;
    if (!reply.isError) _lastRequest = null;
    emit(PlantChatState(messages: [...state.messages, reply]));
  }
}

class _Request {
  const _Request(this.text,
      {this.imagePath, this.task, required this.languageCode});

  final String text;
  final String? imagePath;
  final PlantPhotoTask? task;
  final String languageCode;
}
