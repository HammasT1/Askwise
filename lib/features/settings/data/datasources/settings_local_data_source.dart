import '../../../../core/database/app_database.dart';
import '../../../../core/storage/secure_store.dart';

/// Non-secret settings live in the database; the API key and base URL live
/// in the platform secure store.
final class SettingsLocalDataSource {
  const SettingsLocalDataSource(this._db, this._secure);

  final AppDatabase _db;
  final SecureStore _secure;

  static const String apiKeyKey = 'askwise.api_key';
  static const String baseUrlKey = 'askwise.base_url';

  Future<Map<String, String>> readAll() async {
    final rows = await _db.select(_db.keyValues).get();
    return {for (final r in rows) r.key: r.value};
  }

  Future<void> writeAll(Map<String, String> values) => _db.batch((b) {
    b.insertAllOnConflictUpdate(_db.keyValues, [
      for (final e in values.entries)
        KeyValuesCompanion.insert(key: e.key, value: e.value),
    ]);
  });

  Future<String?> readSecret(String key) => _secure.read(key);

  Future<void> writeSecret(String key, String value) =>
      _secure.write(key, value);

  Future<void> deleteSecret(String key) => _secure.delete(key);

  Future<void> clearConversations() => _db.clearConversations();
}
