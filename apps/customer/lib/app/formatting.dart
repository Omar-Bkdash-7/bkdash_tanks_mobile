import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'bootstrap.dart';

/// The deployment's currency pair and minor-unit exponents.
///
/// `/v1/config` carries one `amountDecimals` for both currencies, so the base
/// and the secondary share it. The app never guesses a currency's exponent:
/// an unknown code throws in [Money] instead of silently rendering cents.
final moneyScaleProvider = Provider<MoneyScale>((ref) {
  final config = ref.watch(bootstrapProvider).requireValue.systemConfig;
  final int decimals = config.money.amountDecimals;
  return MoneyScale(
    baseCurrency: config.baseCurrency,
    baseDecimals: decimals,
    secondaryCurrency: config.secondaryCurrency,
    secondaryDecimals: decimals,
  );
});

/// The one text form of amounts, prices and quantities in the customer app.
///
/// The separators and Latin digits are the product's, not the platform's, so
/// the same build renders the same figure on every phone (design/05).
final moneyFormatterProvider = Provider<MoneyFormatter>((ref) => const MoneyFormatter());

/// The factory zone's dates as the screens show them.
///
/// The cache stamp is the device's own clock reading of a fetch, so it uses
/// [DateFormatter.hourMinute] on a local instant; business dates use the same
/// formatter once the contract carries the zone as an offset.
final dateFormatterProvider = Provider<DateFormatter>((ref) => const DateFormatter());
