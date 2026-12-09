import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/preferences/application/preferences_controller.dart';
import '../features/preferences/domain/app_preferences.dart';
import '../features/preferences/presentation/settings_screen.dart';
import '../features/startup/presentation/splash_screen.dart';
import 'diagnostics.dart';
import 'providers.dart';

/// The staff app root.
///
/// It owns the shared theme, localisations, the first-run preferences and the
/// placeholder home that proves which environment this build talks to. The
/// router and the permission-driven shell arrive with S0.1/S0.2; until then the
/// same preference record and splash that the customer app uses keep the first
/// run in the device language and palette.
class BkdashStaffApp extends ConsumerStatefulWidget {
  const BkdashStaffApp({super.key});

  @override
  ConsumerState<BkdashStaffApp> createState() => _BkdashStaffAppState();
}

class _BkdashStaffAppState extends ConsumerState<BkdashStaffApp> {
  bool _preferencesReady = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadPreferences());
  }

  Future<void> _loadPreferences() async {
    await ref.read(preferencesProvider.notifier).load();
    if (!mounted) return;
    setState(() => _preferencesReady = true);
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(appConfigProvider);
    final preferences = ref.watch(preferencesProvider);

    return MaterialApp(
      // The environment badge already marks every non-production build; the
      // framework's debug banner would only cover it.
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
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, child) => EnvironmentBadge(
        environment: config.environment,
        child: child ?? const SizedBox.shrink(),
      ),
      home: !_preferencesReady
          ? const SplashScreen()
          : !preferences.onboardingSeen
          ? const OnboardingScreen()
          : _StartScreen(config: config),
    );
  }
}

/// A placeholder until the dashboard lands in S1: it proves which environment
/// and which origin this build talks to, and opens the shared settings screen.
class _StartScreen extends StatelessWidget {
  const _StartScreen({required this.config});

  final AppConfig config;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.staff_app_title),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.account_settings,
            icon: const Icon(Icons.tune),
            onPressed: () =>
                Navigator.of(context)
                    .push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen())),
          ),
          IconButton(
            tooltip: l10n.diagnostics_action,
            icon: const Icon(Icons.bug_report_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => BkdDiagnosticsScreen(report: diagnosticsReport(config)),
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(BkdSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.staff_home_heading, style: theme.textTheme.headlineSmall),
              const SizedBox(height: BkdSpacing.xs),
              Text(
                l10n.staff_home_subtitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: BkdSpacing.lg),
              BkdCard(
                child: Column(
                  children: [
                    BkdKeyValueRow(
                      label: l10n.staff_home_environment,
                      value: config.environment.label,
                    ),
                    const SizedBox(height: BkdSpacing.xs),
                    BkdKeyValueRow(label: l10n.staff_home_origin, value: config.apiBaseUrl.host),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
