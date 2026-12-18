import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';

typedef ConversationRows = ({
  ConversationRow conversation,
  List<MessageRow> messages,
});

/// Bulk reads and writes for backup and restore.
class BackupLocalDataSource {
  const BackupLocalDataSource(this._db);

  final AppDatabase _db;

  Future<List<ConversationRows>> readAll() => _db.transaction(() async {
    final conversations =
        await (_db.select(_db.conversations)
              ..where((c) => c.isDeleted.not())
              ..orderBy([(c) => OrderingTerm.desc(c.updatedAt)]))
            .get();
    final ids = [for (final c in conversations) c.id];
    final messages =
        await (_db.select(_db.messages)
              ..where((m) => m.conversationId.isIn(ids))
              ..orderBy([(m) => OrderingTerm.asc(m.createdAt)]))
            .get();
    final byConversation = <String, List<MessageRow>>{};
    for (final m in messages) {
      (byConversation[m.conversationId] ??= []).add(m);
    }
    return [
      for (final c in conversations)
        (conversation: c, messages: byConversation[c.id] ?? const []),
    ];
  });

  Future<void> writeAll(
    List<
      ({ConversationsCompanion conversation, List<MessagesCompanion> messages})
    >
    rows,
  ) => _db.batch((batch) {
    // Upserts, not REPLACE: replacing a conversation row would delete it
    // first and cascade to its messages.
    batch
      ..insertAllOnConflictUpdate(_db.conversations, [
        for (final row in rows) row.conversation,
      ])
      ..insertAllOnConflictUpdate(_db.messages, [
        for (final row in rows) ...row.messages,
      ]);
  });
}
