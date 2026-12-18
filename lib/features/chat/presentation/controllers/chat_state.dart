import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/chat_message.dart';

part 'chat_state.freezed.dart';

@freezed
abstract class ChatState with _$ChatState {
  const factory ChatState({
    required String conversationId,

    /// Messages as persisted.
    @Default(<ChatMessage>[]) List<ChatMessage> persisted,

    /// Live copy of the reply being streamed. Shown in place of its
    /// persisted row until the database catches up.
    ChatMessage? overlay,
    @Default(true) bool isLoading,
    @Default(false) bool isGenerating,

    /// User message currently being edited, if any.
    String? editingMessageId,

    /// Failure not attached to a message (load/send errors).
    Failure? failure,

    /// Instructions picked before the conversation exists. Applied when the
    /// first message creates it.
    String? draftSystemPrompt,

    /// Model picked before the conversation exists.
    String? draftModel,
  }) = _ChatState;

  const ChatState._();

  List<ChatMessage> get messages {
    final live = overlay;
    if (live == null) return persisted;
    final index = persisted.indexWhere((m) => m.id == live.id);
    if (index == -1) return [...persisted, live];
    return [...persisted]..[index] = live;
  }

  bool get isEmpty => !isLoading && messages.isEmpty;

  ChatMessage? get lastUserMessage {
    for (final m in messages.reversed) {
      if (m.isUser) return m;
    }
    return null;
  }

  ChatMessage? get editingMessage => editingMessageId == null
      ? null
      : messages.where((m) => m.id == editingMessageId).firstOrNull;

  /// Regenerate is offered on the newest assistant message only.
  bool canRegenerate(ChatMessage message) =>
      !isGenerating &&
      message.isAssistant &&
      messages.isNotEmpty &&
      messages.last.id == message.id;

  bool canEdit(ChatMessage message) =>
      !isGenerating && message.isUser && lastUserMessage?.id == message.id;
}
