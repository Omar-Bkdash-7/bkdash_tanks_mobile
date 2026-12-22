import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';

import 'session.dart';
import 'session_state.dart';
import 'session_store.dart';
import 'token_claims.dart';
import 'token_pair.dart';

/// Turns a refresh token into a new pair.
///
/// The HTTP call is not made here: the endpoint belongs to the generated client
/// (P2.1) and the Dio stack (P2.2), so the caller passes the call in and this
/// package owns the state machine around it. Nothing in this file knows a URL.
typedef RefreshTokens = Future<TokenPair> Function(String refreshToken);

/// The session state machine of design/04.
///
/// It is provider-agnostic: the first Riverpod provider belongs to P2.2's graph
/// (ADR-002), so the app watches [states] and wraps it.
///
/// Three rules are the whole point of the file:
/// * **single flight** — every concurrent 401, a request about to use a token
///   inside [proactiveWindow], and a resume inside it await one shared refresh,
///   because a second refresh with the old token revokes the family;
/// * **persist before release** — the rotated pair reaches the store before a
///   waiter is released, so a request never retries with a token the disk does
///   not have;
/// * **loud failure** — a storage outage or a revoked family ends the session
///   with a notice, never as a silent 200 or a silent logout.
///
/// There is no background timer. A suspended app does not run one, so a timer
/// would miss the long background stay anyway: [resumed] refreshes when the
/// app comes back inside the window, [restore] refreshes an expiring pair
/// before the first screen asks for data, and [accessToken] checks again before
/// any request leaves. All of them share [refresh].
final class SessionController {
  SessionController({
    required this.store,
    required this.clock,
    required this.refreshTokens,
    this.logger = const NoopLogger(),
    this.proactiveWindow = const Duration(seconds: 60),
  });

  final SessionStore store;
  final Clock clock;
  final RefreshTokens refreshTokens;
  final BkdashLogger logger;

  /// The window before expiry in which [accessToken] and [resumed] refresh:
  /// design/04's exp − 60 s.
  final Duration proactiveWindow;

  final StreamController<SessionState> _states = StreamController<SessionState>.broadcast();
  SessionState _state = const SessionUnknown();
  Future<Session>? _refreshing;

  SessionState get state => _state;

  /// Every state, so a widget can show the login screen, the expiry notice or
  /// the signed-in shell from one stream.
  Stream<SessionState> get states => _states.stream;

  /// The session in both states that carry one; null while signed out.
  Session? get session => switch (_state) {
    SessionUnknown() || SessionSignedOut() => null,
    SessionSignedIn(:final session) || SessionExpired(:final session) => session,
  };

  /// Reads the store once, at cold start.
  ///
  /// A store that cannot be read is a signed-out app, not a crash: the app
  /// shows the login screen, and the warning names the keystore rather than the
  /// user's token.
  Future<void> restore() async {
    final Session? stored;
    try {
      stored = await store.read();
    } catch (error, stackTrace) {
      logger.log(
        LogLevel.warning,
        'the session store could not be read',
        error: error,
        stackTrace: stackTrace,
      );
      _set(const SessionSignedOut());
      return;
    }
    if (stored == null) {
      _set(const SessionSignedOut());
      return;
    }
    if (!_expiresSoon(stored)) {
      _set(SessionSignedIn(stored));
      return;
    }

    // The access token is already old: refresh before the first screen asks for
    // data, so the app does not open on a list it cannot load.
    _set(SessionExpired(stored));
    try {
      await refresh();
    } on AppFailure {
      // The state already says what happened: expired (offline keeps the
      // session) or signed out with a notice.
    }
  }

  /// A token a request may use, refreshed when it is inside the window.
  ///
  /// Every caller shares [refresh], so two screens opening at once still make
  /// one call.
  Future<String> accessToken() async {
    final current = session;
    if (current == null) {
      throw const UnauthorizedFailure(message: 'there is no session');
    }
    if (!_expiresSoon(current)) return current.tokens.accessToken;
    final refreshed = await refresh();
    return refreshed.tokens.accessToken;
  }

  /// Refreshes once for however many callers ask at the same time.
  Future<Session> refresh() {
    final pending = _refreshing;
    if (pending != null) return pending;
    final future = _refreshOnce();
    _refreshing = future;
    return future.whenComplete(() => _refreshing = null);
  }

  /// Opens the session `verifyOtp` answered, and stores it before returning.
  Future<Session> signIn(TokenPair tokens) async {
    final session = Session(
      claims: TokenClaims.fromAccessToken(tokens.accessToken),
      tokens: tokens,
    );
    await store.write(session);
    _set(SessionSignedIn(session));
    return session;
  }

  /// Replaces the claims of the current session after `GET /auth/me` answered.
  ///
  /// A token's claims are a snapshot of the moment it was issued; `/auth/me`
  /// is how a permission change reaches an already signed-in device without
  /// waiting for a refresh. The token pair is untouched, so this is not a
  /// rotation and does not consume the refresh family.
  ///
  /// The write is best effort: a keystore that refuses the updated record must
  /// not hide a permission the server just granted, and the next `/auth/me`
  /// after a restart will write it again.
  Future<Session> applyClaims(TokenClaims claims) async {
    final Session? current = session;
    if (current == null) {
      throw const UnauthorizedFailure(message: 'there is no session to update');
    }

    final updated = Session(claims: claims, tokens: current.tokens);
    try {
      await store.write(updated);
    } catch (error, stackTrace) {
      logger.log(
        LogLevel.warning,
        'the refreshed claims could not be stored',
        error: error,
        stackTrace: stackTrace,
      );
    }

    _set(_state is SessionExpired ? SessionExpired(updated) : SessionSignedIn(updated));
    return updated;
  }

  /// Refreshes on resume when the token is inside the window; otherwise it
  /// does nothing, because a resume is not a reason to rotate a pair.
  Future<void> resumed() async {
    final current = session;
    if (current == null || !_expiresSoon(current)) return;
    try {
      await refresh();
    } on AppFailure {
      // The state says why; the screen shows offline or the notice.
    }
  }

  /// Signs out here, whether or not the server call reached it.
  ///
  /// The repository calls `POST /auth/logout` first and calls this whatever the
  /// answer: a device that kept the previous user's session after a failed
  /// logout would hand it to the next person who signs in.
  Future<void> signOut() async {
    try {
      await store.clear();
    } catch (error, stackTrace) {
      logger.log(
        LogLevel.error,
        'the session store could not be cleared on sign-out',
        error: error,
        stackTrace: stackTrace,
      );
    }
    _set(const SessionSignedOut());
  }

  /// Releases the stream; the app calls it when the scope is disposed.
  Future<void> dispose() => _states.close();

  Future<Session> _refreshOnce() async {
    final current = session;
    if (current == null) {
      throw const UnauthorizedFailure(message: 'there is no session to refresh');
    }

    final TokenPair rotated;
    try {
      rotated = await refreshTokens(current.tokens.refreshToken);
    } on UnauthorizedFailure catch (failure) {
      // invalid, reused or revoked: the family is dead on the server, and
      // keeping the record would only fail the next request again.
      await _lose(SessionLostReason.revoked, failure.correlationId, failure);
      rethrow;
    } on NetworkFailure catch (failure) {
      // Offline keeps the session (design/04): the lists stay readable and the
      // expiry is visible instead of a login screen nobody asked for.
      _expireOrKeep(current);
      logger.log(
        LogLevel.info,
        'the session refresh could not reach the server',
        fields: {'reason': 'network'},
        correlationId: failure.correlationId,
      );
      rethrow;
    } on TimeoutFailure catch (failure) {
      _expireOrKeep(current);
      logger.log(
        LogLevel.info,
        'the session refresh timed out',
        fields: {'reason': 'timeout'},
        correlationId: failure.correlationId,
      );
      rethrow;
    } on AppFailure {
      _expireOrKeep(current);
      rethrow;
    } catch (error, stackTrace) {
      // The refresh answer is not a pair this build can read. The server has
      // already rotated the family, so the old token is dead: keeping the
      // session would only fail the next request, and a loud end is honest.
      await _lose(SessionLostReason.refused, null, error, stackTrace: stackTrace);
      throw const UnauthorizedFailure(message: 'the refresh answer cannot be read');
    }

    final TokenClaims claims;
    try {
      claims = TokenClaims.fromAccessToken(rotated.accessToken);
    } on FormatException catch (error) {
      await _lose(SessionLostReason.refused, null, error);
      throw const UnauthorizedFailure(message: 'the rotated access token cannot be read');
    }

    final refreshed = Session(claims: claims, tokens: rotated);
    try {
      await store.write(refreshed);
    } catch (error, stackTrace) {
      // The server rotated and the device could not keep the pair: the old
      // refresh token is already dead, so this session cannot be recovered.
      await _lose(SessionLostReason.refused, null, error, stackTrace: stackTrace);
      throw const UnauthorizedFailure(message: 'the rotated session could not be stored');
    }

    // Only now are the waiters released: the token they are about to use is
    // the one on the disk, so a kill right here leaves a working session.
    _set(SessionSignedIn(refreshed));
    return refreshed;
  }

  Future<void> _lose(
    SessionLostReason reason,
    String? correlationId,
    Object? error, {
    StackTrace? stackTrace,
  }) async {
    try {
      await store.clear();
    } catch (clearError, clearStack) {
      logger.log(
        LogLevel.error,
        'the session store could not be cleared after a failure',
        error: clearError,
        stackTrace: clearStack,
      );
    }
    logger.log(
      LogLevel.warning,
      switch (reason) {
        SessionLostReason.revoked => 'the session was revoked',
        SessionLostReason.refused => 'the session ended here',
      },
      fields: {'reason': reason.name},
      error: error,
      stackTrace: stackTrace,
      correlationId: correlationId,
    );
    _set(
      SessionSignedOut(
        notice: SessionLostNotice(reason: reason, correlationId: correlationId),
      ),
    );
  }

  void _expireOrKeep(Session current) {
    _set(
      current.tokens.expiresWithin(Duration.zero, clock.now())
          ? SessionExpired(current)
          : SessionSignedIn(current),
    );
  }

  bool _expiresSoon(Session session) => session.tokens.expiresWithin(proactiveWindow, clock.now());

  void _set(SessionState state) {
    _state = state;
    if (_states.isClosed) return;
    _states.add(state);
  }
}
