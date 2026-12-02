import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

import '../tokens/bkd_colors.dart';
import '../tokens/bkd_tokens.dart';
import '../tokens/bkd_typography.dart';
import 'surfaces.dart';

/// The direction of a figure against its comparison: up, down or unchanged.
enum BkdTrend { up, down, flat }

/// A dashboard key figure: what it is, what it is now, and how it moved.
///
/// The card owns the hierarchy (label small and muted, value large and
/// tabular, delta quiet under it), so two cards side by side on a phone keep
/// their values on the same baseline even when one label wraps.
class BkdStatCard extends StatelessWidget {
  const BkdStatCard({
    super.key,
    required this.label,
    required this.value,
    this.unit,
    this.icon,
    this.deltaLabel,
    this.trend = BkdTrend.flat,
    this.onTap,
  });

  final String label;
  final String value;

  /// A currency code or unit shown after the value at label size.
  final String? unit;

  final IconData? icon;

  /// The formatted comparison, e.g. `+12.4%`; the arrow carries the sign too.
  final String? deltaLabel;

  final BkdTrend trend;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final styles = BkdTextStyles.of(context);
    final mutedStyle = theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant);
    final deltaTone = switch (trend) {
      BkdTrend.up => BkdTone.success,
      BkdTrend.down => BkdTone.danger,
      BkdTrend.flat => BkdTone.neutral,
    };
    final deltaColors = BkdColors.of(context).tone(deltaTone, scheme);
    final deltaIcon = switch (trend) {
      BkdTrend.up => Icons.trending_up,
      BkdTrend.down => Icons.trending_down,
      BkdTrend.flat => Icons.trending_flat,
    };

    return BkdCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: BkdRadii.smAll,
                  ),
                  child: Icon(icon, size: 18, color: scheme.onSurfaceVariant),
                ),
                const SizedBox(width: BkdSpacing.xs),
              ],
              Expanded(
                child: Text(label, style: mutedStyle, overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          const SizedBox(height: BkdSpacing.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text(value, style: styles.numericLarge, overflow: TextOverflow.ellipsis),
              ),
              if (unit != null) ...[
                const SizedBox(width: BkdSpacing.xxs),
                Text(unit!, style: mutedStyle),
              ],
            ],
          ),
          if (deltaLabel != null) ...[
            const SizedBox(height: BkdSpacing.xs),
            Row(
              children: [
                Icon(deltaIcon, size: 16, color: deltaColors.foreground),
                const SizedBox(width: BkdSpacing.xxs),
                Flexible(
                  child: Text(
                    deltaLabel!,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: deltaColors.foreground,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// What an amount means, so the colour says the same thing as the sign.
enum BkdAmountDirection { positive, negative, neutral }

/// A formatted amount with its currency, coloured by its direction.
///
/// The value arrives already formatted by `bkdash_l10n` — this widget only
/// chooses the colour, the tabular figures and the currency label, so a screen
/// cannot colour `+50.00` red while the server said it was a credit.
class BkdAmount extends StatelessWidget {
  const BkdAmount({
    super.key,
    required this.value,
    this.currency,
    this.direction = BkdAmountDirection.neutral,
    this.emphasized = false,
    this.style,
  });

  final String value;
  final String? currency;
  final BkdAmountDirection direction;
  final bool emphasized;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = BkdColors.of(context);
    final styles = BkdTextStyles.of(context);
    final color = switch (direction) {
      BkdAmountDirection.positive => colors.moneyPositive,
      BkdAmountDirection.negative => colors.moneyNegative,
      BkdAmountDirection.neutral => scheme.onSurface,
    };
    final base = style ?? (emphasized ? styles.numericLarge : styles.numericMedium);

    return Row(
      mainAxisSize: MainAxisSize.min,
      textBaseline: TextBaseline.alphabetic,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      children: [
        Flexible(
          // Amounts are LTR data even in an Arabic screen: isolated, "-1,250.00"
          // keeps its minus at the left instead of jumping to the end of the
          // line and reading as a different number.
          child: Text(
            isolateLtr(value),
            style: base.copyWith(color: color),
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
          ),
        ),
        if (currency != null) ...[
          const SizedBox(width: BkdSpacing.xxs),
          Text(
            currency!,
            style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ],
    );
  }
}

/// The product lockup: the mark and, beside it, the wordmark and tagline.
///
/// The mark is drawn, not an asset, so the two apps and the gallery share one
/// identity and the APK never ships a stale logo bitmap. It is decorative: a
/// screen reader hears the wordmark (or [semanticLabel]) once, not twice.
class BkdBrandMark extends StatelessWidget {
  const BkdBrandMark({
    super.key,
    this.size = 32,
    this.wordmark = 'Bkdash',
    this.tagline,
    this.showWordmark = true,
    this.semanticLabel,
  }) : assert(size > 0, 'the mark needs a positive size');

  final double size;
  final String wordmark;
  final String? tagline;
  final bool showWordmark;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [scheme.primary, Color.lerp(scheme.primary, Colors.black, 0.28)!],
    );

    final mark = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Text(
        'B',
        style: theme.textTheme.titleMedium?.copyWith(
          color: scheme.onPrimary,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.55,
          height: 1,
        ),
      ),
    );

    if (!showWordmark) {
      return Semantics(
        label: semanticLabel ?? wordmark,
        child: ExcludeSemantics(child: mark),
      );
    }

    return Semantics(
      label: semanticLabel ?? wordmark,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            mark,
            const SizedBox(width: BkdSpacing.xs),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  wordmark,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                if (tagline != null)
                  Text(
                    tagline!,
                    style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
