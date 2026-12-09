import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/diagnostics.dart';
import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../../auth/presentation/sign_out_action.dart';
import '../../navigation/domain/staff_module.dart';
import '../../navigation/presentation/module_labels.dart';
import '../../permissions/application/permissions_controller.dart';

/// The role-aware home of the staff app.
///
/// S1 replaces the cards with the real KPI dashboard. Until then this screen
/// proves the permission registry end to end: only modules the claims make
/// visible are listed, and every card opens the guarded route.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final AppConfig config = ref.watch(appConfigProvider);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final List<StaffModule> modules = visibleModules(permissions)
        .where((module) => module.id != StaffModuleId.home)
        .toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.staff_app_title),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.account_settings,
            icon: const Icon(Icons.tune),
            onPressed: () => context.push(AppRoutes.settings),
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
          IconButton(
            tooltip: l10n.staff_sign_out,
            icon: const Icon(Icons.logout),
            onPressed: () => confirmStaffSignOut(context, ref),
          ),
        ],
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(BkdSpacing.md),
              children: <Widget>[
                Text(l10n.staff_home_heading, style: theme.textTheme.headlineSmall),
                const SizedBox(height: BkdSpacing.xs),
                Text(
                  l10n.staff_home_subtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: BkdSpacing.lg),
                BkdCard(
                  child: Column(
                    children: <Widget>[
                      BkdKeyValueRow(
                        label: l10n.staff_home_environment,
                        value: config.environment.label,
                      ),
                      const SizedBox(height: BkdSpacing.xs),
                      BkdKeyValueRow(label: l10n.staff_home_origin, value: config.apiBaseUrl.host),
                    ],
                  ),
                ),
                const SizedBox(height: BkdSpacing.xl),
                Text(l10n.staff_modules_title, style: theme.textTheme.titleMedium),
                const SizedBox(height: BkdSpacing.xxs),
                Text(
                  l10n.staff_home_open_module,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: BkdSpacing.sm),
                if (modules.isEmpty)
                  BkdCard(
                    child: Text(
                      l10n.staff_modules_empty,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                else
                  for (final module in modules) ...<Widget>[
                    BkdCard(
                      padding: EdgeInsets.zero,
                      child: BkdListTile(
                        leading: Icon(module.icon),
                        title: staffModuleLabel(l10n, module.id),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.go(module.route),
                      ),
                    ),
                    const SizedBox(height: BkdSpacing.xs),
                  ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
