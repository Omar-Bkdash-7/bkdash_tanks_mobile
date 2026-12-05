import 'session.dart';

/// Why the session ended; the login screen shows one notice per reason.
enum SessionLostReason {
  /// The server said the session or its refresh token is invalid, reused or
  /// revoked (design/04): the family is gone and nothing can bring it back.
  revoked,

  /// The session was ended here: the pair could not be stored, the rotated
  /// token could not be read, or the user signed out.
  refused,
}

/// What the login screen says after a session ended, never a silent sign-out.
final class SessionLostNotice {
  const SessionLostNotice({required this.reason, this.correlationId});

  final SessionLostReason reason;

  /// The server's support code, when the end came from an answer it gave.
  final String? correlationId;

  @override
  String toString() => 'SessionLostNotice(${reason.name}, $correlationId)';
}

/// The session state machine of design/04.
sealed class SessionState {
  const SessionState();
}

/// Cold start: the store has not been read yet, so the app shows neither a
/// login screen nor the previous user's data.
final class SessionUnknown extends SessionState {
  const SessionUnknown();
}

/// No session. [notice] is why, when the app did not simply start signed out.
final class SessionSignedOut extends SessionState {
  const SessionSignedOut({this.notice});

  final SessionLostNotice? notice;
}

/// A usable session.
final class SessionSignedIn extends SessionState {
  const SessionSignedIn(this.session);

  final Session session;
}

/// The access token is past its expiry but the pair is still here.
///
/// Offline keeps the session (design/04): the cached lists stay readable and
/// every action that needs the network is disabled with an explanation. A
/// refresh that reaches the server leaves this state one way or the other.
final class SessionExpired extends SessionState {
  const SessionExpired(this.session);

  final Session session;
}
