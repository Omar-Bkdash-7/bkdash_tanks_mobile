import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

import 'diagnostics.dart';

/// The customer app root.
///
/// It owns nothing but the wiring every later screen depends on: the compiled
/// configuration, the shared theme and the environment badge. Navigation and
/// the providers arrive with C0.
class BkdashCustomerApp extends StatelessWidget {
  const BkdashCustomerApp({super.key, required this.config});

  final AppConfig config;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bkdash',
      theme: BkdTheme.light(brand: BkdBrand.customer),
      darkTheme: BkdTheme.dark(brand: BkdBrand.customer),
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

/// A placeholder until the catalogue lands in C1: it proves which environment
/// and which origin this build talks to.
class _StartScreen extends StatelessWidget {
  const _StartScreen({required this.config});

  final AppConfig config;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bkdash'),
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
            Text('Bkdash customer', style: theme.textTheme.titleLarge),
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
