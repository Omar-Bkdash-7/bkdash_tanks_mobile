import 'dart:convert';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:cryptography/cryptography.dart';

import '../storage/secure_storage.dart';

/// The AES-GCM key of every user, kept in the platform keystore.
///
/// ADR-005 asks for encrypted personal data; design/04 says the platform
/// keystore only. The key never leaves the store in clear and is never logged:
/// it is a 32-byte secret written base64url as one value.
final class CacheKeyStore {
  CacheKeyStore({required this.storage});

  /// The value this owner's key lives under.
  static String keyName(String ownerId) => 'bkdash.cache.key.$ownerId';

  final SecureStorage storage;

  /// The owner's key, created on first use.
  ///
  /// A row written with a key that was created twice could not be read back, so
  /// the create is a read-or-create: one value, one writer at a time on this
  /// device.
  Future<SecretKey> keyFor(String ownerId) async {
    final stored = await storage.read(keyName(ownerId));
    if (stored != null) return SecretKey(base64Url.decode(stored));
    final key = await AesGcm.with256bits().newSecretKey();
    await storage.write(keyName(ownerId), base64Url.encode(await key.extractBytes()));
    return key;
  }

  /// Deletes the owner's key on logout, so a missed purge is unreadable.
  Future<void> forget(String ownerId) => storage.delete(keyName(ownerId));
}

/// The `CacheCipher` of one user, over AES-GCM and the platform keystore.
///
/// The stored text is `v1:` and the base64url of the box's nonce, ciphertext
/// and MAC concatenation, so a row says which format it is in and a payload
/// with no nonce or a truncated MAC fails loudly instead of decrypting to
/// something that looks like JSON.
final class SecureCacheCipher implements CacheCipher {
  SecureCacheCipher({required this.keys, required this.ownerId});

  /// Marks the format, so a later scheme can read the rows this one wrote.
  static const String version = 'v1:';

  final CacheKeyStore keys;
  final String ownerId;

  @override
  Future<String> encrypt(String plainText) async {
    final algorithm = AesGcm.with256bits();
    final key = await keys.keyFor(ownerId);
    final box = await algorithm.encrypt(utf8.encode(plainText), secretKey: key);
    return '$version${base64Url.encode(box.concatenation())}';
  }

  @override
  Future<String> decrypt(String cipherText) async {
    if (!cipherText.startsWith(version)) {
      throw const FormatException('not a row this cipher wrote');
    }
    final algorithm = AesGcm.with256bits();
    final bytes = base64Url.decode(cipherText.substring(version.length));
    final box = SecretBox.fromConcatenation(
      bytes,
      nonceLength: algorithm.nonceLength,
      macLength: algorithm.macAlgorithm.macLength,
    );
    final key = await keys.keyFor(ownerId);
    final clear = await algorithm.decrypt(box, secretKey: key);
    return utf8.decode(clear);
  }

  @override
  Future<void> discardKey() => keys.forget(ownerId);

  @override
  String toString() => 'SecureCacheCipher($ownerId)';
}
