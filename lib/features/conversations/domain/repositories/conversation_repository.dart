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
    String? systemPrompt,
    String? model,
  });

  /// Replaces the conversation's custom instructions (`null` clears them).
  Future<Result<Unit>> setSystemPrompt(String id, String? systemPrompt);

  /// Sets the conversation's model (`null` returns to the default).
  Future<Result<Unit>> setModel(String id, String? model);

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
