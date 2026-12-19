import 'package:bkdash_money/bkdash_money.dart';

/// Parses a quantity typed by the person, accepting Arabic separators and spaces.
///
/// Returns null when the text is empty, not a number, has more decimals than the
/// contract allows, or is not above zero.
Quantity? parseQuantityInput(String raw) {
  final String normalised = raw.trim().replaceAll(RegExp(r'[،,٫]'), '.').replaceAll(' ', '');
  if (normalised.isEmpty) return null;
  try {
    final Quantity quantity = Quantity.parse(normalised);
    return quantity.value > Decimal.zero ? quantity : null;
  } on Object {
    return null;
  }
}

/// Moves a quantity one step up or down, keeping the contract's three decimals.
Quantity stepQuantity(Quantity current, int direction) {
  return Quantity(
    direction > 0 ? current.value + Decimal.one : current.value - Decimal.one,
    decimals: 3,
  );
}
