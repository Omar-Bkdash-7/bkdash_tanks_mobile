import 'package:bkdash_api_client/bkdash_api_client.dart' show SystemConfig;
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:decimal/decimal.dart' show RationalExt;

import '../domain/dashboard_snapshot.dart';

/// Formats the dashboard's amounts once, in the currency the toggle selected.
final class DashboardAmounts {
  const DashboardAmounts._({
    required this.base,
    required this.secondary,
    required this.selected,
    required this.scale,
    required this.rate,
    required this.canSwitch,
  });

  /// The amounts for [snapshot] in [requested] (null means the base currency).
  ///
  /// The rate travels with the receivables part; without it a secondary view
  /// would be an invented number, so the switch stays on the base currency.
  factory DashboardAmounts.forSnapshot(
    DashboardSnapshot snapshot, {
    required SystemConfig? settings,
    required String? requested,
  }) {
    final String base = snapshot.baseCurrency;
    final String? secondary = settings?.secondaryCurrency;
    final String? fxRate = switch (snapshot.receivables) {
      DashboardAvailable<Receivables>(:final value) => value.fxRate,
      DashboardUnavailable<Receivables>() => null,
    };
    final bool canSwitch = secondary != null && secondary != base && fxRate != null;
    return DashboardAmounts._(
      base: base,
      secondary: secondary,
      selected: canSwitch ? requested ?? base : base,
      scale: settings == null
          ? null
          : MoneyScale(
              baseCurrency: settings.baseCurrency,
              baseDecimals: settings.money.amountDecimals,
              secondaryCurrency: settings.secondaryCurrency,
              secondaryDecimals: settings.money.amountDecimals,
            ),
      rate: canSwitch ? fxRate : null,
      canSwitch: canSwitch,
    );
  }

  final String base;

  /// The deployment's secondary currency, when it has one.
  final String? secondary;

  /// The currency the cards show: the toggle's choice, or the base currency.
  final String selected;

  final MoneyScale? scale;

  /// The official rate: base-currency units per one secondary-currency unit
  /// (the direction the server converts secondary balances with). A base
  /// amount therefore becomes secondary by division.
  final String? rate;

  /// True when the pair and a usable rate make a secondary view possible.
  final bool canSwitch;

  /// A base-currency amount, converted when the secondary view is on.
  String convert(String value) {
    final MoneyScale? moneyScale = scale;
    if (moneyScale == null) return value;
    try {
      final Decimal amount = parseDecimal(value, label: base, maxDecimals: 4);
      if (selected == base || rate == null) {
        return MoneyFormatter().format(Money(amount, base, moneyScale));
      }
      final Decimal converted = (amount / parseDecimal(rate!, label: 'rate', maxDecimals: 6))
          .toDecimal(scaleOnInfinitePrecision: 6);
      return MoneyFormatter().format(Money(converted, selected, moneyScale));
    } on FormatException {
      return value;
    } on MoneyException {
      return value;
    }
  }

  /// The entry of [amounts] in the selected currency, or the first one when the
  /// section has no such entry.
  String pick(List<CurrencyAmount> amounts) {
    if (amounts.isEmpty) return '—';
    for (final amount in amounts) {
      if (amount.currency.toUpperCase() == selected.toUpperCase()) {
        return format(amount.outstanding, amount.currency);
      }
    }
    return format(amounts.first.outstanding, amounts.first.currency);
  }

  String format(String value, String currency) {
    final MoneyScale? moneyScale = scale;
    if (moneyScale == null || !moneyScale.knows(currency)) return value;
    try {
      return MoneyFormatter().format(Money.parse(value, currency, moneyScale));
    } on MoneyException {
      return value;
    }
  }
}
