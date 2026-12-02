import 'package:flutter/material.dart';

import '../tokens/bkd_tokens.dart';
import '../tokens/bkd_typography.dart';
import 'surfaces.dart';

/// One formatted exchange rate in a [BkdCurrencyStrip].
@immutable
final class BkdCurrencyRate {
  const BkdCurrencyRate({required this.code, required this.value, this.label});

  final String code;
  final String value;
  final String? label;
}

/// The base/secondary currencies and their current rates.
///
/// Formatting belongs to `bkdash_l10n`; this strip receives the already
/// formatted strings so it cannot disagree with the amount next to it.
class BkdCurrencyStrip extends StatelessWidget {
  const BkdCurrencyStrip({super.key, required this.rates, this.updatedAtLabel, this.onTap});

  final List<BkdCurrencyRate> rates;
  final String? updatedAtLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return BkdCard(
      padding: const EdgeInsets.symmetric(horizontal: BkdSpacing.md, vertical: BkdSpacing.sm),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.currency_exchange, size: 18, color: scheme.onSurfaceVariant),
              const Spacer(),
              if (updatedAtLabel != null)
                Text(
                  updatedAtLabel!,
                  style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
            ],
          ),
          const SizedBox(height: BkdSpacing.xs),
          Wrap(
            spacing: BkdSpacing.xs,
            runSpacing: BkdSpacing.xs,
            children: [
              for (final rate in rates)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: BkdSpacing.xs,
                    vertical: BkdSpacing.xxs,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHigh,
                    borderRadius: BkdRadii.smAll,
                  ),
                  // Stacked rather than side by side: at 2.0× text a row of
                  // code and rate is wider than the phone and overflows.
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        rate.label ?? rate.code,
                        style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                      Text(rate.value, style: BkdTextStyles.of(context).numericSmall),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
