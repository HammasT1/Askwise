import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';
import '../../chat/data/models/message_mapper.dart';
import '../../conversations/data/models/conversation_mapper.dart';
import '../domain/conversation_archive.dart';
import '../domain/repositories/backup_repository.dart';
import 'backup_local_data_source.dart';

final class BackupRepositoryImpl implements BackupRepository {
  const BackupRepositoryImpl(this._local);

  final BackupLocalDataSource _local;

  static Failure _storage(Object e, StackTrace _) =>
      StorageFailure('Could not access the chat database', e);

  @override
  Future<Result<List<ConversationArchive>>> readAll() => Result.guard(
    () async => [
      for (final row in await _local.readAll())
        ConversationArchive(
          conversation: row.conversation.toEntity(),
          messages: [for (final m in row.messages) m.toEntity()],
        ),
    ],
    onError: _storage,
  );

  @override
  Future<Result<Unit>> writeAll(List<ConversationArchive> archives) =>
      Result.guard(() async {
        await _local.writeAll([
          for (final a in archives)
            (
              conversation: a.conversation.toCompanion(),
              messages: [for (final m in a.messages) m.toCompanion()],
            ),
        ]);
        return unit;
      }, onError: _storage);
}
