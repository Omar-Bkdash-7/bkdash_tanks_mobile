import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../auth/presentation/sign_out_action.dart';
import '../../pending/application/pending_submissions_controller.dart';
import '../../permissions/application/permissions_controller.dart';
import '../domain/staff_module.dart';
import 'module_labels.dart';

/// The More tab: the secondary modules the claims allow, Settings, the
/// signed-in role and sign-out.
///
/// A module that is absent here is absent because its permission is missing,
/// not because the tile is disabled.
class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final List<StaffModule> modules = moreModules(permissions);
    final int unresolved = ref
        .watch(pendingSubmissionsProvider)
        .where((submission) => !submission.verified)
        .length;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.staff_more_title)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(BkdSpacing.md),
              children: <Widget>[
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
                BkdCard(
                  padding: EdgeInsets.zero,
                  child: BkdListTile(
                    leading: const Icon(Icons.pending_actions),
                    title: l10n.document_pendingTitle,
                    subtitle: l10n.staff_more_pendingSubtitle,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        if (unresolved > 0) ...<Widget>[
                          BkdCountBadge(count: unresolved, tone: BkdTone.warning),
                          const SizedBox(width: BkdSpacing.xs),
                        ],
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                    onTap: () => context.push(AppRoutes.pendingSubmissions),
                  ),
                ),
                const SizedBox(height: BkdSpacing.xs),
                BkdCard(
                  padding: EdgeInsets.zero,
                  child: BkdListTile(
                    leading: const Icon(Icons.tune),
                    title: l10n.staff_more_settings,
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(AppRoutes.settings),
                  ),
                ),
                const SizedBox(height: BkdSpacing.xs),
                BkdCard(
                  padding: EdgeInsets.zero,
                  child: BkdListTile(
                    leading: const Icon(Icons.widgets_outlined),
                    title: l10n.staff_more_documentKit,
                    subtitle: l10n.document_kit_intro,
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(AppRoutes.documentKit),
                  ),
                ),
                const SizedBox(height: BkdSpacing.xl),
                Text(l10n.staff_more_account, style: theme.textTheme.titleMedium),
                const SizedBox(height: BkdSpacing.sm),
                BkdCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      if (permissions != null) ...<Widget>[
                        Text(
                          l10n.staff_more_role(staffRoleLabel(l10n, permissions.role)),
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: BkdSpacing.xxs),
                        Text(
                          l10n.staff_permission_count(permissions.all.length),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                      ],
                      BkdListTile(
                        leading: const Icon(Icons.logout),
                        title: l10n.staff_sign_out,
                        onTap: () => confirmStaffSignOut(context, ref),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
