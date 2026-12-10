import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../permissions/application/permissions_controller.dart';
import '../application/home_queue_controller.dart';
import '../domain/home_queue.dart';

/// What is waiting for this account: requested orders, customers to approve and
/// untouched invoice drafts.
///
/// A row with no readable count is absent; the queue never invents a zero. When
/// every count reads zero the section says so once, so an empty home is a
/// statement rather than a gap.
class ActionQueueSection extends ConsumerWidget {
  const ActionQueueSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Permissions? permissions = ref.watch(permissionsProvider);
    if (permissions == null || !permissions.can(Permission.salesRead)) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final AsyncValue<HomeQueue> queue = ref.watch(homeQueueProvider);
    final HomeQueue? value = switch (queue) {
      AsyncData<HomeQueue>(:final value) => value,
      _ => null,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(l10n.home_queue_title, style: theme.textTheme.titleMedium),
        const SizedBox(height: BkdSpacing.sm),
        if (queue.isLoading && value == null)
          const _QueueSkeleton()
        else if (value == null || value.isEmpty)
          BkdCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(l10n.home_queue_unavailable, style: theme.textTheme.bodyMedium),
                const SizedBox(height: BkdSpacing.xs),
                TextButton(
                  onPressed: () => ref.read(homeQueueProvider.notifier).refresh(),
                  child: Text(l10n.common_actionRetry),
                ),
              ],
            ),
          )
        else if (value.orders == 0 && value.customers == 0 && value.drafts == 0)
          BkdCard(child: Text(l10n.home_queue_allClear, style: theme.textTheme.bodyMedium))
        else ...<Widget>[
          if (value.orders case final int orders) ...<Widget>[
            BkdCard(
              padding: EdgeInsets.zero,
              child: BkdListTile(
                leading: const Icon(Icons.receipt_long_outlined),
                title: l10n.home_queue_orders(orders),
                trailing: _badge(orders),
                onTap: () => context.go('${AppRoutes.sales}?status=REQUESTED'),
              ),
            ),
            const SizedBox(height: BkdSpacing.xs),
          ],
          if (value.customers case final int customers) ...<Widget>[
            BkdCard(
              padding: EdgeInsets.zero,
              child: BkdListTile(
                leading: const Icon(Icons.person_add_alt_outlined),
                title: l10n.home_queue_customers(customers),
                trailing: _badge(customers),
                onTap: () => context.go('${AppRoutes.sales}?status=PENDING_APPROVAL'),
              ),
            ),
            const SizedBox(height: BkdSpacing.xs),
          ],
          if (value.drafts case final int drafts)
            BkdCard(
              padding: EdgeInsets.zero,
              child: BkdListTile(
                leading: const Icon(Icons.edit_note_outlined),
                title: l10n.home_queue_drafts(drafts),
                trailing: _badge(drafts),
                onTap: () => context.go('${AppRoutes.sales}?status=DRAFT'),
              ),
            ),
        ],
      ],
    );
  }

  Widget? _badge(int count) =>
      count == 0 ? null : BkdCountBadge(count: count, tone: BkdTone.warning);
}

/// Three rows, because the queue never shows more, so the section does not jump
/// from one placeholder to three cards when the counts arrive.
final class _QueueSkeleton extends StatelessWidget {
  const _QueueSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: <Widget>[
        BkdSkeleton(height: 72, borderRadius: BkdRadii.mdAll),
        SizedBox(height: BkdSpacing.xs),
        BkdSkeleton(height: 72, borderRadius: BkdRadii.mdAll),
        SizedBox(height: BkdSpacing.xs),
        BkdSkeleton(height: 72, borderRadius: BkdRadii.mdAll),
      ],
    );
  }
}
