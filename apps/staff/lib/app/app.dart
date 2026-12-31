import 'dart:async';

import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

import '../features/app_lock/application/app_lock_controller.dart';
import '../features/app_lock/presentation/app_lock_screen.dart';
import '../features/notifications/application/notification_tap_sync.dart';
import '../features/notifications/application/push_permission_controller.dart';
import '../features/notifications/application/push_registration.dart';
import '../features/permissions/application/permissions_controller.dart';
import '../features/preferences/application/preferences_controller.dart';
import '../features/preferences/domain/app_preferences.dart';
import '../features/procurement/application/purchase_invoice_transitions.dart';
import '../features/production/application/run_transitions.dart';
import '../features/sales/application/invoice_transitions.dart';
import 'connectivity.dart';
import 'providers.dart';
import 'router.dart';

/// The overrides every staff boot applies: the compiled configuration and the
/// auth stack built from it.
///
/// `main` mounts them on the root [ProviderScope]; a test spreads this list and
/// adds its fakes, so the app's real wiring is exercised rather than rebuilt.
List<Override> staffAppOverrides(AppConfig config) => <Override>[
  appConfigProvider.overrideWithValue(config),
  // The provider the auth package exposes is the seam every session consumer
  // reads; the app's own stack is what fills it.
  authModuleProvider.overrideWith((ref) => ref.watch(authStackProvider)),
];

/// The staff app root.
///
/// It owns the shared theme, localisations and router. It must be mounted under
/// the root [ProviderScope] (`main` does it; a test wraps it with
/// [staffAppOverrides] and its own fakes).
///
/// It also owns the one lifecycle subscription: a resume refreshes the token
/// inside its window and re-reads `/auth/me`, so a permission granted while the
/// app was in the background reaches the shell without a restart.
class BkdashStaffApp extends ConsumerStatefulWidget {
  const BkdashStaffApp({super.key});

  @override
  ConsumerState<BkdashStaffApp> createState() => _BkdashStaffAppState();
}

class _BkdashStaffAppState extends ConsumerState<BkdashStaffApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final AppLockController lock = ref.read(appLockProvider.notifier);
    if (state == AppLifecycleState.paused) {
      lock.paused();
      return;
    }
    if (state != AppLifecycleState.resumed) return;
    lock.resumed();
    // The OS permission can change in phone settings while the app is away.
    unawaited(ref.read(pushPermissionProvider.notifier).refresh());

    final SessionState session = ref.read(sessionStateProvider);
    if (session is! SessionSignedIn && session is! SessionExpired) return;

    unawaited(ref.read(sessionControllerProvider).resumed());
    unawaited(ref.read(permissionsProvider.notifier).refresh());
  }

  @override
  Future<bool> didPopRoute() async {
    if (!mounted) return true;
    final router = ref.read(routerProvider);
    final BuildContext? navigatorContext = router.routerDelegate.navigatorKey.currentContext;
    if (navigatorContext == null) return false;
    // Let the router pop a page or close a dialog first. Only a back press
    // that would close the app asks for confirmation.
    final bool handled = await router.routerDelegate.popRoute();
    if (handled || !mounted || !navigatorContext.mounted) return true;
    final bool exit = await showBkdExitDialog(navigatorContext);
    if (!exit || !mounted) return true;
    await SystemNavigator.pop();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final preferences = ref.watch(preferencesProvider);
    final bool offline = ref.watch(offlineProvider);
    // The invoice confirm supplies the pending-submission tray's two seams
    // (design/08); watching it here registers them at startup, before any
    // invoice screen exists.
    ref.watch(invoicePendingHandlersProvider);
    // The purchase invoice confirm adds its own seam after the sales one and
    // dispatches by the tray id, so both documents keep a check and a retry.
    ref.watch(purchasePendingHandlersProvider);
    // The production run completion adds the third seam for the same reason.
    ref.watch(runPendingHandlersProvider);
    // P0.7: the device row follows the session — registered on sign-in,
    // removed on sign-out (and on a session that ends on its own).
    ref.watch(pushSessionSyncProvider);
    // Audit 2.9: a tapped notification opens its order or invoice through the
    // normal redirect and permission guards.
    ref.watch(notificationTapSyncProvider);

    return MaterialApp.router(
      // The environment badge already marks every non-production build; the
      // framework's debug banner would only cover it (and the goldens).
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).staff_app_title,
      theme: BkdTheme.light(brand: BkdBrand.staff),
      darkTheme: BkdTheme.dark(brand: BkdBrand.staff),
      // The first launch follows the device; the settings screen can pin
      // light or dark. System mode keeps following the device at runtime.
      themeMode: switch (preferences.theme) {
        AppTheme.system => ThemeMode.system,
        AppTheme.light => ThemeMode.light,
        AppTheme.dark => ThemeMode.dark,
      },
      // The first launch follows the device language (ADR 007); the settings
      // screen changes it. Numerals are always Latin, whatever the language.
      locale: Locale(preferences.language.name),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: <LocalizationsDelegate<dynamic>>[
        ...AppLocalizations.localizationsDelegates,
        // The phone fields open the bundled country list; its names follow
        // the same app locale as every other string.
        bkdCountryLocalizationsDelegate,
      ],
      routerConfig: router,
      builder: (context, child) {
        final bool locked = ref.watch(appLockProvider.select((state) => state.locked));
        return BkdOfflineScope(
          offline: offline,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              Listener(
                // Every tap, key press and drag is foreground activity; the lock
                // controller owns the idle timer, so the tree only reports.
                behavior: HitTestBehavior.translucent,
                onPointerDown: (_) => ref.read(appLockProvider.notifier).noteInteraction(),
                child: child ?? const SizedBox.shrink(),
              ),
              // The cover sits above the navigator and every dialog: no pointer
              // can reach the shell while the device credential is missing.
              if (locked) const AppLockScreen(),
            ],
          ),
        );
      },
    );
  }
}
