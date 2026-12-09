import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/bootstrap.dart';
import '../../../app/providers.dart';
import '../data/otp_cooldown_store.dart';
import '../domain/otp_cooldown.dart';

/// What one `POST /auth/otp/request` attempt produced.
sealed class OtpRequestResult {
  const OtpRequestResult();
}

/// The request was accepted. The server's answer is neutral by design, so the
/// screen starts the cooldown it returns instead of reading the body.
final class OtpCodeSent extends OtpRequestResult {
  const OtpCodeSent(this.cooldown);

  final OtpCooldown cooldown;
}

/// The request hit a 429. The cooldown is the server's `Retry-After`, persisted
/// so a restart does not immediately ask again.
final class OtpRequestLimited extends OtpRequestResult {
  const OtpRequestLimited({required this.failure, required this.cooldown});

  final RateLimitedFailure failure;
  final OtpCooldown cooldown;
}

/// Any other refusal: transport, server or an unexpected answer.
final class OtpRequestFailed extends OtpRequestResult {
  const OtpRequestFailed(this.failure);

  final AppFailure failure;
}

/// What one `POST /auth/otp/verify` attempt produced.
sealed class OtpVerifyResult {
  const OtpVerifyResult();
}

/// The code was correct; the caller opens the session with [tokens].
final class OtpVerified extends OtpVerifyResult {
  const OtpVerified(this.tokens);

  final TokenPair tokens;
}

/// The code was wrong (`401 invalid_code`). [attemptsLeft] is the server's
/// count, or null when it refused without counting (`not_found`).
final class OtpCodeRejected extends OtpVerifyResult {
  const OtpCodeRejected(this.attemptsLeft);

  final int? attemptsLeft;
}

/// The code is locked out or the route budget is spent (`429`).
final class OtpVerifyLimited extends OtpVerifyResult {
  const OtpVerifyLimited(this.failure);

  final RateLimitedFailure failure;
}

/// Any other refusal: transport, server or an unexpected answer.
final class OtpVerifyFailed extends OtpVerifyResult {
  const OtpVerifyFailed(this.failure);

  final AppFailure failure;
}

/// The use cases behind the login and code screens.
///
/// The two endpoints and the persisted cooldown are the whole feature; the
/// screens own their field values and their copy. A repository failure is a
/// value here, never an exception the widget layer has to catch.
final class OtpService {
  const OtpService(this._repository, this._store, this._clock, this._resendInterval);

  final AuthRepository _repository;
  final OtpCooldownStore _store;
  final Clock _clock;

  /// `auth.otpResendIntervalSeconds` from `/v1/config`: the number auth itself
  /// enforces, never an app constant.
  final Duration _resendInterval;

  /// The active wait for [email], or null when a request may be sent.
  Future<OtpCooldown?> activeCooldown(String email) async {
    final OtpCooldown? stored = await _store.read();
    if (stored == null || !stored.isFor(email)) return null;
    return stored.isActiveAt(_clock.now()) ? stored : null;
  }

  /// Requests a code and starts the persisted wait.
  ///
  /// A 429 still writes the server's `Retry-After`, so retrying after a restart
  /// cannot grow the budget; any other failure leaves the stored record alone.
  Future<OtpRequestResult> request(String email) async {
    final String address = email.trim();
    try {
      await _repository.requestOtp(address);
      return OtpCodeSent(await _remember(address, _resendInterval));
    } on RateLimitedFailure catch (failure) {
      return OtpRequestLimited(
        failure: failure,
        cooldown: await _remember(address, failure.retryAfter),
      );
    } on AppFailure catch (failure) {
      return OtpRequestFailed(failure);
    }
  }

  /// Claims [code] for [email].
  Future<OtpVerifyResult> verify({required String email, required String code}) async {
    try {
      final TokenPair tokens = await _repository.verifyOtp(email: email.trim(), code: code.trim());
      return OtpVerified(tokens);
    } on UnauthorizedFailure catch (failure) {
      return OtpCodeRejected(failure.attemptsLeft);
    } on RateLimitedFailure catch (failure) {
      return OtpVerifyLimited(failure);
    } on AppFailure catch (failure) {
      return OtpVerifyFailed(failure);
    }
  }

  Future<OtpCooldown> _remember(String email, Duration wait) async {
    final OtpCooldown cooldown = OtpCooldown(email: email, notBefore: _clock.now().add(wait));
    await _store.write(cooldown);
    return cooldown;
  }
}

/// The platform store the cooldown is persisted to; a test overrides it with an
/// in-memory one, so no widget test needs a preference channel.
final otpCooldownStoreProvider = Provider<OtpCooldownStore>((ref) {
  return SharedPreferencesOtpCooldownStore();
});

/// The OTP use cases over the app's one auth stack and the bootstrap config.
///
/// The resend interval is read from the loaded bootstrap, never from a constant:
/// a deployment that raises it changes the countdown without an app release.
final otpServiceProvider = Provider<OtpService>((ref) {
  final Bootstrap bootstrap = ref.watch(bootstrapProvider).requireValue;
  return OtpService(
    ref.watch(authModuleProvider).repository,
    ref.watch(otpCooldownStoreProvider),
    ref.watch(clockProvider),
    Duration(seconds: bootstrap.systemConfig.otpResendIntervalSeconds),
  );
});
