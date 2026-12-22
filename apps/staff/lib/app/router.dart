import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/otp_screen.dart';
import '../features/auth/presentation/staff_only_screen.dart';
import '../features/navigation/presentation/not_allowed_screen.dart';
import '../features/navigation/presentation/staff_shell.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/permissions/application/permissions_controller.dart';
import '../features/preferences/application/preferences_controller.dart';
import '../features/preferences/presentation/settings_screen.dart';
import '../features/startup/presentation/splash_screen.dart';
import '../features/startup/presentation/startup_error_screen.dart';
import '../features/startup/presentation/update_required_screen.dart';
import 'bootstrap.dart';
import 'navigation/route_redirect.dart';
import 'navigation/staff_shell_routes.dart';
import 'navigation/unknown_route_screen.dart';
import 'providers.dart';
import 'routes.dart';

/// The one router of the app.
///
/// The redirect is the navigation map as code: bootstrap first (splash, startup
/// failure, hard update), then onboarding or sign-in, then the staff role, and
/// finally the permission-guarded shell. The decision itself lives in
/// [redirectFor], a pure function, so the table can be tested without a router;
/// this provider only computes the current [StaffRouteStage] and keeps the
/// router refreshing when one of its inputs changes.
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh();
  ref.listen(bootstrapProvider, (_, _) => refresh.ping());
  ref.listen(sessionStateProvider, (_, _) => refresh.ping());
  ref.listen(permissionsProvider, (_, _) => refresh.ping());
  ref.listen(preferencesProvider, (_, _) => refresh.ping());
  ref.onDispose(refresh.dispose);

  final AppConfig appConfig = ref.read(appConfigProvider);
  final String linkHost = appConfig.environment.appLinkHost;
  // Cold start: sanitise the platform's launch route ourselves instead of
  // letting go_router adopt it verbatim. A valid App Link keeps its in-app
  // path (carried through splash, login and onboarding); an invalid host or an
  // unknown path starts the app normally.
  final String initialLocation =
      AppRoutes.coldStartLocation(
        WidgetsBinding.instance.platformDispatcher.defaultRouteName,
        linkHost: linkHost,
      ) ??
      AppRoutes.splash;

  final router = GoRouter(
    initialLocation: initialLocation,
    overridePlatformDefaultLocation: true,
    refreshListenable: refresh,
    redirect: (context, state) {
      // Warm links (and explicit intents that bypass the manifest filter) pass
      // through the same host check; an untrusted URI is dropped to the splash.
      if (!AppRoutes.isTrustedLinkUri(state.uri, linkHost: linkHost)) {
        return AppRoutes.splash;
      }
      final stage = _stage(ref);
      final location = state.matchedLocation;
      final carried = AppRoutes.intendedTarget(state.uri.queryParameters['from']);
      final intended = carried ?? _requestedTarget(state.uri, location);
      return redirectFor(
        stage: stage,
        location: location,
        intended: intended,
        carried: carried,
        permissions: ref.read(permissionsProvider),
      );
    },
    errorBuilder: (context, state) => const UnknownRouteScreen(),
    routes: <RouteBase>[
      GoRoute(path: AppRoutes.splash, builder: (context, state) => const SplashScreen()),
      GoRoute(
        path: AppRoutes.startupError,
        builder: (context, state) => const StartupErrorScreen(),
      ),
      GoRoute(path: AppRoutes.update, builder: (context, state) => const UpdateRequiredScreen()),
      GoRoute(path: AppRoutes.onboarding, builder: (context, state) => const OnboardingScreen()),
      GoRoute(path: AppRoutes.login, builder: (context, state) => const LoginScreen()),
      GoRoute(path: AppRoutes.otp, builder: (context, state) => const OtpScreen()),
      GoRoute(path: AppRoutes.notAllowed, builder: (context, state) => const NotAllowedScreen()),
      GoRoute(path: AppRoutes.wrongApp, builder: (context, state) => const StaffOnlyScreen()),
      GoRoute(path: AppRoutes.settings, builder: (context, state) => const SettingsScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => StaffShell(navigationShell: navigationShell),
        branches: staffShellBranches(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

/// A deep link's own location, when it is a signed-in destination worth
/// carrying through login and onboarding.
String? _requestedTarget(Uri uri, String location) {
  if (!AppRoutes.isIntendedPath(location)) return null;
  final String candidate = uri.hasQuery ? '$location?${uri.query}' : location;
  return AppRoutes.intendedTarget(candidate);
}

/// The current stage of the redirect chain.
StaffRouteStage _stage(Ref ref) {
  final bootstrap = ref.read(bootstrapProvider);
  if (bootstrap.isLoading) return StaffRouteStage.booting;
  if (bootstrap.hasError) return StaffRouteStage.startupFailed;
  if (bootstrap.requireValue.update == UpdateRequirement.hard) {
    return StaffRouteStage.updateRequired;
  }

  final SessionState session = ref.read(sessionStateProvider);
  if (session is SessionUnknown) return StaffRouteStage.booting;
  if (session is SessionSignedOut) {
    // A first launch introduces the app before sign-in. A restored session
    // never does: it already has an account, and blocking it on onboarding
    // would strand a user who cleared preferences but not the keystore.
    if (!ref.read(preferencesProvider).onboardingSeen) return StaffRouteStage.onboarding;
    return StaffRouteStage.signedOut;
  }

  final Session? signedIn = switch (session) {
    SessionSignedIn(:final session) || SessionExpired(:final session) => session,
    _ => null,
  };
  if (signedIn == null) return StaffRouteStage.booting;
  if (!signedIn.role.usesStaffApp) return StaffRouteStage.wrongRole;
  return StaffRouteStage.active;
}

/// A [Listenable] the router can refresh on, fed by the bootstrap, session,
/// permission and preference providers.
final class _RouterRefresh extends ChangeNotifier {
  void ping() => notifyListeners();
}
