import 'package:bkdash_money/bkdash_money.dart';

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

/// The price of one line from the customer's list, or null when the list has
/// no tier for this item in the sale currency.
UnitPrice? cashSalePriceOf(PriceListDetail? prices, CashSaleDraftLine line, String currency) {
  if (prices == null) return null;
  final Quantity? quantity = cashSaleQuantity(line.quantity.text);
  if (quantity == null) return null;
  return prices.priceAt(line.item.itemId, currency, quantity)?.unitPrice;
}

/// The priced total of one line, or null while its quantity or price is missing.
Money? cashSaleLineTotal(
  CashSaleDraftLine line,
  PriceListDetail? prices,
  String currency,
  MoneyScale scale,
) {
  final Quantity? quantity = cashSaleQuantity(line.quantity.text);
  final UnitPrice? price = cashSalePriceOf(prices, line, currency);
  if (quantity == null || price == null) return null;
  return lineTotal(quantity, price, scale);
}

/// The sum of the priced lines; null while any line has no price.
Money? cashSaleTotal(
  List<CashSaleDraftLine> lines,
  PriceListDetail? prices,
  String currency,
  MoneyScale scale,
) {
  if (lines.isEmpty) return null;
  Money total = Money.zero(currency, scale);
  for (final CashSaleDraftLine line in lines) {
    final Money? amount = cashSaleLineTotal(line, prices, currency, scale);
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
