import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_core/bkdash_core.dart';

import '../storage/secure_storage.dart';
import 'secure_cache_cipher.dart';

/// The persisted `GET /v1/config` record, encrypted with AES-GCM and stored in
/// the platform keystore-backed store.
///
/// The cipher is bound to the environment, like the session record, so a
/// staging build can never open or overwrite a production configuration on the
/// same device. The text written is `v1:` plus the base64url box, so the disk
/// record visibly carries its format and a tampered one fails its MAC.
final class SecureSystemConfigStore implements SystemConfigStore {
  SecureSystemConfigStore({required this.storage, required AppEnvironment environment})
    : _key = keyFor(environment),
      _cipher = SecureCacheCipher(
        keys: CacheKeyStore(storage: storage),
        ownerId: 'system-config-${environment.name}',
      );

  /// The key this store reads and writes; the session uses its own.
  static String keyFor(AppEnvironment environment) => 'bkdash.system-config.${environment.name}';

  final SecureStorage storage;
  final String _key;
  final SecureCacheCipher _cipher;

  @override
  Future<String?> read() async {
    final raw = await storage.read(_key);
    if (raw == null) return null;
    return _cipher.decrypt(raw);
  }

  @override
  Future<void> write(String value) async {
    await storage.write(_key, await _cipher.encrypt(value));
  }

  @override
  Future<void> delete() => storage.delete(_key);

  @override
  String toString() => 'SecureSystemConfigStore($_key)';
}
