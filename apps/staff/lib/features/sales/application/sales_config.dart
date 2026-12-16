import 'package:bkdash_api_client/bkdash_api_client.dart' show SystemConfig;
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/bootstrap.dart';

/// The deployment's sales configuration: the money scale and the two codes.
///
/// Every sales screen builds its amounts from this one object, so the base and
/// secondary currency (and their decimals) cannot differ between a list, a
/// detail and a form.
final class SalesConfig {
  const SalesConfig({required this.scale, required this.currencies});

  final MoneyScale scale;
  final List<String> currencies;

  String get baseCurrency => scale.baseCurrency;
  String get secondaryCurrency => scale.secondaryCurrency;

  bool get hasSecondary => currencies.contains(secondaryCurrency);
}

/// The config a started app already holds.
SalesConfig salesConfigOf(SystemConfig config) => SalesConfig(
  scale: MoneyScale(
    baseCurrency: config.baseCurrency,
    baseDecimals: config.money.amountDecimals,
    secondaryCurrency: config.secondaryCurrency,
    secondaryDecimals: config.money.amountDecimals,
  ),
  currencies: List<String>.unmodifiable(config.currencies),
);

/// Null until `GET /v1/config` has answered; the bootstrap guarantees it before
/// the shell renders, so only a test or a startup screen can see null.
final salesConfigProvider = Provider<SalesConfig?>((ref) {
  return switch (ref.watch(systemConfigProvider)) {
    AsyncData<SystemConfig>(:final value) => salesConfigOf(value),
    _ => null,
  };
});

/// The business day a form defaults to.
///
/// The server's factory zone is an IANA name, not an offset, and the app has no
/// tz database; a form therefore asks the user for the date and this helper only
/// fills the device's current day as a starting point, never as a silent
/// accounting decision.
BusinessDate currentBusinessDate(DateTime now) {
  final DateTime local = now.toLocal();
  return BusinessDate(local.year, local.month, local.day);
}

/// The clock's current day, in the device zone the user is reading.
BusinessDate todayFor(Clock clock) => currentBusinessDate(clock.now());

/// The deployment's currencies for a picker, base first and never empty.
///
/// The bootstrap guarantees [salesConfigProvider] before the shell renders; the
/// fallback only covers a screen test that pumps before the config resolves.
/// The secondary currency is added when the server's list omits it, so a form
/// can always offer the pair its MoneyScale can format.
List<String> salesCurrencies(WidgetRef ref) {
  final SalesConfig? config = ref.watch(salesConfigProvider);
  if (config == null) return const <String>['SYP', 'USD'];
  if (config.currencies.isNotEmpty) return config.currencies;
  return <String>[
    config.baseCurrency,
    if (config.secondaryCurrency.isNotEmpty && config.secondaryCurrency != config.baseCurrency)
      config.secondaryCurrency,
  ];
}
