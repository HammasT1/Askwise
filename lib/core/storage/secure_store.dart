import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Minimal async key/value store for secrets.
abstract interface class SecureStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

/// Backed by Keychain (iOS/macOS), EncryptedSharedPreferences/Keystore
/// (Android), libsecret (Linux), DPAPI (Windows) and WebCrypto (web).
final class PlatformSecureStore implements SecureStore {
  PlatformSecureStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

/// Volatile store for tests and as a fallback when the platform store is
/// unavailable (e.g. Linux without a keyring daemon).
final class InMemorySecureStore implements SecureStore {
  InMemorySecureStore([Map<String, String>? initial])
    : _values = {...?initial};

  final Map<String, String> _values;

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async => _values[key] = value;

  @override
  Future<void> delete(String key) async => _values.remove(key);
}
