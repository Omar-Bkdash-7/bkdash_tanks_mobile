import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth_module.dart';
import '../session/session_controller.dart';
import '../session/session_state.dart';

/// The configured auth stack.
///
/// The app overrides it once at the root with its base URL, logger, store and
/// clock; a test overrides it with an [AuthModule] built on a mock adapter. A
/// default is deliberately absent: an app that forgot the override should fail
/// at startup, not talk to an invented origin.
final authModuleProvider = Provider<AuthModule>((ref) {
  throw UnimplementedError('authModuleProvider must be overridden with the app\'s AuthModule');
});

/// The one session controller of the app.
///
/// It is kept alive for the whole app: every screen and every 401 shares the
/// same single-flight refresh (design/04). Disposing the provider closes the
/// session stream and the socket pool.
final sessionControllerProvider = Provider<SessionController>((ref) {
  final AuthModule module = ref.watch(authModuleProvider);
  ref.onDispose(() => unawaited(module.dispose()));
  return module.controller;
});

/// The session state a widget watches, starting from the controller's current
/// state rather than an `AsyncLoading` placeholder.
final sessionStateProvider = NotifierProvider<SessionStateNotifier, SessionState>(
  SessionStateNotifier.new,
);

/// Mirrors [SessionController.states] into a Riverpod notifier.
///
/// The stream is the source of truth; the notifier only gives widgets a
/// synchronous state and a rebuild when it changes. The subscription is
/// cancelled with the provider, so a disposed scope cannot keep a controller
/// alive.
final class SessionStateNotifier extends Notifier<SessionState> {
  @override
  SessionState build() {
    final SessionController controller = ref.watch(sessionControllerProvider);
    final StreamSubscription<SessionState> subscription = controller.states.listen(
      (state) => this.state = state,
    );
    ref.onDispose(subscription.cancel);
    return controller.state;
  }
}
