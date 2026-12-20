import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:dio/dio.dart';

import 'repository/auth_repository.dart';
import 'session/session_controller.dart';
import 'session/session_store.dart';

/// The wired auth stack: one HTTP client, the repository on top of it and the
/// session state machine that both share.
///
/// The construction is deliberately two-phase. The HTTP stack asks the session
/// for the current token (and, on a 401, for a single-flight refresh), while the
/// session asks the repository for the refresh call — a cycle at the type level
/// that a `late` reference closes at construction time, before any request can
/// run.
///
/// The app overrides `authModuleProvider` with one of these; a test builds the
/// same object with a `MockDioAdapter` and an in-memory store, so the session
/// state machine is exercised through the real transport.
final class AuthModule {
  AuthModule._({required this.http, required this.repository, required this.controller});

  factory AuthModule({
    required Uri baseUrl,
    required BkdashLogger logger,
    required SessionStore store,
    required Clock clock,
    HttpClientAdapter? adapter,
    Duration connectTimeout = const Duration(seconds: 10),
    Duration receiveTimeout = const Duration(seconds: 30),
    Duration sendTimeout = const Duration(seconds: 30),
  }) {
    late final AuthModule module;
    final BkdashHttp http = BkdashHttp(
      baseUrl: baseUrl,
      logger: logger,
      accessToken: () => module.controller.accessToken(),
      onUnauthorized: () => module._refreshForRetry(),
      adapter: adapter,
      connectTimeout: connectTimeout,
      receiveTimeout: receiveTimeout,
      sendTimeout: sendTimeout,
    );
    final AuthRepository repository = AuthRepository(http.api, clock);
    final SessionController controller = SessionController(
      store: store,
      clock: clock,
      refreshTokens: repository.refresh,
      logger: logger,
    );
    module = AuthModule._(http: http, repository: repository, controller: controller);
    return module;
  }

  /// The `/v1` transport, shared with every other repository of the app.
  final BkdashHttp http;

  /// Whether [dispose] already ran; the call is intentionally idempotent.
  bool _disposed = false;

  /// The auth endpoints in the app's types.
  final AuthRepository repository;

  /// The single-flight session state machine.
  final SessionController controller;

  /// Registers this device for push notifications (P0.7).
  ///
  /// The caller removes the device before signing out; a row whose token is
  /// no longer available cannot be found by the server later.
  Future<String> registerDevice({
    required String token,
    required RegisterDeviceBodyPlatform platform,
    String? locale,
  }) => repository.registerDevice(token: token, platform: platform, locale: locale);

  /// Removes one device of the current session (opt-out/logout).
  Future<void> removeDevice(String deviceId) => repository.removeDevice(deviceId);

  /// Signs out: the server revoke is best effort, the local wipe is not.
  ///
  /// Design/04: a device that kept the previous user's session after a failed
  /// logout would hand it to the next person who signs in, so [SessionController.signOut]
  /// runs whatever the call answered.
  Future<void> signOut() async {
    final session = controller.session;
    if (session != null) {
      try {
        await repository.logout(session.tokens.refreshToken);
      } on Object {
        // Offline, a revoked family or a malformed answer: the local wipe
        // below is the promise, and the controller logs the state it reaches.
      }
    }
    await controller.signOut();
  }

  /// Closes the session stream and the socket pool.
  ///
  /// Idempotent: the owning provider and a test tear-down may both call it,
  /// and closing an already-closed transport is not an error.
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await controller.dispose();
    await http.dispose();
  }

  Future<bool> _refreshForRetry() async {
    try {
      await controller.refresh();
      return true;
    } on AppFailure {
      // The controller has already wiped the session and published the notice;
      // the original 401 is the failure the caller should see.
      return false;
    }
  }
}
