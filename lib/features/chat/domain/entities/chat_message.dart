import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/error/failure.dart';

part 'chat_message.freezed.dart';

enum MessageRole {
  user,
  assistant,
  system;

  static MessageRole fromName(String name) => MessageRole.values.firstWhere(
    (r) => r.name == name,
    orElse: () => MessageRole.assistant,
  );
}

enum MessageStatus {
  /// Fully received (or sent, for user messages).
  complete,

  /// Assistant reply still arriving.
  streaming,

  /// Generation was stopped by the user; content is partial.
  stopped,

  /// Generation failed; see [ChatMessage.failureCode].
  error;

  static MessageStatus fromName(String name) => MessageStatus.values.firstWhere(
    (s) => s.name == name,
    orElse: () => MessageStatus.complete,
  );
}

@freezed
abstract class ChatMessage with _$ChatMessage {
  const factory ChatMessage({
    required String id,
    required String conversationId,
    required MessageRole role,
    required String content,
    required DateTime createdAt,
    @Default(MessageStatus.complete) MessageStatus status,
    FailureCode? failureCode,
  }) = _ChatMessage;

  const ChatMessage._();

  bool get isUser => role == MessageRole.user;
  bool get isAssistant => role == MessageRole.assistant;
  bool get isStreaming => status == MessageStatus.streaming;
  bool get isStopped => status == MessageStatus.stopped;
  bool get hasError => status == MessageStatus.error;

  Failure? get failure =>
      failureCode == null ? null : Failure.fromCode(failureCode!);

  /// Whether this message should be sent to the model as context.
  bool get isUsableAsContext =>
      status != MessageStatus.error && content.trim().isNotEmpty;
}
