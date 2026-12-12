import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter/material.dart';

/// The deployment's currency codes as one segmented switch.
///
/// The forms that name the amount also pass a [label]; the screens that place
/// the switch under their own section header leave it out.
final class SalesCurrencySwitch extends StatelessWidget {
  const SalesCurrencySwitch({
    super.key,
    required this.currencies,
    required this.selected,
    required this.onChanged,
    this.label,
  });

  final List<String> currencies;
  final String selected;
  final ValueChanged<String> onChanged;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Widget segments = BkdSegmentedSwitch<String>(
      segments: <BkdSegment<String>>[
        for (final String code in currencies) BkdSegment<String>(value: code, label: code),
      ],
      selected: selected,
      onChanged: onChanged,
    );

    final String? label = this.label;
    if (label == null) return segments;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: BkdSpacing.xxs),
        segments,
      ],
    );
  }
}
