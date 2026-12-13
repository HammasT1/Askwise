import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../repositories/chat_repository.dart';
import 'stream_reply.dart';

/// Drops everything after the last user message and asks again.
final class RegenerateReply {
  const RegenerateReply(this._chat, this._streamReply);

  final ChatRepository _chat;
  final StreamReply _streamReply;

  Future<Result<ReplySession>> call(String conversationId) async {
    final loaded = await _chat.getMessages(conversationId);
    if (loaded case Err(:final failure)) return Err(failure);
    final messages = loaded.valueOrNull!;

    final lastUser = messages.lastIndexWhere((m) => m.isUser);
    if (lastUser == -1) {
      return const Err(ValidationFailure('Nothing to regenerate'));
    }
    final stale = [for (final m in messages.skip(lastUser + 1)) m.id];
    if (stale.isNotEmpty) {
      final deleted = await _chat.deleteMessages(stale);
      if (deleted case Err(:final failure)) return Err(failure);
    }
    return _streamReply(conversationId);
  }
}
