import 'package:flutter/material.dart';

/// One option of a [BkdSegmentedSwitch].
@immutable
final class BkdSegment<T> {
  const BkdSegment({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// A segmented control for two to four mutually exclusive choices.
class BkdSegmentedSwitch<T> extends StatelessWidget {
  const BkdSegmentedSwitch({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.expand = true,
  }) : assert(segments.length > 0, 'a segmented switch needs at least one segment');

  final List<BkdSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final button = SegmentedButton<T>(
      segments: [
        for (final segment in segments)
          ButtonSegment<T>(
            value: segment.value,
            label: Text(segment.label),
            icon: segment.icon == null ? null : Icon(segment.icon),
          ),
      ],
      selected: {selected},
      onSelectionChanged: (values) {
        if (values.isNotEmpty) onChanged(values.first);
      },
      showSelectedIcon: false,
      style: const ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size(48, 48)),
        visualDensity: VisualDensity.standard,
      ),
    );

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// The base/secondary currency switch; the codes come from the config.
class BkdCurrencySwitch extends StatelessWidget {
  const BkdCurrencySwitch({
    super.key,
    required this.currencies,
    required this.selected,
    required this.onChanged,
  });

  final List<String> currencies;
  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return BkdSegmentedSwitch<String>(
      segments: [
        for (final currency in currencies) BkdSegment<String>(value: currency, label: currency),
      ],
      selected: selected,
      onChanged: onChanged,
    );
  }
}
