import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/cart_line.dart';

/// Where one customer's cart lives between launches.
///
/// An interface, like [PreferencesStore], so a test never touches the platform
/// channel and so the Drift store design/03 allows can replace this one without
/// a screen changing.
abstract interface class CartStore {
  /// The stored lines of [userId]; empty on a first launch, a missing record or
  /// a record this build cannot read.
  Future<List<CartLine>> read(String userId);

  Future<void> write(String userId, List<CartLine> lines);

  /// Removes every line; the logout purge calls this.
  Future<void> clear(String userId);
}

/// The cart's row of design/03: one JSON record per user.
///
/// The key carries the user id, so another account on the same device cannot
/// read this cart even before the purge runs. The record is not a secret — the
/// item ids and quantities are already on screen — so plain preferences are
/// enough.
final class SharedPreferencesCartStore implements CartStore {
  SharedPreferencesCartStore({Future<SharedPreferences> Function()? preferences})
    : _preferences = preferences ?? SharedPreferences.getInstance;

  /// The record of one user's cart.
  static String keyFor(String userId) => 'bkdash.cart.$userId';

  final Future<SharedPreferences> Function() _preferences;

  @override
  Future<List<CartLine>> read(String userId) async {
    final prefs = await _preferences();
    final raw = prefs.getString(keyFor(userId));
    if (raw == null) return const <CartLine>[];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) {
        throw const FormatException('the cart record is not an object');
      }
      final lines = decoded['lines'];
      if (lines is! List<Object?>) {
        throw const FormatException('the cart record has no line list');
      }
      return <CartLine>[for (final line in lines) CartLine.fromJson(line as Map<String, Object?>)];
    } on Object {
      // A record this build cannot read must not block the screen: drop it and
      // start from an empty cart instead of failing every open.
      await prefs.remove(keyFor(userId));
      return const <CartLine>[];
    }
  }

  @override
  Future<void> write(String userId, List<CartLine> lines) async {
    final prefs = await _preferences();
    if (lines.isEmpty) {
      await prefs.remove(keyFor(userId));
      return;
    }
    await prefs.setString(
      keyFor(userId),
      jsonEncode(<String, Object?>{
        'version': 1,
        'lines': <Map<String, Object?>>[for (final line in lines) line.toJson()],
      }),
    );
  }

  @override
  Future<void> clear(String userId) async {
    final prefs = await _preferences();
    await prefs.remove(keyFor(userId));
  }
}
