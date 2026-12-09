import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';

/// What the signed-in account may do, derived from the session's claims.
///
/// The UI is gated by these claims **and** the server answers 403 regardless
/// (design/04): this provider decides what is visible, never what is allowed.
/// [PermissionsController.refresh] is the one way a permission change reaches
/// the UI without a restart.
final permissionsProvider = NotifierProvider<PermissionsController, Permissions?>(
  PermissionsController.new,
);

final class PermissionsController extends Notifier<Permissions?> {
  @override
  Permissions? build() {
    final SessionState state = ref.watch(sessionStateProvider);
    return switch (state) {
      SessionSignedIn(:final session) || SessionExpired(:final session) => Permissions.of(session),
      SessionUnknown() || SessionSignedOut() => null,
    };
  }

  /// Re-reads `GET /auth/me` and adopts the server's current claims.
  ///
  /// A 403 handler calls this before showing its "not allowed" state, and a
  /// resume calls it so a permission granted or revoked elsewhere reaches the
  /// navigation without a restart. A failure keeps the token's claims: the
  /// server is still authoritative for every action, so a stale menu is a
  /// smaller problem than a session dropped for a network blip.
  Future<bool> refresh() async {
    final AuthModule module = ref.read(authModuleProvider);
    if (module.controller.session == null) return false;

    try {
      final TokenClaims claims = await module.repository.me();
      await module.controller.applyClaims(claims);
      return true;
    } on AppFailure catch (failure) {
      ref
          .read(loggerProvider)
          .log(
            LogLevel.warning,
            'the current permissions could not be refreshed',
            correlationId: failure.correlationId,
          );
      return false;
    } on Object catch (error, stackTrace) {
      ref
          .read(loggerProvider)
          .log(
            LogLevel.warning,
            'the current permissions could not be read',
            error: error,
            stackTrace: stackTrace,
          );
      return false;
    }
  }
}
