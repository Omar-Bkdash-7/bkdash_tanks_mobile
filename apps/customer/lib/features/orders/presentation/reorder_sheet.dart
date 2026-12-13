import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/formatting.dart';
import '../application/reorder_service.dart';

/// The “order again” bottom sheet: what will return, what is gone and what
/// costs more.
final class ReorderSheet extends ConsumerWidget {
  const ReorderSheet({super.key, required this.plan, required this.currency});

  final ReorderPlan plan;
  final String currency;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MoneyScale scale = ref.watch(moneyScaleProvider);
    final MoneyFormatter formatter = ref.watch(moneyFormatterProvider);

    return SafeArea(
      top: false,
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(BkdSpacing.md),
        children: <Widget>[
          Text(l10n.reorder_title, style: theme.textTheme.titleLarge),
          const SizedBox(height: BkdSpacing.sm),
          Text(
            l10n.reorder_summary(
              plan.lines.length,
              plan.priceChanges.length,
              plan.unavailable.length,
            ),
          ),
          if (plan.unavailable.isNotEmpty) ...<Widget>[
            const SizedBox(height: BkdSpacing.md),
            Text(l10n.reorder_unavailableTitle, style: theme.textTheme.titleSmall),
            const SizedBox(height: BkdSpacing.xxs),
            for (final name in plan.unavailable)
              Text(
                '• $name',
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error),
              ),
          ],
          if (plan.priceChanges.isNotEmpty) ...<Widget>[
            const SizedBox(height: BkdSpacing.md),
            Text(l10n.reorder_priceChangesTitle, style: theme.textTheme.titleSmall),
            const SizedBox(height: BkdSpacing.xxs),
            for (final change in plan.priceChanges)
              Text(
                '• ${change.name}: '
                '${formatter.format(Money(change.from.value, currency, scale))} → '
                '${formatter.format(Money(change.to.value, currency, scale))}',
                style: theme.textTheme.bodyMedium,
              ),
          ],
          const SizedBox(height: BkdSpacing.lg),
          BkdButton(
            label: l10n.reorder_add,
            icon: Icons.add_shopping_cart,
            expand: true,
            onPressed: plan.lines.isEmpty ? null : () => Navigator.of(context).pop(true),
          ),
          const SizedBox(height: BkdSpacing.xs),
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.reorder_cancel),
          ),
          if (plan.lines.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: BkdSpacing.xs),
              child: Text(
                l10n.reorder_nothing,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            ),
        ],
      ),
    );
  }
}
