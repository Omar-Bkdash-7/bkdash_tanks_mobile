import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/dashboard_controller.dart';
import 'dashboard_card_grid.dart';

/// Five placeholders that mirror the five live cards.
///
/// The grid is the cards' grid, including the two-column tablet layout, so the
/// home does not jump when the figures replace the placeholders.
final class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return DashboardCardGrid(
      children: <Widget>[
        for (var index = 0; index < 5; index++)
          const BkdSkeleton(height: 96, borderRadius: BkdRadii.mdAll),
      ],
    );
  }
}

/// The whole section is unreadable: the reason, and one retry for the set.
final class DashboardFailure extends ConsumerWidget {
  const DashboardFailure({super.key, required this.error});

  final Object error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String message = error is AppFailure
        ? (error as AppFailure).message ?? l10n.error_unexpected
        : l10n.error_unexpected;
    return BkdCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(message, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: BkdSpacing.xs),
          TextButton(
            onPressed: () => ref.read(dashboardProvider.notifier).refresh(),
            child: Text(l10n.common_actionRetry),
          ),
        ],
      ),
    );
  }
}
