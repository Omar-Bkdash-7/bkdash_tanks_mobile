import 'package:flutter/material.dart';

import '../tokens/bkd_colors.dart';
import '../tokens/bkd_tokens.dart';

/// A small pill for a count, a stock level or a short label.
class BkdBadge extends StatelessWidget {
  const BkdBadge({super.key, required this.label, this.tone = BkdTone.neutral, this.icon});

  final String label;
  final BkdTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = BkdColors.of(context).tone(tone, theme.colorScheme);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: BkdSpacing.xs, vertical: BkdSpacing.xxs),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.border.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: colors.foreground),
            const SizedBox(width: BkdSpacing.xxs),
          ],
          Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// A count that stops at [max] and shows `max+` instead of growing forever.
class BkdCountBadge extends StatelessWidget {
  const BkdCountBadge({super.key, required this.count, this.max = 99, this.tone = BkdTone.info})
    : assert(count >= 0, 'a count cannot be negative');

  final int count;
  final int max;
  final BkdTone tone;

  @override
  Widget build(BuildContext context) {
    return BkdBadge(label: count > max ? '$max+' : '$count', tone: tone);
  }
}
