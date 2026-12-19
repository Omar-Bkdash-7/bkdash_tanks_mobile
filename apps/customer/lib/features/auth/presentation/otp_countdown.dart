import 'dart:async';

import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';

/// The resend cooldown and the server wait of an OTP step.
///
/// Login, code entry and account deletion share this mixin so all three count
/// down from the injected clock the same way and cancel their ticker on reset.
mixin OtpCountdownTimer<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  Timer? _countdownTicker;

  DateTime? cooldownUntil;
  DateTime? limitedUntil;
  String? limitCode;

  /// The seconds left on the resend wait, or null when a resend is allowed.
  int? get cooldownSeconds => secondsLeft(cooldownUntil);

  /// The seconds left on a 429 or lockout, or null when none applies.
  int? get limitedSeconds => secondsLeft(limitedUntil);

  /// Whether a server wait currently blocks the action.
  bool get rateLimited => limitedSeconds != null;

  int? secondsLeft(DateTime? until) {
    if (until == null) return null;
    final int left = until.difference(ref.read(clockProvider).now()).inMilliseconds;
    if (left <= 0) return null;
    return (left / 1000).ceil();
  }

  void startCountdownTicker() {
    _countdownTicker?.cancel();
    _countdownTicker = Timer.periodic(const Duration(seconds: 1), (_) => _onCountdownTick());
  }

  void cancelCountdownTicker() {
    _countdownTicker?.cancel();
    _countdownTicker = null;
  }

  void clearCountdown() {
    cancelCountdownTicker();
    cooldownUntil = null;
    limitedUntil = null;
    limitCode = null;
  }

  void _onCountdownTick() {
    if (!mounted) return;
    final DateTime now = ref.read(clockProvider).now();
    final bool cooldownOver = cooldownUntil == null || !cooldownUntil!.isAfter(now);
    final bool limitOver = limitedUntil == null || !limitedUntil!.isAfter(now);
    if (cooldownOver && limitOver) {
      cancelCountdownTicker();
      setState(() {
        cooldownUntil = null;
        limitedUntil = null;
        limitCode = null;
      });
      return;
    }
    setState(() {
      if (cooldownOver) cooldownUntil = null;
      if (limitOver) {
        limitedUntil = null;
        limitCode = null;
      }
    });
  }
}

/// The localised sentence for a server wait (`otp_locked` or a plain 429).
String otpLimitText(AppLocalizations l10n, String? code, int seconds) {
  return code == 'otp_locked' ? l10n.auth_otp_locked(seconds) : l10n.auth_otp_rate_limited(seconds);
}
