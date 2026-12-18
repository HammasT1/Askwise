import 'dart:async';

import '../../../../core/config/app_constants.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/utils/ids.dart';
import '../../../conversations/domain/repositories/conversation_repository.dart';
import '../../../conversations/domain/title_generator.dart';
import '../entities/chat_message.dart';
import '../entities/reply_event.dart';
import '../repositories/chat_repository.dart';

/// An in-flight reply. [updates] emits snapshots of the assistant message;
/// the last one has a terminal status (complete, stopped or error) and has
/// already been persisted.
typedef ReplySession = ({String requestId, Stream<ChatMessage> updates});

/// Generates an assistant reply to the conversation's current history.
final class StreamReply {
  StreamReply(
    this._chat,
    this._conversations, {
    this._clock = systemClock,
    this._idGenerator = generateId,
    this.maxHistory = AppConstants.maxHistoryMessages,
  });

  final ChatRepository _chat;
  final ConversationRepository _conversations;
  final Clock _clock;
  final IdGenerator _idGenerator;
  final int maxHistory;

  Future<Result<ReplySession>> call(String conversationId) async {
    final loaded = await _chat.getMessages(conversationId);
    if (loaded case Err(:final failure)) return Err(failure);
    final all = loaded.valueOrNull!;

    final history = all.where((m) => m.isUsableAsContext).toList();
    if (history.isEmpty || !history.last.isUser) {
      return const Err(ValidationFailure('Nothing to reply to'));
    }
    final context = history.length > maxHistory
        ? history.sublist(history.length - maxHistory)
        : history;

    // Keep ordering stable even if the clock hasn't advanced.
    var createdAt = _clock();
    final last = all.last.createdAt;
    if (!createdAt.isAfter(last)) {
      createdAt = last.add(const Duration(milliseconds: 1));
    }

    final placeholder = ChatMessage(
      id: _idGenerator(),
      conversationId: conversationId,
      role: MessageRole.assistant,
      content: '',
      createdAt: createdAt,
      status: MessageStatus.streaming,
    );
    final conversation = await _conversations.getConversation(conversationId);
    if (conversation case Err(:final failure)) return Err(failure);
    final options = (
      systemPrompt: conversation.valueOrNull?.systemPrompt,
      model: conversation.valueOrNull?.model,
    );

    final saved = await _chat.saveMessage(placeholder);
    if (saved case Err(:final failure)) return Err(failure);

    final requestId = _idGenerator();
    return Ok((
      requestId: requestId,
      updates: _run(requestId, placeholder, context, options),
    ));
  }

  Stream<ChatMessage> _run(
    String requestId,
    ChatMessage placeholder,
    List<ChatMessage> context,
    ({String? systemPrompt, String? model}) options,
  ) async* {
    final buffer = StringBuffer();
    var current = placeholder;
    yield current;

    await for (final event in _chat.streamReply(
      requestId: requestId,
      history: context,
      systemPrompt: options.systemPrompt,
      model: options.model,
    )) {
      switch (event) {
        case ReplyDelta(:final text):
          buffer.write(text);
          current = current.copyWith(content: buffer.toString());
          yield current;
        case ReplyDone():
          yield await _finish(
            buffer.isEmpty
                ? current.copyWith(
                    status: MessageStatus.error,
                    failureCode: FailureCode.server,
                  )
                : current.copyWith(status: MessageStatus.complete),
          );
          return;
        case ReplyCancelled():
          yield await _finish(current.copyWith(status: MessageStatus.stopped));
          return;
        case ReplyFailed(:final failure):
          yield await _finish(
            current.copyWith(
              status: MessageStatus.error,
              failureCode: failure.code,
            ),
          );
          return;
      }
    }
    // Source closed without a terminal event: keep what arrived.
    yield await _finish(current.copyWith(status: MessageStatus.complete));
  }

  Future<ChatMessage> _finish(ChatMessage message) async {
    await _chat.saveMessage(message);
    if (message.content.isNotEmpty) {
      await _conversations.touch(
        message.conversationId,
        preview: TitleGenerator.preview(message.content),
        at: _clock(),
      );
    }
    return message;
  }
}
