import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/account/application/account_controller.dart';
import '../features/account/domain/account_profile.dart';
import '../features/account/domain/account_state.dart';
import '../features/account/presentation/account_screen.dart';
import '../features/account/presentation/delete_account_screen.dart';
import '../features/account_gate/presentation/account_error_screen.dart';
import '../features/account_gate/presentation/blocked_screen.dart';
import '../features/account_gate/presentation/pending_screen.dart';
import '../features/account_gate/presentation/preparing_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/otp_screen.dart';
import '../features/auth/presentation/register_screen.dart';
import '../features/cart/presentation/cart_screen.dart';
import '../features/catalogue/domain/catalog_item.dart';
import '../features/catalogue/presentation/catalogue_item_screen.dart';
import '../features/catalogue/presentation/catalogue_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/orders/presentation/checkout_screen.dart';
import '../features/orders/presentation/order_detail_screen.dart';
import '../features/orders/presentation/orders_screen.dart';
import '../features/preferences/application/preferences_controller.dart';
import '../features/preferences/presentation/settings_screen.dart';
import '../features/startup/presentation/splash_screen.dart';
import '../features/startup/presentation/startup_error_screen.dart';
import '../features/startup/presentation/update_required_screen.dart';
import '../features/statement/presentation/statement_screen.dart';
import '../features/welcome/presentation/welcome_screen.dart';
import 'bootstrap.dart';
import 'navigation/route_redirect.dart';
import 'providers.dart';
import 'routes.dart';
import 'shell.dart';

/// The one router of the app.
///
/// The redirect is the navigation map as code: bootstrap first (splash, startup
/// failure, hard update), then the session (Welcome when signed out), then the
/// account gate (Preparing/Pending/Blocked) and finally the shell. The decision
/// itself lives in [redirectFor], a pure function, so the table can be tested
/// without a router; this provider only computes the current [RouteStage] and
/// keeps the router refreshing when one of its three inputs changes.
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh();
  ref.listen(bootstrapProvider, (_, _) => refresh.ping());
  ref.listen(sessionStateProvider, (_, _) => refresh.ping());
  ref.listen(accountProfileProvider, (_, _) => refresh.ping());
  ref.listen(preferencesProvider, (_, _) => refresh.ping());
  ref.onDispose(refresh.dispose);

  final AppConfig appConfig = ref.read(appConfigProvider);
  final String linkHost = appConfig.environment.appLinkHost;
  // Cold start: sanitise the platform's launch route ourselves instead of
  // letting go_router adopt it verbatim. A valid App Link keeps its in-app
  // path (carried through splash, login and the gates); an invalid host or an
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
      return redirectFor(stage: stage, location: location, intended: intended, carried: carried);
    },
    errorBuilder: (context, state) => const _UnknownRouteScreen(),
    routes: <RouteBase>[
      GoRoute(path: AppRoutes.splash, builder: (context, state) => const SplashScreen()),
      GoRoute(
        path: AppRoutes.startupError,
        builder: (context, state) => const StartupErrorScreen(),
      ),
      GoRoute(path: AppRoutes.update, builder: (context, state) => const UpdateRequiredScreen()),
      GoRoute(path: AppRoutes.onboarding, builder: (context, state) => const OnboardingScreen()),
      GoRoute(path: AppRoutes.welcome, builder: (context, state) => const WelcomeScreen()),
      GoRoute(path: AppRoutes.login, builder: (context, state) => const LoginScreen()),
      GoRoute(path: AppRoutes.register, builder: (context, state) => const RegisterScreen()),
      GoRoute(path: AppRoutes.otp, builder: (context, state) => const OtpScreen()),
      GoRoute(path: AppRoutes.preparing, builder: (context, state) => const PreparingScreen()),
      GoRoute(path: AppRoutes.pending, builder: (context, state) => const PendingScreen()),
      GoRoute(path: AppRoutes.blocked, builder: (context, state) => const BlockedScreen()),
      GoRoute(
        path: AppRoutes.accountError,
        builder: (context, state) => const AccountErrorScreen(),
      ),
      GoRoute(
        path: AppRoutes.deleteAccount,
        builder: (context, state) => const DeleteAccountScreen(),
      ),
      GoRoute(path: AppRoutes.settings, builder: (context, state) => const SettingsScreen()),
      GoRoute(path: AppRoutes.cart, builder: (context, state) => const CartScreen()),
      GoRoute(path: AppRoutes.checkout, builder: (context, state) => const CheckoutScreen()),
      GoRoute(
        path: '${AppRoutes.order}/:orderId',
        builder: (context, state) =>
            OrderDetailScreen(orderId: Uri.decodeComponent(state.pathParameters['orderId'] ?? '')),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => AppShell(navigationShell: navigationShell),
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.catalogue,
                builder: (context, state) => const CatalogueScreen(),
                routes: <RouteBase>[
                  // Inside the catalogue branch, so the bottom navigation stays
                  // and a tab switch restores both the list and the detail.
                  GoRoute(
                    path: 'item/:sku',
                    builder: (context, state) => CatalogueItemScreen(
                      sku: state.pathParameters['sku'] ?? '',
                      initial: state.extra is CatalogItem ? state.extra! as CatalogItem : null,
                    ),
                  ),
                ],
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

/// A deep link's own location, when it is a signed-in destination worth
/// carrying through Welcome and the gates.
String? _requestedTarget(Uri uri, String location) {
  if (!AppRoutes.isSignedInLocation(location)) return null;
  final String candidate = uri.hasQuery ? '$location?${uri.query}' : location;
  return AppRoutes.intendedTarget(candidate);
}

/// The current stage of the redirect chain.
RouteStage _stage(Ref ref) {
  final bootstrap = ref.read(bootstrapProvider);
  if (bootstrap.isLoading) return RouteStage.booting;
  if (bootstrap.hasError) return RouteStage.startupFailed;
  if (bootstrap.requireValue.update == UpdateRequirement.hard) {
    return RouteStage.updateRequired;
  }

  final session = ref.read(sessionStateProvider);
  if (session is SessionUnknown) return RouteStage.booting;
  if (session is SessionSignedOut) {
    // A first launch introduces the app before Welcome. A restored session
    // never does: it already has an account, and blocking it on onboarding
    // would strand a user who cleared the app's preferences but not the
    // keystore.
    if (!ref.read(preferencesProvider).onboardingSeen) return RouteStage.onboarding;
    // A session that ended on the server or could not be kept has a notice;
    // that is the one signed-out case that opens Login instead of Welcome.
    return session.notice == null ? RouteStage.signedOut : RouteStage.sessionLost;
  }

  final AsyncValue<AccountState> account = ref.read(accountProfileProvider);
  if (account.isLoading && !account.hasValue) return RouteStage.accountLoading;

  final AccountState? accountState = account.value;
  if (accountState == null) return RouteStage.accountLoading;

  return switch (accountState) {
    // A session change is not a failure: the account notifier rebuilds after
    // the new session and briefly still holds the signed-out value. Treat it
    // as loading so a login does not flash the retryable error screen; only an
    // actual failed read is a failure.
    AccountSignedOut() => RouteStage.accountLoading,
    AccountUnavailable() => RouteStage.accountFailed,
    AccountLoaded(:final profile) => switch (profile.gate) {
      CustomerGate.notProvisioned => RouteStage.notProvisioned,
      CustomerGate.pendingApproval => RouteStage.pendingApproval,
      CustomerGate.active => RouteStage.active,
      CustomerGate.blocked => RouteStage.blocked,
    },
  };
}

/// A [Listenable] the router can refresh on, fed by the bootstrap, session and
/// account providers.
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
