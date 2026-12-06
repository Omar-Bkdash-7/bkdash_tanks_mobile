import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

import 'diagnostics.dart';

/// The staff app root.
///
/// It owns nothing but the wiring every later screen depends on: the compiled
/// configuration, the shared theme and the environment badge. Navigation and
/// the providers arrive with S0.
class BkdashStaffApp extends StatelessWidget {
  const BkdashStaffApp({super.key, required this.config});

  final AppConfig config;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bkdash Staff',
      theme: BkdTheme.light(brand: BkdBrand.staff),
      darkTheme: BkdTheme.dark(brand: BkdBrand.staff),
      themeMode: ThemeMode.system,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, child) => EnvironmentBadge(
        environment: config.environment,
        child: child ?? const SizedBox.shrink(),
      ),
      home: _StartScreen(config: config),
    );
  }
}

/// A placeholder until the dashboard lands in S1: it proves which environment
/// and which origin this build talks to.
class _StartScreen extends StatelessWidget {
  const _StartScreen({required this.config});

  final AppConfig config;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bkdash Staff'),
        actions: <Widget>[
          IconButton(
            tooltip: AppLocalizations.of(context).diagnostics_action,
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Bkdash staff', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              '${config.environment.label} · ${config.apiBaseUrl.host}',
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
