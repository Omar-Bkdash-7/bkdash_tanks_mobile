import 'package:bkdash_api_client/bkdash_api_client.dart' show SystemConfig;
import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/bootstrap.dart';
import '../../../app/providers.dart';
import '../data/adjustments_repository.dart';
import '../data/items_repository.dart';
import '../data/reference_repository.dart';
import '../data/stock_repository.dart';
import '../data/stocktake_draft_store.dart';

/// The four inventory sources, one provider each so a test overrides one.
final itemsRepositoryProvider = Provider<ItemsSource>((ref) {
  return ItemsRepository(ref.watch(authStackProvider).http.dio);
});

final referenceRepositoryProvider = Provider<ReferenceSource>((ref) {
  return ReferenceRepository(ref.watch(authStackProvider).http.dio);
});

final stockRepositoryProvider = Provider<StockSource>((ref) {
  return StockRepository(ref.watch(authStackProvider).http.dio);
});

final adjustmentsRepositoryProvider = Provider<AdjustmentsSource>((ref) {
  return AdjustmentsRepository(ref.watch(authStackProvider).http.dio);
});

final stocktakeDraftStoreProvider = Provider<StocktakeDraftStore>((ref) {
  return SharedPreferencesStocktakeDraftStore();
});

/// The user whose local draft this device holds, or null while signed out.
///
/// The stocktake record is keyed by it, so two clerks sharing a tablet never
/// see each other's counts.
final inventoryUserIdProvider = Provider<String?>((ref) {
  final SessionState state = ref.watch(sessionStateProvider);
  return switch (state) {
    SessionSignedIn(:final session) || SessionExpired(:final session) => session.claims.userId,
    SessionUnknown() || SessionSignedOut() => null,
  };
});

/// The deployment's money scale, for the cost columns of a balance or ledger.
///
/// Null until `GET /v1/config` answers; the bootstrap resolves it before the
/// shell renders, so only a screen test can see null.
final inventoryMoneyScaleProvider = Provider<MoneyScale?>((ref) {
  return switch (ref.watch(systemConfigProvider)) {
    AsyncData<SystemConfig>(:final value) => MoneyScale(
      baseCurrency: value.baseCurrency,
      baseDecimals: value.money.amountDecimals,
      secondaryCurrency: value.secondaryCurrency,
      secondaryDecimals: value.money.amountDecimals,
    ),
    _ => null,
  };
});

/// Formats a base-currency cost, or null when the config is not loaded yet.
String? formatBaseAmount(WidgetRef ref, String amount) {
  final MoneyScale? scale = ref.watch(inventoryMoneyScaleProvider);
  if (scale == null) return null;
  try {
    return const MoneyFormatter().format(Money.parse(amount, scale.baseCurrency, scale));
  } on Object {
    // A cost the app cannot read is not worth a crash in a list row.
    return null;
  }
}

/// The published business date a form starts on: the device's day.
BusinessDate businessToday(Clock clock) => BusinessDate.fromDateTime(clock.now());
