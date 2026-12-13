import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// The last status the customer has seen for each order.
///
/// It is deliberately only a map of order id → status, never an order body or
/// an amount: the badge compares statuses, and a support code or a price has no
/// business in this record. One record per user id, so another account on the
/// device can never read it even before the logout purge runs.
abstract interface class OrderSeenStore {
  /// The stored statuses of [userId]; empty on a first launch, a missing record
  /// or a record this build cannot read.
  Future<Map<String, String>> read(String userId);

  /// Replaces the record of [userId]; an empty map removes it.
  Future<void> write(String userId, Map<String, String> statuses);

  /// Removes the record; the logout purge calls this.
  Future<void> clear(String userId);
}

/// The preferences row behind [OrderSeenStore].
final class SharedPreferencesOrderSeenStore implements OrderSeenStore {
  SharedPreferencesOrderSeenStore({Future<SharedPreferences> Function()? preferences})
    : _preferences = preferences ?? SharedPreferences.getInstance;

  static String keyFor(String userId) => 'bkdash.orders.seen.$userId';

  final Future<SharedPreferences> Function() _preferences;

  @override
  Future<Map<String, String>> read(String userId) async {
    final prefs = await _preferences();
    final raw = prefs.getString(keyFor(userId));
    if (raw == null) return const <String, String>{};

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) {
        throw const FormatException('the seen-orders record is not an object');
      }
      final statuses = decoded['statuses'];
      if (statuses is! Map<String, Object?>) {
        throw const FormatException('the seen-orders record has no status map');
      }
      final result = <String, String>{};
      for (final entry in statuses.entries) {
        final value = entry.value;
        if (value is! String) {
          throw const FormatException('a seen-order status is not a string');
        }
        result[entry.key] = value;
      }
      return result;
    } on Object {
      // A record this build cannot read must not block the badge: drop it and
      // start from an empty baseline rather than failing every shell launch.
      await prefs.remove(keyFor(userId));
      return const <String, String>{};
    }
  }

  @override
  Future<void> write(String userId, Map<String, String> statuses) async {
    final prefs = await _preferences();
    if (statuses.isEmpty) {
      await prefs.remove(keyFor(userId));
      return;
    }
    await prefs.setString(
      keyFor(userId),
      jsonEncode(<String, Object?>{'version': 1, 'statuses': statuses}),
    );
  }

  @override
  Future<void> clear(String userId) async {
    final prefs = await _preferences();
    await prefs.remove(keyFor(userId));
  }
}
