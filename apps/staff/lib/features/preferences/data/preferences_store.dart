import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/app_preferences.dart';

/// Where the device preferences live.
///
/// It is an interface so a widget test never touches the platform channel and
/// so a later encrypted store can replace it without a screen changing.
abstract interface class PreferencesStore {
  /// The stored pair, or null on a first launch — or when the record is
  /// unreadable, which is treated as a first launch instead of a crash.
  Future<AppPreferences?> read();

  Future<void> write(AppPreferences preferences);
}

/// The `prefs` row of design/03: one JSON record under one key.
///
/// One key, like the session record, so a crash between two writes cannot
/// leave a half-updated pair. The values are not secrets: a language and a
/// first-run flag do not belong in the keystore.
final class SharedPreferencesStore implements PreferencesStore {
  SharedPreferencesStore({Future<SharedPreferences> Function()? preferences})
    : _preferences = preferences ?? SharedPreferences.getInstance;

  static const String key = 'bkdash.preferences';

  final Future<SharedPreferences> Function() _preferences;

  @override
  Future<AppPreferences?> read() async {
    final prefs = await _preferences();
    final raw = prefs.getString(key);
    if (raw == null) return null;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) {
        throw const FormatException('the preferences record is not an object');
      }
      return AppPreferences.fromJson(decoded);
    } on FormatException {
      // A record this build cannot read must not block the launch: drop it and
      // treat the launch as a first run again.
      await prefs.remove(key);
      return null;
    }
  }

  @override
  Future<void> write(AppPreferences preferences) async {
    final prefs = await _preferences();
    await prefs.setString(key, jsonEncode(preferences.toJson()));
  }
}
