import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../data/exchange_rates_repository.dart';
import '../domain/official_rates.dart';

final exchangeRatesRepositoryProvider = Provider<ExchangeRatesSource>((ref) {
  return ExchangeRatesRepository(ref.watch(authStackProvider).http.dio);
});

/// The official rates, or [OfficialRates.empty] when the account cannot read
/// them. The form then asks for the rate instead of blocking on a 403.
final officialRatesProvider = FutureProvider<OfficialRates>((ref) async {
  try {
    return await ref.watch(exchangeRatesRepositoryProvider).current();
  } on ForbiddenFailure {
    return OfficialRates.empty;
  } on AppFailure {
    return OfficialRates.empty;
  }
});

/// The official rates from [value], or [OfficialRates.empty] while loading or
/// after a failure.
OfficialRates officialRatesValue(AsyncValue<OfficialRates> value) {
  return switch (value) {
    AsyncData<OfficialRates>(:final value) => value,
    _ => OfficialRates.empty,
  };
}
