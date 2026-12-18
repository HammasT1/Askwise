import '../../../../core/config/app_constants.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../entities/conversation.dart';
import '../repositories/conversation_repository.dart';

/// Lists conversations, optionally filtered by a search query.
final class WatchConversations {
  const WatchConversations(this._repository);
  final ConversationRepository _repository;

  Stream<Result<List<Conversation>>> call({String query = ''}) =>
      _repository.watchConversations(query: query.trim());
}

final class WatchConversation {
  const WatchConversation(this._repository);
  final ConversationRepository _repository;

  Stream<Result<Conversation?>> call(String id) =>
      _repository.watchConversation(id);
}

final class RenameConversation {
  const RenameConversation(this._repository);
  final ConversationRepository _repository;

  Future<Result<Unit>> call(String id, String title) async {
    final clean = title.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (clean.isEmpty) {
      return const Err(ValidationFailure('Title cannot be empty'));
    }
    if (clean.length > AppConstants.maxTitleLength * 2) {
      return const Err(ValidationFailure('Title is too long'));
    }
    return _repository.rename(id, clean);
  }
}

/// Sets or clears a conversation's custom instructions.
final class SetSystemPrompt {
  const SetSystemPrompt(this._repository);
  final ConversationRepository _repository;

  static const int maxLength = 4000;

  /// Trims [prompt]; blank becomes `null`. Returns the stored value.
  static Result<String?> normalize(String? prompt) {
    final clean = prompt?.trim() ?? '';
    if (clean.isEmpty) return const Ok(null);
    if (clean.length > maxLength) {
      return const Err(ValidationFailure('Instructions are too long'));
    }
    return Ok(clean);
  }

  Future<Result<Unit>> call(String id, String? prompt) async =>
      switch (normalize(prompt)) {
        Ok(:final value) => await _repository.setSystemPrompt(id, value),
        Err(:final failure) => Err(failure),
      };
}

/// Picks the model for a conversation; blank returns to the default.
final class SetConversationModel {
  const SetConversationModel(this._repository);
  final ConversationRepository _repository;

  static String? normalize(String? model) {
    final clean = model?.trim() ?? '';
    return clean.isEmpty ? null : clean;
  }

  Future<Result<Unit>> call(String id, String? model) =>
      _repository.setModel(id, normalize(model));
}

/// Soft-deletes so the action can be undone with [RestoreConversation].
final class DeleteConversation {
  const DeleteConversation(this._repository);
  final ConversationRepository _repository;

  Future<Result<Unit>> call(String id) => _repository.softDelete(id);
}

final class RestoreConversation {
  const RestoreConversation(this._repository);
  final ConversationRepository _repository;

  Future<Result<Unit>> call(String id) => _repository.restore(id);
}

/// Makes soft deletes permanent once undo is no longer possible.
final class PurgeDeletedConversations {
  const PurgeDeletedConversations(this._repository);
  final ConversationRepository _repository;

  Future<Result<Unit>> call({String? id}) => _repository.purgeDeleted(id: id);
}
