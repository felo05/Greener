part of 'plant_chat_cubit.dart';

enum ChatMessageKind {
  /// What the user sent.
  user,

  /// The AI's Markdown answer.
  assistant,

  /// The AI declined: the message wasn't about plants.
  offTopic,

  /// The message couldn't be answered; [ChatMessage.text] is an
  /// `errors.*` translation key.
  error,
}

@immutable
class ChatMessage extends Equatable {
  const ChatMessage.user(this.text, {this.imagePath})
      : kind = ChatMessageKind.user;
  const ChatMessage.assistant(this.text)
      : kind = ChatMessageKind.assistant,
        imagePath = null;
  const ChatMessage.offTopic()
      : kind = ChatMessageKind.offTopic,
        text = '',
        imagePath = null;
  const ChatMessage.error(this.text)
      : kind = ChatMessageKind.error,
        imagePath = null;

  final ChatMessageKind kind;
  final String text;

  /// A photo sent with a user message.
  final String? imagePath;

  bool get isUser => kind == ChatMessageKind.user;
  bool get isError => kind == ChatMessageKind.error;

  @override
  List<Object?> get props => [kind, text, imagePath];
}

@immutable
class PlantChatState extends Equatable {
  const PlantChatState({this.messages = const [], this.sending = false});

  /// Oldest first.
  final List<ChatMessage> messages;

  /// A reply is on its way; new messages wait for it.
  final bool sending;

  PlantChatState copyWith({List<ChatMessage>? messages, bool? sending}) =>
      PlantChatState(
        messages: messages ?? this.messages,
        sending: sending ?? this.sending,
      );

  @override
  List<Object?> get props => [messages, sending];
}
