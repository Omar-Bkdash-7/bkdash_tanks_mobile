import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/otp_cooldown.dart';

/// Where the OTP resend wait lives.
///
/// It is an interface so a widget test never touches the platform channel, and
/// so the record can move to another store without a screen changing.
abstract interface class OtpCooldownStore {
  /// The stored record, or null when none is readable.
  Future<OtpCooldown?> read();

  /// Replaces the record; null clears it.
  Future<void> write(OtpCooldown? cooldown);
}

/// One JSON record under `bkdash.otp.cooldown`.
///
/// A local flow marker, not a secret: it holds the address a code was sent to
/// and the instant a resend is allowed, so the store stays out of the keystore.
/// The address is there because the wait only applies to that address; it is
/// never logged.
final class SharedPreferencesOtpCooldownStore implements OtpCooldownStore {
  SharedPreferencesOtpCooldownStore({Future<SharedPreferences> Function()? preferences})
    : _preferences = preferences ?? SharedPreferences.getInstance;

  static const String key = 'bkdash.otp.cooldown';

  final Future<SharedPreferences> Function() _preferences;

  @override
  Future<OtpCooldown?> read() async {
    final prefs = await _preferences();
    final raw = prefs.getString(key);
    if (raw == null) return null;

    try {
      return OtpCooldown.fromJson(jsonDecode(raw));
    } on FormatException {
      // A record this build cannot read must not block a login: drop it.
      await prefs.remove(key);
      return null;
    }
  }

  @override
  Future<void> write(OtpCooldown? cooldown) async {
    final prefs = await _preferences();
    if (cooldown == null) {
      await prefs.remove(key);
      return;
    }
    await prefs.setString(key, jsonEncode(cooldown.toJson()));
  }
}
