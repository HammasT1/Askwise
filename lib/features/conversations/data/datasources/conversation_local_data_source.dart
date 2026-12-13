import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';

/// Drift access for conversations.
final class ConversationLocalDataSource {
  const ConversationLocalDataSource(this._db);

  final AppDatabase _db;

  /// Escapes LIKE wildcards so user input is matched literally.
  static String likePattern(String query) {
    final escaped = query
        .replaceAll(r'\', r'\\')
        .replaceAll('%', r'\%')
        .replaceAll('_', r'\_');
    return '%$escaped%';
  }

  Stream<List<ConversationRow>> watchAll({String query = ''}) {
    final select = _db.select(_db.conversations)
      ..where((c) {
        var filter = c.isDeleted.not();
        if (query.isNotEmpty) {
          final pattern = likePattern(query);
          final matchingMessages = _db.select(_db.messages)
            ..where(
              (m) =>
                  m.conversationId.equalsExp(c.id) &
                  m.content.like(pattern, escapeChar: r'\'),
            );
          filter =
              filter &
              (c.title.like(pattern, escapeChar: r'\') |
                  existsQuery(matchingMessages));
        }
        return filter;
      })
      ..orderBy([(c) => OrderingTerm.desc(c.updatedAt)]);
    return select.watch();
  }

  SimpleSelectStatement<$ConversationsTable, ConversationRow> _live(
    String id,
  ) =>
      _db.select(_db.conversations)
        ..where((c) => c.id.equals(id) & c.isDeleted.not());

  Stream<ConversationRow?> watchOne(String id) => _live(id).watchSingleOrNull();

  Future<ConversationRow?> getOne(String id) => _live(id).getSingleOrNull();

  Future<void> insert(ConversationsCompanion row) =>
      _db.into(_db.conversations).insert(row);

  Future<int> update(String id, ConversationsCompanion changes) =>
      (_db.update(_db.conversations)..where((c) => c.id.equals(id))).write(
        changes,
      );

  Future<void> purgeDeleted({String? id}) => _db.transaction(() async {
    final doomed = _db.select(_db.conversations)
      ..where(
        (c) => c.isDeleted & (id == null ? const Constant(true) : c.id.equals(id)),
      );
    final ids = [for (final row in await doomed.get()) row.id];
    if (ids.isEmpty) return;
    await (_db.delete(
      _db.messages,
    )..where((m) => m.conversationId.isIn(ids))).go();
    await (_db.delete(_db.conversations)..where((c) => c.id.isIn(ids))).go();
  });
}
