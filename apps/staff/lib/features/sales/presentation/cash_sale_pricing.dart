import 'package:bkdash_money/bkdash_money.dart';

import '../domain/official_rates.dart';
import '../domain/payment.dart';
import '../domain/price_list.dart';
import 'cash_sale_draft_line.dart';

/// The quantity a counter line holds, or null when the text is not a valid
/// three-decimal quantity.
Quantity? cashSaleQuantity(String raw) {
  final String text = raw.trim();
  if (!RegExp(r'^\d{1,15}(\.\d{1,3})?$').hasMatch(text)) return null;
  try {
    return Quantity.parse(text);
  } on FormatException {
    return null;
  }
}

/// The price of one line from the customer's list, or null when neither the
/// sale currency nor the deployment's other configured currency has a tier the
/// quantity reaches.
///
/// An explicit tier in the sale currency wins. Otherwise the tier of the other
/// configured currency is converted with the official rate — base units per
/// one secondary unit, rounded half-up at the sale currency's scale — exactly
/// as the server prices the line. Without a usable rate there is no price: the
/// screen never guesses an exchange rate.
UnitPrice? cashSalePriceOf(
  PriceListDetail? prices,
  CashSaleDraftLine line,
  String currency, {
  required OfficialRates rates,
  required MoneyScale scale,
}) {
  if (prices == null) return null;
  final Quantity? quantity = cashSaleQuantity(line.quantity.text);
  if (quantity == null) return null;
  final String target = MoneyScale.canonicalCode(currency);
  final PriceListItem? explicit = prices.priceAt(line.item.itemId, target, quantity);
  if (explicit != null) return explicit.unitPrice;
  final String? sourceCurrency = _otherConfiguredCurrency(target, scale);
  if (sourceCurrency == null) return null;
  final PriceListItem? fallback = prices.priceAt(line.item.itemId, sourceCurrency, quantity);
  if (fallback == null) return null;
  return _convertedPrice(fallback, sourceCurrency, target, rates, scale);
}

String? _otherConfiguredCurrency(String currency, MoneyScale scale) {
  if (currency == scale.baseCurrency) return scale.secondaryCurrency;
  if (currency == scale.secondaryCurrency) return scale.baseCurrency;
  return null;
}

UnitPrice? _convertedPrice(
  PriceListItem tier,
  String from,
  String to,
  OfficialRates rates,
  MoneyScale scale,
) {
  if (MoneyScale.canonicalCode(rates.baseCurrency) != scale.baseCurrency) return null;
  final String? rawRate = rates.rateOf(scale.secondaryCurrency);
  if (rawRate == null) return null;
  try {
    final Rate rate = Rate.parse(rawRate);
    final Money source = Money(tier.unitPrice.value, from, scale);
    final Money converted = from == scale.secondaryCurrency
        ? toBase(source, rate, to, scale)
        : convertSettle(source, Rate(Decimal.one), to, rate, scale);
    return UnitPrice(converted.amount, to);
  } on MoneyException {
    return null;
  } on FormatException {
    return null;
  }
}

/// The priced total of one line, or null while its quantity or price is missing.
Money? cashSaleLineTotal(
  CashSaleDraftLine line,
  PriceListDetail? prices,
  String currency,
  MoneyScale scale, {
  required OfficialRates rates,
}) {
  final Quantity? quantity = cashSaleQuantity(line.quantity.text);
  final UnitPrice? price = cashSalePriceOf(prices, line, currency, rates: rates, scale: scale);
  if (quantity == null || price == null) return null;
  return lineTotal(quantity, price, scale);
}

/// The sum of the priced lines; null while any line has no price.
Money? cashSaleTotal(
  List<CashSaleDraftLine> lines,
  PriceListDetail? prices,
  String currency,
  MoneyScale scale, {
  required OfficialRates rates,
}) {
  if (lines.isEmpty) return null;
  Money total = Money.zero(currency, scale);
  for (final CashSaleDraftLine line in lines) {
    final Money? amount = cashSaleLineTotal(line, prices, currency, scale, rates: rates);
    if (amount == null) return null;
    total = total.add(amount);
  }
  return total;
}

/// The base-currency text of [total], falling back to the total itself when
/// the rate cannot be parsed.
String cashSaleBaseText(Money total, String rate, String base, MoneyScale scale) {
  try {
    return toBase(total, Rate.parse(rate), base, scale).toApiString();
  } on MoneyException {
    return total.toApiString();
  } on FormatException {
    return total.toApiString();
  }
}

/// Change is only exact inside one currency; a cross-currency tender shows the
/// amount received and leaves the change to the server's receipt.
Money? cashSaleChangeFor(
  Money? total, {
  required String tenderCurrency,
  required String currency,
  required String tenderAmount,
  required MoneyScale scale,
}) {
  if (total == null || !PaymentRules.sameCurrency(tenderCurrency, currency)) return null;
  final String raw = tenderAmount.trim();
  if (!PaymentRules.amount.hasMatch(raw)) return null;
  try {
    return Money.parse(raw, tenderCurrency, scale).subtract(total);
  } on MoneyException {
    return null;
  }
}
