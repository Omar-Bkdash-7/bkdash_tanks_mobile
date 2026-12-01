import 'package:bkdash_money/bkdash_money.dart';

import 'bidi.dart';
import 'numeral_system.dart';

/// The single place an amount, price, quantity or rate becomes text.
///
/// Two rules from `design/05`:
/// * the number is formatted explicitly — grouping and separators are this
///   class's settings, never the platform's ICU defaults, so the same build
///   renders the same string on every phone;
/// * a number inside Arabic text is wrapped in an LTR isolate, so `-1,500`
///   keeps its minus on the left instead of flipping.
///
/// `toString()` of a money type is the API form; this class is the form a
/// person reads.
final class MoneyFormatter {
  const MoneyFormatter({
    this.numerals = NumeralSystem.western,
    this.groupingSeparator = ',',
    this.decimalSeparator = '.',
    this.isolateNumbers = true,
  });

  /// Digits choice, applied after formatting.
  final NumeralSystem numerals;

  final String groupingSeparator;
  final String decimalSeparator;

  /// Whether to wrap numbers in a bidi isolate (off for a test that compares
  /// plain strings, and for text already inside an LTR paragraph).
  final bool isolateNumbers;

  /// `1,250.50`, with the currency's own number of decimals.
  String format(Money money) => _render(money.amount, money.decimals, fixed: true);

  /// `1.333` — a quantity keeps exactly the places it carries.
  String formatQuantity(Quantity quantity) =>
      _render(quantity.value, quantity.value.scale, fixed: false);

  /// `2.500000` at the price scale.
  String formatUnitPrice(UnitPrice price) => _render(price.value, price.decimals, fixed: true);

  /// `15,000.000000` at the rate scale.
  String formatRate(Rate rate) => _render(rate.value, rate.decimals, fixed: true);

  /// A ratio as a percentage: `0.15` → `15%`.
  String formatPercent(Decimal ratio, {int decimals = 2, String symbol = '%'}) =>
      '${_render(ratio * Decimal.fromInt(100), decimals, fixed: true)} $symbol';

  String _render(Decimal value, int decimals, {required bool fixed}) {
    final text = fixed ? value.toStringAsFixed(decimals) : value.toString();
    final negative = text.startsWith('-');
    final body = negative ? text.substring(1) : text;
    final dot = body.indexOf('.');
    final whole = dot < 0 ? body : body.substring(0, dot);
    final fraction = dot < 0 ? '' : body.substring(dot);

    final grouped = _group(whole);
    final withSeparator = grouped + fraction.replaceFirst('.', decimalSeparator);
    final signed = negative ? '-$withSeparator' : withSeparator;
    final localised = numerals.apply(signed);
    return isolateNumbers ? isolateLtr(localised) : localised;
  }

  String _group(String digits) {
    if (digits.length <= 3) return digits;
    final buffer = StringBuffer();
    final firstGroup = digits.length % 3 == 0 ? 3 : digits.length % 3;
    buffer.write(digits.substring(0, firstGroup));
    for (var index = firstGroup; index < digits.length; index += 3) {
      buffer
        ..write(groupingSeparator)
        ..write(digits.substring(index, index + 3));
    }
    return buffer.toString();
  }
}
