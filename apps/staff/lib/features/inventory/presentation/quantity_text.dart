import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';

/// The shortest exact form of a quantity: `10.000` reads as `10`.
///
/// Trailing zeros are dropped for display only; the value sent to the server
/// stays at its own scale ([Quantity.toApiString]).
String formatQuantity(Quantity quantity) {
  final String raw = quantity.toApiString();
  if (!raw.contains('.')) return raw;
  final String trimmed = raw.replaceFirst(RegExp(r'0+$'), '');
  return trimmed.endsWith('.') ? trimmed.substring(0, trimmed.length - 1) : trimmed;
}

/// A ledger quantity with its direction: `+3`, `-2`, and `0` for nothing.
///
/// The sign is part of the text, not a colour, so the meaning survives a
/// greyscale screen and a screen reader.
String signedQuantity(Quantity quantity) {
  final int sign = quantity.value.compareTo(Decimal.zero);
  final String magnitude = formatQuantity(Quantity(quantity.value.abs()));
  return switch (sign) {
    > 0 => '+$magnitude',
    < 0 => '-$magnitude',
    _ => magnitude,
  };
}

/// A signed quantity that keeps its sign on the left in Arabic.
///
/// A signed number is read left to right in both languages; without the
/// direction override the minus sign jumps to the end of the number in an RTL
/// paragraph ("3-" instead of "-3").
class SignedQuantityText extends StatelessWidget {
  const SignedQuantityText(this.quantity, {super.key, this.style, this.emphasized = false});

  final Quantity quantity;
  final TextStyle? style;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final TextStyle effective =
        style ??
        (emphasized
            ? BkdTextStyles.of(context).numericMedium
            : BkdTextStyles.of(context).numericSmall);
    final bool negative = quantity.value < Decimal.zero;
    final bool positive = quantity.value > Decimal.zero;

    return Text(
      signedQuantity(quantity),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.end,
      style: effective.copyWith(
        color: negative
            ? Theme.of(context).colorScheme.error
            : positive
            ? BkdColors.of(context).success
            : null,
        fontWeight: emphasized ? FontWeight.w600 : null,
      ),
    );
  }
}
