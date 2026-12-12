import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

import '../domain/dashboard_snapshot.dart';

/// One dashboard figure: the value, or what is missing and how to try again.
///
/// The value arrives already formatted and already in the selected currency,
/// so a card cannot show a number without its code or mix the two.
class DashboardPartCard<T> extends StatelessWidget {
  const DashboardPartCard({
    super.key,
    required this.label,
    required this.icon,
    required this.part,
    required this.onRetry,
    required this.value,
    this.caption,
  });

  final String label;
  final IconData icon;
  final DashboardPart<T> part;
  final VoidCallback onRetry;
  final String Function(T data) value;
  final String Function(T data)? caption;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DashboardPart<T> current = part;

    if (current is DashboardUnavailable<T>) {
      final ThemeData theme = Theme.of(context);
      return BkdCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _label(context),
            const SizedBox(height: BkdSpacing.xs),
            Text(
              l10n.dashboard_partUnavailable,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            TextButton(onPressed: onRetry, child: Text(l10n.common_actionRetry)),
          ],
        ),
      );
    }

    final T data = (current as DashboardAvailable<T>).value;
    return BkdStatCard(
      label: label,
      icon: icon,
      value: value(data),
      deltaLabel: caption?.call(data),
      trend: BkdTrend.flat,
    );
  }

  Widget _label(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Row(
      children: <Widget>[
        Icon(icon, size: 16, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: BkdSpacing.xxs),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}
