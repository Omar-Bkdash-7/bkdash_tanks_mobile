import 'account_profile.dart';

/// The account answers the app can hold.
///
/// A failed `GET /me` is deliberately a value, not a thrown provider error:
/// Riverpod's automatic retry would otherwise turn the retryable screen into a
/// spinner/error loop, and the design gives the retry to the user.
sealed class AccountState {
  const AccountState();
}

/// No session: the gate must not call `/me` and holds no profile.
final class AccountSignedOut extends AccountState {
  const AccountSignedOut();
}

/// The profile was read; [profile] carries the gate.
final class AccountLoaded extends AccountState {
  const AccountLoaded(this.profile, {this.provisioningTimedOut = false});

  final AccountProfile profile;

  /// The bounded provisioning poll is spent and `/me` still has no customer.
  ///
  /// It is data, not a thrown error: Preparing keeps the last known gate on
  /// screen and replaces its spinner with the “taking longer” message. A
  /// manual check starts a fresh budget and clears the flag.
  final bool provisioningTimedOut;
}

/// The profile could not be read; the screen offers a retry and a sign-out.
final class AccountUnavailable extends AccountState {
  const AccountUnavailable(this.error);

  final Object error;
}
