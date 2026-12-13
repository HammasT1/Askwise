import '../../../../core/error/result.dart';
import '../entities/chat_message.dart';
import '../repositories/chat_repository.dart';

/// Watches the messages of a conversation.
final class GetMessages {
  const GetMessages(this._repository);

  final ChatRepository _repository;

  Stream<Result<List<ChatMessage>>> call(String conversationId) =>
      _repository.watchMessages(conversationId);
}
