import 'package:decimal/decimal.dart';

import 'money.dart';
import 'money_exception.dart';
import 'money_scale.dart';
import 'quantity.dart';

/// The document arithmetic, line for line the backend's `libs/money/ops.ts`.
///
/// The rules are the contract's (`02-conventions.md`): each line is rounded
/// half-up to its currency decimals, the document total sums the already-rounded
/// lines, and exchange conversion rounds once, at the target currency's scale.

/// Quantity × unit price, rounded to the price currency's scale.
///
/// The price is rounded to the currency **before** multiplying, because that is
/// what the backend does: its `lineTotal` takes a `Money` unit price, so a
/// price list value with more places than the currency has is an order price
/// only after that rounding. Multiplying the exact price instead would put the
/// app a cent away from the server on lines like 3 × 1.005.
Money lineTotal(Quantity quantity, UnitPrice price, MoneyScale scale) {
  final orderPrice = Money(price.value, price.currency, scale);
  return Money(quantity.value * orderPrice.amount, price.currency, scale);
}

/// Sum of already-rounded lines − discount + delivery + tax, in [currency].
///
/// Empty lines are allowed: a draft totals `0.00`. A component in another
/// currency throws instead of being converted implicitly.
Money documentTotals(
  String currency,
  Iterable<Money> lines, {
  Money? discount,
  Money? deliveryFee,
  Money? tax,
  required MoneyScale scale,
}) {
  final documentCurrency = MoneyScale.canonicalCode(currency);
  var total = Decimal.zero;
  for (final line in lines) {
    total += _component(line, documentCurrency, 'line');
  }
  total =
      total -
      _component(discount, documentCurrency, 'discount') +
      _component(deliveryFee, documentCurrency, 'deliveryFee') +
      _component(tax, documentCurrency, 'tax');
  return Money(total, documentCurrency, scale);
}

/// Base value of [amount]: `amount × fxRate`, rounded once to the base
/// currency's scale.
Money toBase(Money amount, Rate fxRate, String baseCurrency, MoneyScale scale) =>
    Money(amount.amount * fxRate.value, baseCurrency, scale);

/// A payment's settle amount: the tender converted to base at full precision,
/// then divided by the settle rate and rounded once at the settle currency's
/// scale.
///
/// The reference example: tender 7,500,000 SYP at rate 1, settle rate 15,000 →
/// exactly 500.00 USD.
Money convertSettle(
  Money tender,
  Rate tenderFxRate,
  String settleCurrency,
  Rate settleFxRate,
  MoneyScale scale,
) {
  final base = tender.amount * tenderFxRate.value;
  // Full precision through the division (34 significant digits, the backend's
  // decimal.js `precision`), then one rounding at the settle currency scale.
  final settled = (base / settleFxRate.value).toDecimal(scaleOnInfinitePrecision: 34);
  return Money(settled, settleCurrency, scale);
}

/// The amount of [value] in [documentCurrency], or `0` when the component is
/// absent. A component in another currency is a bug: the app never converts a
/// component implicitly.
Decimal _component(Money? value, String documentCurrency, String label) {
  if (value == null) return Decimal.zero;
  if (value.currency != documentCurrency) {
    throw CurrencyMismatchException(
      left: value.currency,
      right: documentCurrency,
      operation: label,
    );
  }
  return value.amount;
}
