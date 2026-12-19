import 'dart:async';

import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/widgets.dart';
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
  int? get cooldownSeconds => _secondsLeft(cooldownUntil);

  /// The seconds left on a 429 or lockout, or null when none applies.
  int? get limitedSeconds => _secondsLeft(limitedUntil);

  /// Whether a server wait currently blocks the action.
  bool get rateLimited => limitedSeconds != null;

  int? _secondsLeft(DateTime? until) {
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

  /// Focuses [node] once the next frame has laid out the code field.
  void focusCodeAfterFrame(FocusNode node) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) node.requestFocus();
    });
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

/// The localised sentence for a rejected code; the server's attempts left are
/// used when it sent them, and the generic code text otherwise.
String otpRejectedText(AppLocalizations l10n, int? attemptsLeft) {
  return attemptsLeft == null
      ? ErrorMessageResolver(l10n).forCode('invalid_code')
      : l10n.auth_otp_attempts_left(attemptsLeft);
}

/// The wait a limited response imposes; a zero `Retry-After` still blocks the
/// action for one second so the next tap is not immediate.
Duration otpRetryWait(Duration retryAfter) {
  return retryAfter <= Duration.zero ? const Duration(seconds: 1) : retryAfter;
}
