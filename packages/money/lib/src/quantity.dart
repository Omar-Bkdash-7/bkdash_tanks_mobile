import 'package:decimal/decimal.dart';

import 'decimal_parsing.dart';
import 'money_exception.dart';
import 'money_scale.dart';

/// A number of items, hours or units — a decimal with no currency.
///
/// A quantity is exact: unlike [Money] it has no rounding identity, because
/// 1.333 items is a real amount of material. Only the input ceiling applies
/// (3 places by default, the contract's `quantityDecimals`).
final class Quantity implements Comparable<Quantity> {
  /// Keeps [value] as given; throws when it has more than [decimals] places.
  ///
  /// Three places is the contract's `quantityDecimals` and a hard cap: a caller
  /// that passes a larger ceiling (a mis-read config, say) does not widen the
  /// type, because a quantity with four places can never be stored anyway.
  Quantity(Decimal value, {int decimals = 3})
    : value = _checkedDecimal(value, decimals, 'quantity', ceiling: 3);

  factory Quantity.parse(String input, {int decimals = 3}) => Quantity(
    parseDecimal(
      input,
      label: 'quantity',
      maxDecimals: decimals < Quantity.maxDecimals ? decimals : Quantity.maxDecimals,
    ),
    decimals: decimals,
  );

  factory Quantity.fromJson(Object? json, {int decimals = 3}) {
    if (json is! String) {
      throw FormatException('quantities are decimal strings, got $json');
    }
    return Quantity.parse(json, decimals: decimals);
  }

  /// The contract's hard ceiling for a quantity, whatever a caller asks for.
  static const int maxDecimals = 3;

  final Decimal value;

  @override
  int compareTo(Quantity other) => value.compareTo(other.value);

  /// Plain notation, value-preserving: `1.333` stays `1.333`, `3` stays `3`.
  String toApiString() => formatPlain(value);

  @override
  String toString() => toApiString();

  @override
  bool operator ==(Object other) => other is Quantity && other.value == value;

  @override
  int get hashCode => value.hashCode;
}

/// The price of one unit in one currency, at most 6 decimal places.
///
/// Prices are never rounded the way an amount is: a price list holds
/// `1.234567` and the line total is whats rounded, which is why this type keeps
/// its own scale and only multiplies.
final class UnitPrice implements Comparable<UnitPrice> {
  UnitPrice(Decimal value, String currency, {int decimals = 6})
    : value = _checkedDecimal(value, decimals, 'unit price'),
      currency = MoneyScale.canonicalCode(currency),
      decimals = decimals;

  factory UnitPrice.parse(String input, String currency, {int decimals = 6}) => UnitPrice(
    parseDecimal(input, label: 'unit price', maxDecimals: decimals),
    currency,
    decimals: decimals,
  );

  factory UnitPrice.fromJson(Object? json, String currency, {int decimals = 6}) {
    if (json is! String) {
      throw FormatException('unit prices are decimal strings, got $json');
    }
    return UnitPrice.parse(json, currency, decimals: decimals);
  }

  final Decimal value;
  final String currency;
  final int decimals;

  /// Fixed at the price scale, like every decimal the API stores.
  String toApiString() => formatDecimal(value, decimals);

  @override
  int compareTo(UnitPrice other) {
    if (currency != other.currency) {
      throw CurrencyMismatchException(left: currency, right: other.currency, operation: 'compare');
    }
    return value.compareTo(other.value);
  }

  @override
  String toString() => '$currency ${toApiString()}';

  @override
  bool operator ==(Object other) =>
      other is UnitPrice && other.value == value && other.currency == currency;

  @override
  int get hashCode => Object.hash(currency, value);
}

/// Refuses a value that has more decimal places than its type allows.
///
/// Kept file-private and shared by the three non-currency types: the rule is
/// identical, only the label and the ceiling differ. [ceiling] is absolute — a
/// caller-supplied [decimals] larger than it is clamped, never honoured.
Decimal _checkedDecimal(Decimal value, int decimals, String label, {int ceiling = 6}) {
  if (decimals < 0 || decimals > 6) {
    throw InvalidAmountException('$label allows at most 6 decimal places ($decimals)');
  }
  final limit = decimals < ceiling ? decimals : ceiling;
  if (value.scale > limit) {
    throw InvalidAmountException(
      '$label allows at most $limit decimal places (${value.toString()})',
    );
  }
  return value;
}

/// An exchange rate: base units per one unit of the document currency.
///
/// Always positive (`fxRate > 0` is a contract invariant) and at most 6 places.
final class Rate implements Comparable<Rate> {
  Rate(Decimal value, {int decimals = 6}) : value = _positive(value, decimals), decimals = decimals;

  factory Rate.parse(String input, {int decimals = 6}) => Rate(
    parseDecimal(input, label: 'rate', maxDecimals: decimals),
    decimals: decimals,
  );

  factory Rate.fromJson(Object? json, {int decimals = 6}) {
    if (json is! String) {
      throw FormatException('rates are decimal strings, got $json');
    }
    return Rate.parse(json, decimals: decimals);
  }

  final Decimal value;
  final int decimals;

  /// Fixed at the rate scale.
  String toApiString() => formatDecimal(value, decimals);

  @override
  int compareTo(Rate other) => value.compareTo(other.value);

  @override
  String toString() => toApiString();

  @override
  bool operator ==(Object other) => other is Rate && other.value == value;

  @override
  int get hashCode => value.hashCode;

  static Decimal _positive(Decimal value, int decimals) {
    final checked = _checkedDecimal(value, decimals, 'rate');
    if (checked <= Decimal.zero) {
      throw NonPositiveRateException('rate', checked.toString());
    }
    return checked;
  }
}
