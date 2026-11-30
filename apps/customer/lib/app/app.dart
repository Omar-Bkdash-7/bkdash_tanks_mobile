import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter/material.dart';

/// The customer app root.
///
/// It owns nothing but the wiring every later screen depends on: the compiled
/// configuration and the environment badge. Navigation, theme and the
/// providers arrive with C0.
class BkdashCustomerApp extends StatelessWidget {
  const BkdashCustomerApp({super.key, required this.config});

  final AppConfig config;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BKDash',
      theme: ThemeData(colorSchemeSeed: const Color(0xFF0F766E), useMaterial3: true),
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
      appBar: AppBar(title: const Text('BKDash')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('BKDash customer', style: theme.textTheme.titleLarge),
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
