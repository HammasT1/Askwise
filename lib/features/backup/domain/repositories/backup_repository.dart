import '../../../../core/error/result.dart';
import '../conversation_archive.dart';

abstract interface class BackupRepository {
  /// Every live conversation with its messages, newest first.
  Future<Result<List<ConversationArchive>>> readAll();

  /// Adds the conversations in one transaction. A conversation or message
  /// with an id that already exists is replaced, so restoring the same
  /// backup twice creates no duplicates.
  Future<Result<Unit>> writeAll(List<ConversationArchive> archives);
}
