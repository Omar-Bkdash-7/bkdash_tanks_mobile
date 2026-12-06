import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/diagnostics.dart';
import '../../../app/providers.dart';
import '../../../app/routes.dart';

/// The signed-out landing screen: what the app does, and the two ways in.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final config = ref.watch(appConfigProvider);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(BkdSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const SizedBox(height: BkdSpacing.xl),
                  const Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: BkdBrandMark(size: 44),
                  ),
                  const SizedBox(height: BkdSpacing.xl),
                  Text(l10n.welcome_headline, style: theme.textTheme.headlineMedium),
                  const SizedBox(height: BkdSpacing.sm),
                  Text(
                    l10n.welcome_body,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: BkdSpacing.xl),
                  BkdButton(
                    label: l10n.welcome_sign_in,
                    expand: true,
                    onPressed: () => context.push(AppRoutes.login),
                  ),
                  const SizedBox(height: BkdSpacing.sm),
                  BkdButton(
                    label: l10n.welcome_create_account,
                    variant: BkdButtonVariant.secondary,
                    expand: true,
                    onPressed: () => context.push(AppRoutes.register),
                  ),
                  const SizedBox(height: BkdSpacing.lg),
                  TextButton.icon(
                    icon: const Icon(Icons.bug_report_outlined, size: 18),
                    label: Text(l10n.account_diagnostics),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => BkdDiagnosticsScreen(
                          report: diagnosticsReport(
                            config,
                            generatedAt: ref.read(clockProvider).now(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
