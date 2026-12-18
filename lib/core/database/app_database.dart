import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

@DataClassName('ConversationRow')
class Conversations extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get lastMessagePreview => text().nullable()();

  /// Instructions sent as the system message with every request. Added in
  /// schema version 2.
  TextColumn get systemPrompt => text().nullable()();

  /// Model for this conversation; `null` uses the one from settings. Added
  /// in schema version 3.
  TextColumn get model => text().nullable()();

  /// Epoch milliseconds (UTC). Integers keep sub-second ordering exact.
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  /// Soft-delete flag so deletes can be undone. Rows with this set are
  /// purged when the undo window closes and again on app start.
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('MessageRow')
@TableIndex(name: 'messages_by_conversation', columns: {#conversationId})
class Messages extends Table {
  TextColumn get id => text()();
  TextColumn get conversationId =>
      text().references(Conversations, #id, onDelete: KeyAction.cascade)();
  TextColumn get role => text()();
  TextColumn get content => text()();
  TextColumn get status => text()();
  TextColumn get failureCode => text().nullable()();

  /// Epoch milliseconds (UTC).
  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Non-secret key/value settings (theme, selected model, flags).
/// Secrets live in platform secure storage, never here.
@DataClassName('KeyValueRow')
class KeyValues extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

@DriftDatabase(tables: [Conversations, Messages, KeyValues])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Opens the on-device database. On the web this needs `sqlite3.wasm` and
  /// `drift_worker.js` in `web/` (see README).
  factory AppDatabase.open() => AppDatabase(
    driftDatabase(
      name: 'askwise',
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
    ),
  );

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(conversations, conversations.systemPrompt);
      }
      if (from < 3) {
        await m.addColumn(conversations, conversations.model);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Deletes all conversations and messages. Settings are kept.
  Future<void> clearConversations() => transaction(() async {
    await delete(messages).go();
    await delete(conversations).go();
  });
}
