import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

/// A quantity field flanked by decrease and increase buttons.
///
/// Shared by the catalogue detail and the cart line so both step and validate
/// the same way; a null [onDecrease] or [onIncrease] disables that button.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.fieldKey,
    required this.controller,
    required this.label,
    required this.onChanged,
    required this.onDecrease,
    required this.onIncrease,
    this.errorText,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final String label;
  final ValueChanged<String> onChanged;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: <Widget>[
        IconButton.outlined(
          tooltip: l10n.catalogue_decreaseQuantity,
          onPressed: onDecrease,
          icon: const Icon(Icons.remove),
        ),
        const SizedBox(width: BkdSpacing.sm),
        Expanded(
          child: BkdNumericField(
            key: fieldKey,
            controller: controller,
            onChanged: onChanged,
            label: label,
            errorText: errorText,
            kind: BkdNumericKind.quantity,
          ),
        ),
        const SizedBox(width: BkdSpacing.sm),
        IconButton.outlined(
          tooltip: l10n.catalogue_increaseQuantity,
          onPressed: onIncrease,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}
