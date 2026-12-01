import 'package:decimal/decimal.dart';

import 'decimal_parsing.dart';
import 'money_exception.dart';
import 'money_scale.dart';

/// An amount in one currency, always held at that currency's minor-unit scale.
///
/// The invariant mirrors the backend's `Money`: construction rounds half-up
/// (away from zero) to the currency exponent and every operation returns a
/// value at that scale again, so `(a + b) - b` is exactly `a` and the string the
/// app sends is the string the database holds.
///
/// A [Money] cannot exist without a [MoneyScale]: there is no default currency,
/// no default exponent and no fallback, exactly like the server.
final class Money implements Comparable<Money> {
  /// Rounds [amount] to [currency]'s scale. Throws
  /// [UnknownCurrencyException] for a currency the deployment does not know.
  Money(Decimal amount, String currency, MoneyScale scale)
    : this._(amount, MoneyScale.canonicalCode(currency), scale.decimalsOf(currency));

  Money._(Decimal amount, this.currency, this.decimals) : amount = amount.round(scale: decimals);

  /// Reads a decimal string and rounds it, like the backend constructor does.
  ///
  /// Used for values the app computes or for a lenient input field; a server
  /// response goes through [Money.fromJson], which refuses to round.
  factory Money.parse(String input, String currency, MoneyScale scale) =>
      Money(parseDecimal(input, label: currency, maxDecimals: 6), currency, scale);

  /// Reads a JSON value, which the contract always sends as a string at the
  /// currency's scale.
  ///
  /// A JSON number is refused: by the time a `double` reached Dart the cents may
  /// already be gone, and more decimal places than the currency has mean the
  /// server and the app disagree about the scale — both are bugs at the
  /// boundary, not values to repair.
  factory Money.fromJson(Object? json, String currency, MoneyScale scale) {
    if (json is! String) {
      throw FormatException('money amounts are decimal strings, got $json');
    }
    final decimals = scale.decimalsOf(currency);
    return Money(parseDecimal(json, label: currency, maxDecimals: decimals), currency, scale);
  }

  /// `0.00` — the total of a draft with no lines.
  factory Money.zero(String currency, MoneyScale scale) => Money(Decimal.zero, currency, scale);

  /// The amount, already rounded to [decimals].
  final Decimal amount;

  /// The canonical (upper-case) currency code.
  final String currency;

  /// [currency]'s minor-unit exponent.
  final int decimals;

  Money add(Money other) {
    _assertSameCurrency(other, 'add');
    return Money._(amount + other.amount, currency, decimals);
  }

  Money subtract(Money other) {
    _assertSameCurrency(other, 'subtract');
    return Money._(amount - other.amount, currency, decimals);
  }

  Money negate() => Money._(-amount, currency, decimals);

  Money abs() => Money._(amount.abs(), currency, decimals);

  bool get isZero => amount == Decimal.zero;

  bool get isNegative => amount < Decimal.zero;

  bool get isPositive => amount > Decimal.zero;

  /// Same currency and the same amount at the currency's scale.
  bool equals(Money other) => currency == other.currency && amount == other.amount;

  /// Compares within one currency; comparing across currencies throws, because
  /// an exchange rate is a business decision, not an operator.
  @override
  int compareTo(Money other) {
    _assertSameCurrency(other, 'compare');
    return amount.compareTo(other.amount);
  }

  /// The canonical transport form: fixed at the currency scale, no exponent.
  String toApiString() => formatDecimal(amount, decimals);

  @override
  String toString() => toApiString();

  @override
  bool operator ==(Object other) =>
      other is Money && other.currency == currency && other.amount == amount;

  @override
  int get hashCode => Object.hash(currency, amount);

  void _assertSameCurrency(Money other, String operation) {
    if (currency != other.currency) {
      throw CurrencyMismatchException(left: currency, right: other.currency, operation: operation);
    }
  }
}
