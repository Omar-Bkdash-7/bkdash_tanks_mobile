import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Hashes a user id before it reaches a crash report.
///
/// The backend's `sub` (or the customer id) identifies a person; a crash report
/// is not a place for it. A salted SHA-256 keeps reports correlatable for one
/// deployment — same user, same hash — while the value cannot be reversed or
/// looked up in another deployment.
///
/// [salt] is a per-deployment secret supplied at build time (a `--dart-define`
/// value or a CI secret), never a literal in the source; without it the same id
/// would hash the same way on every instalment.
String hashUserId(String userId, {required String salt}) {
  final String id = userId.trim();
  if (id.isEmpty) {
    throw ArgumentError.value(userId, 'userId', 'must not be empty');
  }
  if (salt.isEmpty) {
    throw ArgumentError.value(salt, 'salt', 'must not be empty');
  }
  final List<int> digest = sha256.convert(utf8.encode('$salt:$id')).bytes;
  return digest.take(16).map((int byte) => byte.toRadixString(16).padLeft(2, '0')).join();
}
