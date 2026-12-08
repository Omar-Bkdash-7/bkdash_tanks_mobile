import 'package:shared_preferences/shared_preferences.dart';

import '../domain/email_rules.dart';

/// Where the address of the last session is kept.
///
/// A session that ends hands the login form an address to start from. The value
/// is not a secret — it is the address the person typed to sign in — so it lives
/// with the device preferences, while the session record itself stays in the
/// keystore. Sign-out clears it so the next person does not inherit it.
abstract interface class LastEmailStore {
  /// The stored address, or null when there is none or it is not one this build
  /// would accept.
  Future<String?> read();

  /// Replaces the record with [email], trimmed.
  Future<void> write(String email);

  /// Drops the record; the sign-out path calls it.
  Future<void> clear();
}

/// One string under `bkdash.auth.last-email`.
///
/// A record the email rule refuses is dropped instead of pre-filling a form
/// that would immediately invalidate it.
final class SharedPreferencesLastEmailStore implements LastEmailStore {
  SharedPreferencesLastEmailStore({Future<SharedPreferences> Function()? preferences})
    : _preferences = preferences ?? SharedPreferences.getInstance;

  static const String key = 'bkdash.auth.last-email';

  final Future<SharedPreferences> Function() _preferences;

  @override
  Future<String?> read() async {
    final prefs = await _preferences();
    final raw = prefs.getString(key);
    if (raw == null) return null;

    final String value = raw.trim();
    if (EmailRules.problem(value) != null) {
      await prefs.remove(key);
      return null;
    }
    return value;
  }

  @override
  Future<void> write(String email) async {
    final prefs = await _preferences();
    await prefs.setString(key, email.trim());
  }

  @override
  Future<void> clear() async {
    final prefs = await _preferences();
    await prefs.remove(key);
  }
}
