import 'package:bkdash_money/bkdash_money.dart';

import 'money_vectors.g.dart';

/// One rounding case: the string the API sends and the canonical form the
/// backend produces for it.
final class RoundingCase {
  const RoundingCase({required this.input, required this.currency, required this.api});

  final String input;
  final String currency;
  final String api;
}

/// A quantity the backend keeps as given.
final class QuantityCase {
  const QuantityCase({required this.input, required this.api});

  final String input;
  final String api;
}

/// Quantity × price, computed by the backend.
final class LineTotalCase {
  const LineTotalCase({
    required this.quantity,
    required this.price,
    required this.currency,
    required this.api,
  });

  final String quantity;
  final String price;
  final String currency;
  final String api;
}

/// A document total the backend computed, with its optional components.
final class DocumentTotalsCase {
  const DocumentTotalsCase({
    required this.currency,
    required this.lines,
    required this.api,
    this.discount,
    this.deliveryFee,
    this.tax,
  });

  final String currency;
  final List<String> lines;
  final String? discount;
  final String? deliveryFee;
  final String? tax;
  final String api;
}

/// `amount × fxRate` in the base currency.
final class ToBaseCase {
  const ToBaseCase({
    required this.amount,
    required this.currency,
    required this.fxRate,
    required this.baseCurrency,
    required this.api,
  });

  final String amount;
  final String currency;
  final String fxRate;
  final String baseCurrency;
  final String api;
}

/// A payment's settle amount at the stated rates.
final class SettleCase {
  const SettleCase({
    required this.tender,
    required this.tenderCurrency,
    required this.tenderFxRate,
    required this.settleCurrency,
    required this.settleFxRate,
    required this.api,
  });

  final String tender;
  final String tenderCurrency;
  final String tenderFxRate;
  final String settleCurrency;
  final String settleFxRate;
  final String api;
}

/// The golden vectors generated from the backend `libs/money`.
final class MoneyVectors {
  const MoneyVectors({
    required this.sourceCommit,
    required this.baseCurrency,
    required this.baseDecimals,
    required this.secondaryCurrency,
    required this.secondaryDecimals,
    required this.rounding,
    required this.roundingBase,
    required this.quantities,
    required this.lineTotal,
    required this.documentTotals,
    required this.toBase,
    required this.convertSettle,
  });

  final String sourceCommit;
  final String baseCurrency;
  final int baseDecimals;
  final String secondaryCurrency;
  final int secondaryDecimals;

  final List<RoundingCase> rounding;
  final List<RoundingCase> roundingBase;
  final List<QuantityCase> quantities;
  final List<LineTotalCase> lineTotal;
  final List<DocumentTotalsCase> documentTotals;
  final List<ToBaseCase> toBase;
  final List<SettleCase> convertSettle;
}

/// The money fixtures a test uses, built on the deployment's own currency pair.
///
/// The vectors are not written here: they are the backend's own output (see
/// `tool/gen_money_fixtures.dart`), so a test that uses [usd]/[syp] and asserts
/// against [vectors] is comparing the app with the server, not with itself.
final class MoneyFixtures {
  MoneyFixtures({MoneyVectors? vectors})
    : vectors = vectors ?? moneyVectors,
      scale = MoneyScale(
        baseCurrency: (vectors ?? moneyVectors).baseCurrency,
        baseDecimals: (vectors ?? moneyVectors).baseDecimals,
        secondaryCurrency: (vectors ?? moneyVectors).secondaryCurrency,
        secondaryDecimals: (vectors ?? moneyVectors).secondaryDecimals,
      );

  final MoneyVectors vectors;

  /// The pair the vectors were computed with (SYP base, USD secondary).
  final MoneyScale scale;

  /// An amount in the invoice currency.
  Money usd(String input) => Money.parse(input, vectors.secondaryCurrency, scale);

  /// An amount in the reporting currency.
  Money syp(String input) => Money.parse(input, vectors.baseCurrency, scale);

  Quantity quantity(String input) => Quantity.parse(input);

  UnitPrice price(String input, {String? currency}) =>
      UnitPrice.parse(input, currency ?? vectors.secondaryCurrency);

  Rate rate(String input) => Rate.parse(input);
}
