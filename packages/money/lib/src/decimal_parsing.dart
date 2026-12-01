import 'package:decimal/decimal.dart';

/// The only shapes the API sends for a decimal: optional sign, digits, and an
/// optional fraction — never an exponent, never a thousands separator.
final RegExp _apiDecimal = RegExp(r'^-?(?:0|[1-9]\d{0,17})(?:\.\d{1,6})?$');

/// The Arabic decimal separator an on-screen keypad may produce. Normalised
/// before parsing, because a stored amount must never depend on the keypad.
const String _arabicSeparator = '٫';

/// Parses one decimal for [label], refusing anything the contract would not
/// send.
///
/// [maxDecimals] is the type's ceiling (`6` for prices and rates, `3` for
/// quantities): a value with more places is a client bug that must fail here,
/// not a value to round silently.
Decimal parseDecimal(String input, {required String label, required int maxDecimals}) {
  final normalised = input.trim().replaceAll(_arabicSeparator, '.');
  if (!_apiDecimal.hasMatch(normalised)) {
    throw FormatException('$label must be a plain decimal with at most $maxDecimals places', input);
  }
  final fraction = normalised.contains('.') ? normalised.split('.')[1] : '';
  if (fraction.length > maxDecimals) {
    throw FormatException('$label allows at most $maxDecimals decimal places', input);
  }
  return Decimal.parse(normalised);
}

/// The canonical API string: plain notation at [decimals] places, never an
/// exponent and never a locale separator.
String formatDecimal(Decimal value, int decimals) => value.toStringAsFixed(decimals);

/// The canonical string of a value that keeps whatever scale it was given
/// (quantities): plain notation, no padding, no exponent.
String formatPlain(Decimal value) => value.toString();
