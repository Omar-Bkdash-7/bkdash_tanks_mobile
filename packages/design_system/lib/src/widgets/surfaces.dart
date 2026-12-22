import 'package:flutter/material.dart';

import '../tokens/bkd_shadows.dart';
import '../tokens/bkd_tokens.dart';
import '../tokens/bkd_typography.dart';

/// A themed card with an optional tap target.
class BkdCard extends StatelessWidget {
  const BkdCard({
    super.key,
    required this.child,
    this.padding = BkdSpacing.card,
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // A decorated surface instead of Material's Card: the page keeps its soft
    // shadow and hairline border in light, and just the border in dark, where a
    // shadow on a near-black page reads as a smudge.
    final card = DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BkdRadii.lgAll,
        border: Border.all(color: scheme.outlineVariant),
        boxShadow: BkdShadows.card(theme.brightness),
      ),
      child: ClipRRect(
        borderRadius: BkdRadii.lgAll,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );

    if (onTap == null && semanticLabel == null) return card;

    // A labelled card replaces its children's semantics with the label: merging
    // them instead appends the label of every nested widget (and an empty one
    // from the ink surface), which reads as "Invoice 1\nInvoice" in TalkBack.
    // The tap action moves to this node, so it is still announced as a button.
    return Semantics(
      container: true,
      button: onTap != null,
      label: semanticLabel,
      onTap: onTap,
      child: semanticLabel == null ? card : ExcludeSemantics(child: card),
    );
  }
}

/// A list row with the product's title/subtitle hierarchy and a 48 dp target.
class BkdListTile extends StatelessWidget {
  const BkdListTile({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.enabled = true,
  });

  final Widget? leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: leading,
      title: Text(title, overflow: TextOverflow.ellipsis),
      subtitle: subtitle == null ? null : Text(subtitle!, overflow: TextOverflow.ellipsis),
      trailing: trailing,
      onTap: enabled ? onTap : null,
      enabled: enabled,
    );
  }
}

/// A label/value pair for document summaries; the value can use tabular money
/// figures and stays aligned in RTL because the row follows the text direction.
class BkdKeyValueRow extends StatelessWidget {
  const BkdKeyValueRow({
    super.key,
    required this.label,
    required this.value,
    this.valueStyle,
    this.emphasized = false,
    this.trailing,
  });

  final String label;
  final String value;
  final TextStyle? valueStyle;
  final bool emphasized;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final style =
        valueStyle ??
        (emphasized ? BkdTextStyles.of(context).numericMedium : theme.textTheme.bodyMedium);

    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: BkdSpacing.xxs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          const SizedBox(width: BkdSpacing.md),
          Flexible(
            flex: 3,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: Text(value, style: style, textAlign: TextAlign.end),
                ),
                if (trailing != null) ...[const SizedBox(width: BkdSpacing.xs), trailing!],
              ],
            ),
          ),
        ],
      ),
    );

    // The label and the value are one fact; separate nodes make a screen
    // reader read the number without knowing what it measures. A trailing
    // control stays its own node, so an interactive trailing widget keeps its
    // role and tap action instead of disappearing into the pair.
    if (trailing != null) return row;
    return MergeSemantics(child: row);
  }
}

/// A section title with an optional subtitle and trailing action.
class BkdSectionHeader extends StatelessWidget {
  const BkdSectionHeader({super.key, required this.title, this.subtitle, this.action});

  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: BkdSpacing.lg, bottom: BkdSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(header: true, child: Text(title, style: theme.textTheme.titleLarge)),
                if (subtitle != null) ...[
                  const SizedBox(height: BkdSpacing.xxs),
                  Text(
                    subtitle!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (action != null) ...[const SizedBox(width: BkdSpacing.sm), action!],
        ],
      ),
    );
  }
}
