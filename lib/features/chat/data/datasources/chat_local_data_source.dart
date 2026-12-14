import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';

/// Drift access for chat messages.
class ChatLocalDataSource {
  const ChatLocalDataSource(this._db);

  final AppDatabase _db;

  SimpleSelectStatement<$MessagesTable, MessageRow> _byConversation(
    String conversationId,
  ) => _db.select(_db.messages)
    ..where((m) => m.conversationId.equals(conversationId))
    ..orderBy([(m) => OrderingTerm.asc(m.createdAt)]);

  Stream<List<MessageRow>> watchMessages(String conversationId) =>
      _byConversation(conversationId).watch();

  Future<List<MessageRow>> getMessages(String conversationId) =>
      _byConversation(conversationId).get();

  Future<void> upsert(MessagesCompanion message) =>
      _db.into(_db.messages).insertOnConflictUpdate(message);

  /// Marks replies left mid-stream (the app quit while generating) as
  /// stopped. Returns how many rows changed.
  Future<int> stopInterruptedReplies() =>
      (_db.update(_db.messages)..where((m) => m.status.equals('streaming')))
          .write(const MessagesCompanion(status: Value('stopped')));

  Future<void> deleteMessages(List<String> ids) =>
      (_db.delete(_db.messages)..where((m) => m.id.isIn(ids))).go();
}
