import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/bootstrap.dart';
import '../../../app/diagnostics_launcher.dart';
import '../../../app/routes.dart';
import '../../legal/presentation/legal_links_row.dart';

/// The signed-out landing screen: what the app does, and the two ways in.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    // Only the bootstrap-gated screens read the system config; Welcome is one,
    // so the legal row appears as soon as the config does and stays hidden when
    // the deployment publishes no pages.
    final systemConfig = ref.watch(systemConfigProvider).value;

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
                  BkdFadeSlideIn(
                    duration: BkdMotion.fast,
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
                      ],
                    ),
                  ),
                  const SizedBox(height: BkdSpacing.xl),
                  BkdFadeSlideIn(
                    duration: BkdMotion.fast,
                    delay: BkdMotion.stagger,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        BkdButton(
                          key: const Key('welcome_sign_in'),
                          label: l10n.welcome_sign_in,
                          expand: true,
                          // A deep link arrived here through a redirect; the auth
                          // screen has to carry its target, or signing in would land
                          // on the catalogue instead of the link's destination.
                          onPressed: () => context.push(
                            AppRoutes.withFrom(AppRoutes.login, _intendedTarget(context)),
                          ),
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdButton(
                          key: const Key('welcome_create_account'),
                          label: l10n.welcome_create_account,
                          variant: BkdButtonVariant.secondary,
                          expand: true,
                          onPressed: () => context.push(
                            AppRoutes.withFrom(AppRoutes.register, _intendedTarget(context)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: BkdSpacing.lg),
                  BkdFadeSlideIn(
                    duration: BkdMotion.fast,
                    delay: BkdMotion.stagger * 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        TextButton.icon(
                          icon: const Icon(Icons.bug_report_outlined, size: 18),
                          label: Text(l10n.account_diagnostics),
                          onPressed: () => openCustomerDiagnostics(context, ref),
                        ),
                        LegalLinksRow(links: systemConfig?.legal),
                      ],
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

  /// The signed-in destination a deep link carried to Welcome, or null.
  String? _intendedTarget(BuildContext context) {
    return AppRoutes.intendedTarget(GoRouterState.of(context).uri.queryParameters['from']);
  }
}
