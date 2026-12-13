import '../../../../core/error/result.dart';
import '../entities/conversation.dart';

abstract interface class ConversationRepository {
  /// Non-deleted conversations, most recently updated first. A non-empty
  /// [query] matches titles and message contents (case-insensitive).
  Stream<Result<List<Conversation>>> watchConversations({String query = ''});

  Stream<Result<Conversation?>> watchConversation(String id);

  /// Returns `null` when no live conversation has this id.
  Future<Result<Conversation?>> getConversation(String id);

  Future<Result<Conversation>> createConversation({
    required String id,
    required String title,
    required DateTime createdAt,
  });

  /// Bumps `updatedAt` and stores a short preview of the latest message.
  Future<Result<Unit>> touch(
    String id, {
    required String preview,
    required DateTime at,
  });

  Future<Result<Unit>> rename(String id, String title);

  /// Hides the conversation; it can be [restore]d until purged.
  Future<Result<Unit>> softDelete(String id);

  Future<Result<Unit>> restore(String id);

  /// Permanently removes soft-deleted conversations (all, or only [id]).
  Future<Result<Unit>> purgeDeleted({String? id});
}
