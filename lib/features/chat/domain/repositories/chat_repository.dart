import '../../../../core/error/result.dart';
import '../entities/chat_message.dart';
import '../entities/reply_event.dart';

abstract interface class ChatRepository {
  /// Messages of a conversation ordered oldest first; re-emits on change.
  Stream<Result<List<ChatMessage>>> watchMessages(String conversationId);

  Future<Result<List<ChatMessage>>> getMessages(String conversationId);

  /// Inserts or replaces a message.
  Future<Result<Unit>> saveMessage(ChatMessage message);

  Future<Result<Unit>> deleteMessages(List<String> ids);

  /// Streams an assistant reply for [history]. See [ReplyEvent].
  Stream<ReplyEvent> streamReply({
    required String requestId,
    required List<ChatMessage> history,
  });

  /// Cancels the in-flight request started with [requestId], if any.
  void cancelReply(String requestId);
}
