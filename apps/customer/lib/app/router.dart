import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/account/presentation/account_screen.dart';
import '../features/account_gate/presentation/blocked_screen.dart';
import '../features/account_gate/presentation/pending_screen.dart';
import '../features/account_gate/presentation/preparing_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/register_screen.dart';
import '../features/catalogue/presentation/catalogue_screen.dart';
import '../features/orders/presentation/orders_screen.dart';
import '../features/startup/presentation/splash_screen.dart';
import '../features/startup/presentation/startup_error_screen.dart';
import '../features/startup/presentation/update_required_screen.dart';
import '../features/statement/presentation/statement_screen.dart';
import '../features/welcome/presentation/welcome_screen.dart';
import 'bootstrap.dart';
import 'routes.dart';
import 'shell.dart';

/// The one router of the app.
///
/// The redirect is the navigation map as code: bootstrap first (splash, startup
/// failure, hard update), then the session (Welcome when signed out, the shell
/// when signed in). The account gates are routes C0.3 activates once the state
/// matrix exists; today nothing selects them.
///
/// [GoRouter] re-runs the redirect on every session or bootstrap change because
/// both providers are mirrored into [refresh].
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh();
  ref.listen(bootstrapProvider, (_, _) => refresh.ping());
  ref.listen(sessionStateProvider, (_, _) => refresh.ping());
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    redirect: (context, state) => _redirect(ref, state.matchedLocation),
    errorBuilder: (context, state) => const _UnknownRouteScreen(),
    routes: <RouteBase>[
      GoRoute(path: AppRoutes.splash, builder: (context, state) => const SplashScreen()),
      GoRoute(
        path: AppRoutes.startupError,
        builder: (context, state) => const StartupErrorScreen(),
      ),
      GoRoute(path: AppRoutes.update, builder: (context, state) => const UpdateRequiredScreen()),
      GoRoute(path: AppRoutes.welcome, builder: (context, state) => const WelcomeScreen()),
      GoRoute(path: AppRoutes.login, builder: (context, state) => const LoginScreen()),
      GoRoute(path: AppRoutes.register, builder: (context, state) => const RegisterScreen()),
      GoRoute(path: AppRoutes.preparing, builder: (context, state) => const PreparingScreen()),
      GoRoute(path: AppRoutes.pending, builder: (context, state) => const PendingScreen()),
      GoRoute(path: AppRoutes.blocked, builder: (context, state) => const BlockedScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => AppShell(navigationShell: navigationShell),
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.catalogue,
                builder: (context, state) => const CatalogueScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(path: AppRoutes.orders, builder: (context, state) => const OrdersScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.statement,
                builder: (context, state) => const StatementScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(path: AppRoutes.account, builder: (context, state) => const AccountScreen()),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

String? _redirect(Ref ref, String location) {
  final bootstrap = ref.read(bootstrapProvider);
  if (bootstrap.isLoading) {
    return location == AppRoutes.splash ? null : AppRoutes.splash;
  }
  if (bootstrap.hasError) {
    return location == AppRoutes.startupError ? null : AppRoutes.startupError;
  }
  if (bootstrap.requireValue.update == UpdateRequirement.hard) {
    return location == AppRoutes.update ? null : AppRoutes.update;
  }

  final session = ref.read(sessionStateProvider);
  if (session is SessionUnknown) {
    return location == AppRoutes.splash ? null : AppRoutes.splash;
  }
  if (session is SessionSignedOut) {
    return AppRoutes.public.contains(location) ? null : AppRoutes.welcome;
  }

  // Signed in or expired (offline keeps the session, design/04): the shell is
  // the only place to be. A deep link whose target is a shell branch is kept.
  return AppRoutes.public.contains(location) || AppRoutes.startup.contains(location)
      ? AppRoutes.catalogue
      : null;
}

/// A [Listenable] the router can refresh on, fed by the two bootstrap inputs.
final class _RouterRefresh extends ChangeNotifier {
  void ping() => notifyListeners();
}

class _UnknownRouteScreen extends StatelessWidget {
  const _UnknownRouteScreen();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(BkdSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.link_off, size: 40, color: Theme.of(context).colorScheme.onSurfaceVariant),
              const SizedBox(height: BkdSpacing.md),
              Text(l10n.route_not_found_title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: BkdSpacing.xs),
              Text(
                l10n.route_not_found_body,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: BkdSpacing.lg),
              BkdButton(
                label: l10n.welcome_sign_in,
                onPressed: () => context.go(AppRoutes.welcome),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
