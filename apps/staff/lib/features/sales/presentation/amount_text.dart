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
  if (raw == null || raw.isEmpty) return '—';
  final SystemConfig? settings = switch (ref.watch(systemConfigProvider)) {
    AsyncData<SystemConfig>(:final value) => value,
    _ => null,
  };
  if (settings == null) return raw;
  try {
    final MoneyScale scale = MoneyScale(
      baseCurrency: settings.baseCurrency,
      baseDecimals: settings.money.amountDecimals,
      secondaryCurrency: settings.secondaryCurrency,
      secondaryDecimals: settings.money.amountDecimals,
    );
    return MoneyFormatter().format(Money.parse(raw, settings.baseCurrency, scale));
  } on MoneyException {
    return raw;
  }
}
