import 'package:bkdash_core/bkdash_core.dart';

import 'token_claims.dart';
import 'token_pair.dart';

/// One signed-in session: who it is and the pair that proves it.
///
/// It is written to the store as one record, so the claims and the pair can
/// never disagree after a rotation.
final class Session {
  const Session({required this.claims, required this.tokens});

  /// Reads the record this package wrote; a record from another version is a
  /// `FormatException` rather than a session with fields guessed at.
  factory Session.fromJson(Map<String, Object?> json) {
    if (json['version'] != version) {
      throw FormatException('the session record is version ${json['version']}, not $version');
    }
    final claims = json['claims'];
    final tokens = json['tokens'];
    if (claims is! Map<String, Object?> || tokens is! Map<String, Object?>) {
      throw const FormatException('the session record is incomplete');
    }
    return Session(claims: TokenClaims.fromJson(claims), tokens: TokenPair.fromJson(tokens));
  }

  /// The record version; a later format bumps it and this build refuses it.
  static const int version = 1;

  final TokenClaims claims;
  final TokenPair tokens;

  String get userId => claims.userId;

  Role get role => claims.role;

  Set<Permission> get permissions => claims.permissions;

  String get sid => claims.sid;

  DateTime get accessExpiresAt => tokens.accessExpiresAt;

  Map<String, Object?> toJson() => {
    'version': version,
    'claims': claims.toJson(),
    'tokens': tokens.toJson(),
  };

  @override
  String toString() => 'Session(${claims.role.wireName}, sid ${claims.sid})';
}
