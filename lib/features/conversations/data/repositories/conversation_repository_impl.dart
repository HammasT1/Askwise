import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/conversation.dart';
import '../../domain/repositories/conversation_repository.dart';
import '../datasources/conversation_local_data_source.dart';
import '../models/conversation_mapper.dart';

final class ConversationRepositoryImpl implements ConversationRepository {
  const ConversationRepositoryImpl(this._local);

  final ConversationLocalDataSource _local;

  static Failure _storage(Object e, StackTrace _) =>
      StorageFailure('Could not access conversations', e);

  static int _ms(DateTime d) => d.toUtc().millisecondsSinceEpoch;

  Future<Result<Unit>> _write(Future<Object?> Function() body) =>
      Result.guard(() async {
        await body();
        return unit;
      }, onError: _storage);

  @override
  Stream<Result<List<Conversation>>> watchConversations({String query = ''}) =>
      _local
          .watchAll(query: query)
          .map((rows) => [for (final r in rows) r.toEntity()])
          .asResult(onError: _storage);

  @override
  Stream<Result<Conversation?>> watchConversation(String id) => _local
      .watchOne(id)
      .map((row) => row?.toEntity())
      .asResult(onError: _storage);

  @override
  Future<Result<Conversation?>> getConversation(String id) => Result.guard(
    () async => (await _local.getOne(id))?.toEntity(),
    onError: _storage,
  );

  @override
  Future<Result<Conversation>> createConversation({
    required String id,
    required String title,
    required DateTime createdAt,
    String? systemPrompt,
    String? model,
  }) => Result.guard(() async {
    await _local.insert(
      ConversationsCompanion.insert(
        id: id,
        title: title,
        createdAt: _ms(createdAt),
        updatedAt: _ms(createdAt),
        systemPrompt: Value(systemPrompt),
        model: Value(model),
      ),
    );
    return Conversation(
      id: id,
      title: title,
      createdAt: createdAt,
      updatedAt: createdAt,
      systemPrompt: systemPrompt,
      model: model,
    );
  }, onError: _storage);

  @override
  Future<Result<Unit>> setSystemPrompt(String id, String? systemPrompt) =>
      _write(
        () => _local.update(
          id,
          ConversationsCompanion(systemPrompt: Value(systemPrompt)),
        ),
      );

  @override
  Future<Result<Unit>> setModel(String id, String? model) => _write(
    () => _local.update(id, ConversationsCompanion(model: Value(model))),
  );

  @override
  Future<Result<Unit>> touch(
    String id, {
    required String preview,
    required DateTime at,
  }) => _write(
    () => _local.update(
      id,
      ConversationsCompanion(
        lastMessagePreview: Value(preview),
        updatedAt: Value(_ms(at)),
      ),
    ),
  );

  @override
  Future<Result<Unit>> rename(String id, String title) => _write(
    () => _local.update(id, ConversationsCompanion(title: Value(title))),
  );

  @override
  Future<Result<Unit>> softDelete(String id) => _write(
    () =>
        _local.update(id, const ConversationsCompanion(isDeleted: Value(true))),
  );

  @override
  Future<Result<Unit>> restore(String id) => _write(
    () => _local.update(
      id,
      const ConversationsCompanion(isDeleted: Value(false)),
    ),
  );

  @override
  Future<Result<Unit>> purgeDeleted({String? id}) =>
      _write(() => _local.purgeDeleted(id: id));
}
