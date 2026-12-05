import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The key/value store the session pair and the cache keys live in.
///
/// The interface is here so a test runs the same code against an in-memory store
/// (`bkdash_testing`'s `InMemorySecureStorage`) instead of a device keystore.
abstract interface class SecureStorage {
  Future<String?> read(String key);

  Future<void> write(String key, String value);

  Future<void> delete(String key);
}

/// The platform store: the Keychain on iOS and the Keystore-backed storage on
/// Android (`design/04`, "Store the token pair in flutter_secure_storage").
///
/// It is never the app's own file: a value written here is encrypted by the
/// operating system, and excluded from backups by the platform rules the design
/// lists (`allowBackup=false`, `NSURLIsExcludedFromBackupKey`).
final class PlatformSecureStorage implements SecureStorage {
  PlatformSecureStorage([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) => _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}
