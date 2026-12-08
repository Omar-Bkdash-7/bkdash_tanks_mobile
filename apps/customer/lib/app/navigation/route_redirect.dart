import '../routes.dart';

/// Where the app is in its startup and account-state chain.
///
/// It is computed once per redirect from the providers and passed to
/// [redirectFor], so the decision is a pure function a table test can cover
/// without a router, a widget or a network.
enum RouteStage {
  booting,
  startupFailed,
  updateRequired,
  chooseLanguage,
  signedOut,
  sessionLost,
  accountLoading,
  accountFailed,
  notProvisioned,
  pendingApproval,
  active,
  blocked,
}

/// The destination for [location] in [stage], or null to stay.
///
/// [intended] is a validated signed-in target (`AppRoutes.intendedTarget`),
/// carried through Welcome and every gate. [carried] is the `from` query the
/// current location already has, so re-applying a redirect is a no-op and the
/// chain cannot loop.
String? redirectFor({
  required RouteStage stage,
  required String location,
  String? intended,
  String? carried,
}) {
  switch (stage) {
    case RouteStage.booting:
      return _carry(AppRoutes.splash, location, intended, carried);
    case RouteStage.startupFailed:
      return _carry(AppRoutes.startupError, location, intended, carried);
    case RouteStage.updateRequired:
      return _carry(AppRoutes.update, location, intended, carried);
    case RouteStage.chooseLanguage:
      if (location == AppRoutes.language) return null;
      return AppRoutes.withFrom(AppRoutes.language, intended);
    case RouteStage.signedOut:
      // The choice is made: the chooser is behind the user even if it is still
      // the location a back gesture restored.
      if (location == AppRoutes.language) {
        return AppRoutes.withFrom(AppRoutes.welcome, intended);
      }
      if (AppRoutes.public.contains(location)) return null;
      final String? target =
          intended ?? (AppRoutes.signedInOnly.contains(location) ? location : null);
      return AppRoutes.withFrom(AppRoutes.welcome, target);
    case RouteStage.sessionLost:
      // The session ended under the user: the login form says why and already
      // knows the address. The auth routes stay reachable (a new account, a
      // different address), and Login itself is a no-op.
      if (AppRoutes.public.contains(location)) return null;
      final String? target =
          intended ?? (AppRoutes.signedInOnly.contains(location) ? location : null);
      return AppRoutes.withFrom(AppRoutes.login, target);
    case RouteStage.accountLoading:
      return _carry(AppRoutes.splash, location, intended, carried);
    case RouteStage.accountFailed:
      return _carry(AppRoutes.accountError, location, intended, carried);
    case RouteStage.notProvisioned:
      return _carry(AppRoutes.preparing, location, intended, carried);
    case RouteStage.pendingApproval:
      return _carry(AppRoutes.pending, location, intended, carried);
    case RouteStage.blocked:
      return _carry(AppRoutes.blocked, location, intended, carried);
    case RouteStage.active:
      if (AppRoutes.signedInOnly.contains(location)) return null;
      // An unknown deep link keeps the router's error screen instead of being
      // silently replaced by the catalogue.
      if (!AppRoutes.known.contains(location)) return null;
      return intended ?? AppRoutes.catalogue;
  }
}

/// Sends [location] to [route] while keeping [intended] in its `from` query.
///
/// Re-applying the same pair is a no-op: that is what makes the chain
/// loop-free even though every stage may redirect.
String? _carry(String route, String location, String? intended, String? carried) {
  if (location == route && carried == intended) return null;
  return AppRoutes.withFrom(route, intended);
}
