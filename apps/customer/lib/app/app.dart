import 'dart:async';

import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

import '../features/account/application/account_controller.dart';
import '../features/notifications/application/notification_tap_sync.dart';
import '../features/notifications/application/push_permission_controller.dart';
import '../features/notifications/application/push_registration.dart';
import '../features/orders/application/orders_badge_controller.dart';
import '../features/preferences/application/preferences_controller.dart';
import '../features/preferences/domain/app_preferences.dart';
import 'connectivity.dart';
import 'providers.dart';
import 'router.dart';

/// The overrides every customer boot applies: the compiled configuration and
/// the auth stack built from it.
///
/// `main` mounts them on the root [ProviderScope]; a test spreads this list
/// and adds its fakes, so the app's real wiring is exercised rather than
/// rebuilt. Keeping the scope in `main` also makes the root explicit — the
/// analyzer's `missing_provider_scope` rule cannot see a scope built inside a
/// widget.
List<Override> customerAppOverrides(AppConfig config) => <Override>[
  appConfigProvider.overrideWithValue(config),
  // The provider the auth package exposes is the seam every session consumer
  // reads; the app's own stack is what fills it.
  authModuleProvider.overrideWith((ref) => ref.watch(authStackProvider)),
];

/// The customer app root.
///
/// It owns the shared theme, localisations and router. It must be mounted
/// under the root [ProviderScope] (`main` does it; a test wraps it with
/// [customerAppOverrides] and its own fakes).
///
/// It also owns the one lifecycle subscription: a resume refreshes the token
/// inside its window and re-reads `/me`, so an account approved while the app
/// was in the background enters the shell without a restart.
class BkdashCustomerApp extends ConsumerStatefulWidget {
  const BkdashCustomerApp({super.key});

  @override
  ConsumerState<BkdashCustomerApp> createState() => _BkdashCustomerAppState();
}

class _BkdashCustomerAppState extends ConsumerState<BkdashCustomerApp> with WidgetsBindingObserver {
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
    if (state != AppLifecycleState.resumed) return;
    // The OS permission can change in phone settings while the app is away.
    unawaited(ref.read(pushPermissionProvider.notifier).refresh());
    final SessionState session = ref.read(sessionStateProvider);
    if (session is! SessionSignedIn && session is! SessionExpired) return;

    unawaited(ref.read(sessionControllerProvider).resumed());
    unawaited(ref.read(accountProfileProvider.notifier).refresh());
    // C4.3: a status that moved while the app was in the background shows on
    // the Orders tab when the customer comes back, without opening the list.
    unawaited(ref.read(ordersBadgeProvider.notifier).refresh());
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
    // P0.7: the device row follows the session — registered on sign-in,
    // removed on sign-out (and on a session that ends on its own).
    ref.watch(pushSessionSyncProvider);
    // Audit 2.9: a tapped notification (launch message or while running) opens
    // its order, or refreshes the gate for an approval notice.
    ref.watch(notificationTapSyncProvider);

    return MaterialApp.router(
      // The environment badge already marks every non-production build; the
      // framework's debug banner would only cover it (and the goldens).
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).app_title,
      theme: BkdTheme.light(brand: BkdBrand.customer),
      darkTheme: BkdTheme.dark(brand: BkdBrand.customer),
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
        // The registration phone field opens the bundled country list; its
        // names follow the same app locale as every other string.
        CountryLocalizations.delegate,
      ],
      routerConfig: router,
      builder: (context, child) =>
          BkdOfflineScope(offline: offline, child: child ?? const SizedBox.shrink()),
    );
  }
}
