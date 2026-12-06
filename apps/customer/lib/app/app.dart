import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

import 'providers.dart';
import 'router.dart';

/// The customer app root.
///
/// It owns the wiring every screen depends on: the compiled configuration, the
/// one provider scope, the shared theme and localisations, and the router.
///
/// [overrides] is the test seam: a test replaces the bootstrap inputs (the
/// auth stack and the configuration) without rebuilding the app shell.
class BkdashCustomerApp extends StatelessWidget {
  const BkdashCustomerApp({super.key, required this.config, this.overrides = const <Override>[]});

  final AppConfig config;
  final List<Override> overrides;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: <Override>[
        appConfigProvider.overrideWithValue(config),
        // The provider the auth package exposes is the seam every session
        // consumer reads; the app's own stack is what fills it.
        authModuleProvider.overrideWith((ref) => ref.watch(authStackProvider)),
        ...overrides,
      ],
      child: const _CustomerRoot(),
    );
  }
}

class _CustomerRoot extends ConsumerWidget {
  const _CustomerRoot();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(appConfigProvider);
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).app_title,
      theme: BkdTheme.light(brand: BkdBrand.customer),
      darkTheme: BkdTheme.dark(brand: BkdBrand.customer),
      themeMode: ThemeMode.system,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: router,
      builder: (context, child) => EnvironmentBadge(
        environment: config.environment,
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
