import 'package:bkdash_api_client/bkdash_api_client.dart' show SystemConfig;
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/bootstrap.dart';

/// Formats a base-currency amount the server sent as a decimal string.
///
/// It is the one place a sales screen turns money into text, so two screens
/// cannot show the same amount with different separators. Without the
/// deployment's scale the raw string is shown rather than a guessed format.
String formatBaseAmount(WidgetRef ref, String? raw) {
  final SystemConfig? settings = _settingsOf(ref);
  if (settings == null) return raw == null || raw.isEmpty ? '—' : raw;
  return formatCurrencyAmount(ref, raw, settings.baseCurrency);
}

/// Formats an amount the server sent in [currency], base or secondary.
///
/// The statement is one currency at a time, so the exponent comes from the
/// deployment's scale. A currency outside that pair keeps the server's string
/// rather than a guessed format.
String formatCurrencyAmount(WidgetRef ref, String? raw, String? currency) {
  if (raw == null || raw.isEmpty) return '—';
  final MoneyScale? scale = moneyScaleOf(ref);
  if (scale == null || currency == null) return raw;
  try {
    return MoneyFormatter().format(Money.parse(raw, currency, scale));
  } on MoneyException {
    return raw;
  }
}

/// Formats an amount with the currency code that heads it, e.g.
/// `SYP 72,000.00`.
///
/// A list row or a line item has no separate currency column, so the code stays
/// visible next to the grouped number. In an RTL flow the two LTR runs may read
/// amount-first, which is the usual Arabic convention.
String formatAmountWithCurrency(WidgetRef ref, String? raw, String? currency) {
  if (raw == null || raw.isEmpty) return '—';
  final String amount = formatCurrencyAmount(ref, raw, currency);
  return currency == null ? amount : '$currency $amount';
}

/// The deployment's currency pair and exponents, or null before the config is
/// read. A screen that adds amounts itself needs the same scale the formatter
/// uses.
MoneyScale? moneyScaleOf(WidgetRef ref) {
  final SystemConfig? settings = _settingsOf(ref);
  if (settings == null) return null;
  try {
    return MoneyScale(
      baseCurrency: settings.baseCurrency,
      baseDecimals: settings.money.amountDecimals,
      secondaryCurrency: settings.secondaryCurrency,
      secondaryDecimals: settings.money.amountDecimals,
    );
  } on MoneyException {
    return null;
  }
}

SystemConfig? _settingsOf(WidgetRef ref) => switch (ref.watch(systemConfigProvider)) {
  AsyncData<SystemConfig>(:final value) => value,
  _ => null,
};
