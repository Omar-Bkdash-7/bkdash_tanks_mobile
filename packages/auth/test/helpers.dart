import 'dart:convert';

import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';

/// A JWT whose payload is [claims] and whose signature is a placeholder.
///
/// The app never verifies the signature (the gateway does), so a test token only
/// has to carry the claims the app reads.
String jwt(Map<String, Object?> claims) {
  final header = base64Url.encode(utf8.encode('{"alg":"RS256","kid":"test"}'));
  final payload = base64Url.encode(utf8.encode(jsonEncode(claims)));
  return '${header.replaceAll('=', '')}.${payload.replaceAll('=', '')}.c2lnbmF0dXJl';
}

/// The claims the tests use: one STAFF account with one listed permission.
Map<String, Object?> claims({
  String userId = 'user-1',
  String role = 'STAFF',
  List<String> permissions = const ['sales:read'],
  String sid = 'sid-1',
}) => {'sub': userId, 'role': role, 'permissions': permissions, 'sid': sid};

/// A pair whose access token carries [claims] and that expires at [expiresAt].
TokenPair pair({
  required DateTime expiresAt,
  String access = 'access-1',
  String refresh = 'refresh-1',
  String userId = 'user-1',
  String role = 'STAFF',
  List<String> permissions = const ['sales:read'],
  String sid = 'sid-1',
}) => TokenPair(
  accessToken: jwt(claims(userId: userId, role: role, permissions: permissions, sid: sid))
      .replaceFirst('c2lnbmF0dXJl', 'sig-$access'),
  refreshToken: refresh,
  accessExpiresAt: expiresAt,
);

/// The session a store starts with, five minutes from expiry at [now].
Session sessionAt(DateTime expiresAt, {String userId = 'user-1'}) {
  final tokens = pair(expiresAt: expiresAt, userId: userId);
  return Session(claims: TokenClaims.fromAccessToken(tokens.accessToken), tokens: tokens);
}

/// A session store a test keeps in memory and can make fail on demand.
final class MemorySessionStore implements SessionStore {
  MemorySessionStore([this.session]);

  Session? session;

  /// Every write, in order, so a test can assert what the disk held when.
  final List<Session> writes = [];

  int clears = 0;

  /// Makes the next write throw, as a broken keystore would.
  bool failNextWrite = false;

  /// Makes the next clear throw, so a test can prove the state still moves.
  bool failNextClear = false;

  /// Makes the next read throw, as an unreadable keystore would.
  bool failNextRead = false;

  /// Runs before a write takes effect, so a test can hold one storage call
  /// open while another operation reaches the controller.
  Future<void> Function(Session session)? beforeWrite;

  @override
  Future<Session?> read() async {
    if (failNextRead) {
      failNextRead = false;
      throw StateError('the keystore is unreadable');
    }
    return session;
  }

  @override
  Future<void> write(Session session) async {
    if (failNextWrite) {
      failNextWrite = false;
      throw StateError('the keystore is full');
    }
    await beforeWrite?.call(session);
    writes.add(session);
    this.session = session;
  }

  @override
  Future<void> clear() async {
    if (failNextClear) {
      failNextClear = false;
      throw StateError('the keystore refused the delete');
    }
    clears++;
    session = null;
  }
}

/// A `SecureStorage` a test keeps in memory.
final class MemorySecureStorage implements SecureStorage {
  final Map<String, String> values = {};
  final List<String> writes = [];

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    writes.add(key);
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    values.remove(key);
  }
}

/// The logger a test reads back; no sink, nothing written anywhere.
final class MemoryLogger implements BkdashLogger {
  final List<String> messages = [];
  final List<LogLevel> levels = [];

  @override
  void log(
    LogLevel level,
    String message, {
    Map<String, Object?>? fields,
    Object? error,
    StackTrace? stackTrace,
    String? correlationId,
  }) {
    levels.add(level);
    messages.add('$message ${fields ?? ''} ${error ?? ''}');
  }
}
