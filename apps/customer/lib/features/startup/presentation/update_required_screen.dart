import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/bootstrap.dart';
import '../../../app/diagnostics.dart';

/// The hard gate of `UpdatePolicy`: this build is below the deployment's floor,
/// so no screen behind it can behave correctly.
class UpdateRequiredScreen extends ConsumerWidget {
  const UpdateRequiredScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final latest = ref.watch(bootstrapProvider).asData?.value.systemConfig.latestAppVersion;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(BkdSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(Icons.system_update_alt, size: 48, color: theme.colorScheme.primary),
                  const SizedBox(height: BkdSpacing.md),
                  Text(
                    l10n.update_required_title,
                    style: theme.textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: BkdSpacing.xs),
                  Text(
                    l10n.update_required_body(latest ?? '—'),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: BkdSpacing.sm),
                  Text(
                    l10n.update_current_version(appVersion),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: BkdSpacing.lg),
                  BkdButton(label: l10n.common_actionRetry, onPressed: () => retryBootstrap(ref)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
