import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';

import '../../features/navigation/domain/staff_module.dart';
import '../routes.dart';

/// Where the app is in its startup, session and role chain.
enum StaffRouteStage {
  booting,
  startupFailed,
  updateRequired,
  onboarding,
  signedOut,
  wrongRole,
  active,
}

/// The destination for [location] in [stage], or null to stay.
///
/// [intended] is a validated signed-in target (`AppRoutes.intendedTarget`),
/// carried through login and onboarding. The function is pure so the whole
/// navigation map can be table-tested without a router or a network.
String? redirectFor({
  required StaffRouteStage stage,
  required String location,
  String? intended,
  String? carried,
  Permissions? permissions,
}) {
  switch (stage) {
    case StaffRouteStage.booting:
      return _carry(AppRoutes.splash, location, intended, carried);
    case StaffRouteStage.startupFailed:
      return _carry(AppRoutes.startupError, location, intended, carried);
    case StaffRouteStage.updateRequired:
      return _carry(AppRoutes.update, location, intended, carried);
    case StaffRouteStage.onboarding:
      if (location == AppRoutes.onboarding) return null;
      return AppRoutes.withFrom(AppRoutes.onboarding, intended);
    case StaffRouteStage.signedOut:
      // Onboarding completed or was skipped: the next screen is sign-in, not
      // the shell. A public auth route stays where it is.
      if (location == AppRoutes.onboarding) {
        return AppRoutes.withFrom(AppRoutes.login, intended);
      }
      if (AppRoutes.public.contains(location)) return null;
      final String? target =
          intended ?? (AppRoutes.intendedOnly.contains(location) ? location : null);
      return AppRoutes.withFrom(AppRoutes.login, target);
    case StaffRouteStage.wrongRole:
      if (location == AppRoutes.wrongApp) return null;
      return AppRoutes.wrongApp;
    case StaffRouteStage.active:
      // An explanation screen is an outcome: once the session is usable it
      // must not be able to hold the user.
      if (location == AppRoutes.wrongApp) return AppRoutes.home;

      // The not-allowed screen decides when the permission arrives; bouncing
      // it here would make its retry impossible to observe.
      if (location == AppRoutes.notAllowed) return null;

      // A target carried from before sign-in is honoured once the shell opens.
      // The current route may already be a shell route (login is the usual
      // case, but a `?from=` on Home must work too), so this checks the target
      // rather than assuming the location is the destination.
      final String? target = intended ?? AppRoutes.intendedTarget(location);
      if (target != null && target != location) {
        final Set<Permission>? targetRequired = requiredPermissionsFor(target);
        if (targetRequired != null && !(permissions?.canAny(targetRequired) ?? false)) {
          return AppRoutes.withFrom(AppRoutes.notAllowed, target);
        }
        return target;
      }

      final Set<Permission>? required = requiredPermissionsFor(location);
      if (required != null && !(permissions?.canAny(required) ?? false)) {
        return AppRoutes.withFrom(AppRoutes.notAllowed, intended ?? location);
      }

      if (AppRoutes.intendedOnly.contains(location)) return null;
      // An unknown deep link keeps the router's error screen instead of being
      // silently replaced by Home.
      if (!AppRoutes.known.contains(location)) return null;
      return intended ?? AppRoutes.home;
  }
}

/// Sends [location] to [route] while keeping [intended] in its `from` query.
///
/// Re-applying the same pair is a no-op, which keeps the redirect chain
/// loop-free even though every stage may redirect.
String? _carry(String route, String location, String? intended, String? carried) {
  final String? target = intended ?? AppRoutes.intendedTarget(location);
  if (location == route && carried == target) return null;
  return AppRoutes.withFrom(route, target);
}
