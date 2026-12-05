import 'dart:convert';

import 'package:bkdash_core/bkdash_core.dart';

/// The claims `/v1/auth/me` answers and the access token carries.
///
/// The signature is never verified here. The gateway verifies it, and an app that
/// checked its own token would still have to trust the server's answer: what it
/// reads is `sub`, `role`, `permissions` and `sid`, and nothing else.
///
/// Unknown permissions are dropped rather than fatal ([Permission.parseAll]):
/// the server may ship a new one before the app is updated.
final class TokenClaims {
  const TokenClaims({
    required this.userId,
    required this.role,
    required this.permissions,
    required this.sid,
  });

  /// Reads the payload out of a JWT: three dot-separated parts, the middle one
  /// base64url-encoded JSON.
  factory TokenClaims.fromAccessToken(String accessToken) {
    final parts = accessToken.split('.');
    if (parts.length != 3) {
      throw const FormatException('an access token has three dot-separated parts');
    }
    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))));
    } on FormatException {
      throw const FormatException('the access token payload is not base64url JSON');
    }
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('the access token payload is not a JSON object');
    }
    return TokenClaims.fromJson(decoded);
  }

  /// Reads the claims shape `me` answers and the token payload uses.
  factory TokenClaims.fromJson(Map<String, Object?> json) {
    final userId = json['sub'];
    if (userId is! String || userId.isEmpty) {
      throw const FormatException('the claims carry no sub');
    }
    final sid = json['sid'];
    if (sid is! String || sid.isEmpty) {
      throw const FormatException('the claims carry no sid');
    }
    final role = json['role'];
    if (role is! String) {
      throw const FormatException('the claims carry no role');
    }
    final permissions = json['permissions'];
    return TokenClaims(
      userId: userId,
      role: Role.parse(role),
      permissions: Permission.parseAll(
        permissions is List ? permissions.whereType<String>() : const <String>[],
      ),
      sid: sid,
    );
  }

  /// The account id (`sub`), a UUID the server assigns.
  final String userId;

  final Role role;

  /// The permissions the server listed; [Role.implicitPermissions] adds what the
  /// role holds without a row.
  final Set<Permission> permissions;

  /// The session id: revoking it on the server ends this session, and a 401
  /// afterwards is a clean logout rather than a bug.
  final String sid;

  Map<String, Object?> toJson() => {
    'sub': userId,
    'role': role.wireName,
    'permissions': [for (final permission in permissions) permission.wireName],
    'sid': sid,
  };

  @override
  String toString() => 'TokenClaims(${role.wireName}, sid $sid)';
}
