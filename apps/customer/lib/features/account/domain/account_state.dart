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
  const AccountLoaded(this.profile);

  final AccountProfile profile;
}

/// The profile could not be read; the screen offers a retry and a sign-out.
final class AccountUnavailable extends AccountState {
  const AccountUnavailable(this.error);

  final Object error;
}
