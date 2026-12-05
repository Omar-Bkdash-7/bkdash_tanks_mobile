import 'dart:convert';

import 'package:bkdash_core/bkdash_core.dart';

import '../storage/secure_storage.dart';

/// The resend cooldown of one identity, persisted so a restart does not reset
/// it (design/04, OTP step 2).
///
/// The interval is the backend's `AUTH_OTP_RESEND_SECONDS` default. `/v1/config`
/// carries no field for it yet — its `auth` object has `accessTokenTtlSeconds`
/// only — so this build uses the default rather than inventing a field, and the
/// task record lists the gap.
final class OtpResendCooldown {
  OtpResendCooldown({required this.storage, required this.clock, this.interval = backendDefault});

  /// The backend's default resend interval.
  static const Duration backendDefault = Duration(seconds: 60);

  /// One record for every identity on this device, never one key per address.
  static const String key = 'bkdash.otp.resend';

  final SecureStorage storage;
  final Clock clock;
  final Duration interval;

  /// How long [identity] must still wait, the zero when it may resend now.
  Future<Duration> remaining(String identity) async {
    final startedAt = (await _readAll())[identity];
    if (startedAt == null) return Duration.zero;
    final instant = DateTime.tryParse(startedAt);
    if (instant == null) return Duration.zero;
    final elapsed = clock.now().difference(instant.toUtc());
    if (elapsed.isNegative || elapsed >= interval) return Duration.zero;
    return interval - elapsed;
  }

  Future<bool> mayResend(String identity) async => (await remaining(identity)) == Duration.zero;

  /// Starts the cooldown now, and survives the process being killed.
  Future<void> start(String identity) async {
    final all = await _readAll();
    all[identity] = clock.now().toUtc().toIso8601String();
    await storage.write(key, jsonEncode(all));
  }

  /// Drops every cooldown; called with the session wipe on logout.
  Future<void> clear() => storage.delete(key);

  /// A record this build cannot read is treated as absent: a cooldown must not
  /// block the login screen because it was written by another version.
  Future<Map<String, String>> _readAll() async {
    final raw = await storage.read(key);
    if (raw == null) return {};
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return {};
    }
    if (decoded is! Map<String, Object?>) return {};
    return {
      for (final entry in decoded.entries)
        if (entry.value case final String value) entry.key: value,
    };
  }
}
