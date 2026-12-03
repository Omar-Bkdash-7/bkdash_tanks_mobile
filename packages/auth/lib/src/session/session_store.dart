import 'dart:convert';

import 'package:bkdash_core/bkdash_core.dart';

import '../storage/secure_storage.dart';
import 'session.dart';

/// Where the one session record lives.
abstract interface class SessionStore {
  Future<Session?> read();

  Future<void> write(Session session);

  Future<void> clear();
}

/// The session record, in the platform keystore.
///
/// It is **one** value: the claims, the pair and the expiry are written in a
/// single key, so a crash between two writes cannot leave half a rotation on
/// the disk (design/04, "Write is atomic; never split across keys").
///
/// The key carries the environment, so a staging build never reads a
/// production session on the same device — and never overwrites one.
final class SecureSessionStore implements SessionStore {
  SecureSessionStore({required this.storage, required AppEnvironment environment})
    : _key = keyFor(environment);

  /// The key this store reads and writes; the app's other data uses its own.
  static String keyFor(AppEnvironment environment) => 'bkdash.session.${environment.name}';

  final SecureStorage storage;
  final String _key;

  /// The record, or null when there is none — or when the one there is cannot
  /// be read: a stale record is dropped instead of blocking the login screen.
  @override
  Future<Session?> read() async {
    final raw = await storage.read(_key);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) {
        throw const FormatException('the session record is not an object');
      }
      return Session.fromJson(decoded);
    } on FormatException {
      await clear();
      return null;
    }
  }

  @override
  Future<void> write(Session session) => storage.write(_key, jsonEncode(session.toJson()));

  @override
  Future<void> clear() => storage.delete(_key);

  @override
  String toString() => 'SecureSessionStore($_key)';
}
