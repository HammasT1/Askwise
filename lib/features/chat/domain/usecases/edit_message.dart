import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../entities/chat_message.dart';
import '../repositories/chat_repository.dart';
import 'send_message.dart';

/// Replaces the last user message with [newText], discarding the replies
/// that followed it. The caller then starts a new reply.
final class EditMessage {
  const EditMessage(this._chat, this._sendMessage);

  final ChatRepository _chat;
  final SendMessage _sendMessage;

  Future<Result<ChatMessage>> call({
    required String conversationId,
    required String messageId,
    required String newText,
  }) async {
    if (newText.trim().isEmpty) {
      return const Err(ValidationFailure('Message is empty'));
    }
    final loaded = await _chat.getMessages(conversationId);
    if (loaded case Err(:final failure)) return Err(failure);
    final messages = loaded.valueOrNull!;

    final index = messages.indexWhere((m) => m.id == messageId);
    if (index == -1 || !messages[index].isUser) {
      return const Err(ValidationFailure('Message not found'));
    }
    if (messages.lastIndexWhere((m) => m.isUser) != index) {
      return const Err(
        ValidationFailure('Only the last message can be edited'),
      );
    }

    final removed = await _chat.deleteMessages([
      for (final m in messages.skip(index)) m.id,
    ]);
    if (removed case Err(:final failure)) return Err(failure);
    return _sendMessage(conversationId: conversationId, text: newText);
  }
}
