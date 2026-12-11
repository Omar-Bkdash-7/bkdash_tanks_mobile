import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_data_cache/bkdash_data_cache.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/bootstrap.dart';
import '../../../app/providers.dart';
import '../data/catalog_repository.dart';
import '../data/catalogue_cache.dart';
import '../domain/catalog_item.dart';
import 'catalogue_controller.dart';

/// `GET /me/catalog` on the same transport as every other call.
final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  return CatalogRepository(ref.watch(authStackProvider).http.api.me);
});

/// The signed-in customer's catalogue cache, or null when signed out.
///
/// The owner is the session's user id, never a parameter, so a screen cannot
/// read another account's rows. A cache that cannot be opened (a broken file, a
/// platform without support storage) is not fatal: the controller treats it as
/// a miss and the catalogue still works online.
final catalogueCacheProvider = FutureProvider<CatalogueCache?>((ref) async {
  final session = ref.watch(sessionStateProvider);
  if (session is! SessionSignedIn) return null;
  final database = await ref.watch(cacheDatabaseProvider.future);
  return CatalogueCache(
    cache: ReferenceCache(
      database: database,
      clock: ref.watch(clockProvider),
      ownerId: session.session.userId,
    ),
  );
});

/// Drops the catalogue cache after a write that changed prices.
///
/// C3 calls this after `POST /me/orders` is accepted; invalidating only the
/// order's currency would leave a switch to the other one showing the old
/// prices, so the whole kind goes.
final catalogueCacheInvalidatorProvider = Provider<Future<void> Function()>((ref) {
  return () async {
    final cache = await ref.read(catalogueCacheProvider.future);
    await cache?.invalidate();
  };
});

/// The currencies the switch offers, from `/v1/config`.
final catalogueCurrencyOptionsProvider = Provider<List<String>>((ref) {
  final config = ref.watch(bootstrapProvider).requireValue.systemConfig;
  return List<String>.unmodifiable(config.currencies);
});

/// The switch's selection; null means "whatever the config calls base".
final catalogueCurrencyProvider = NotifierProvider<CatalogueCurrencyController, String?>(
  CatalogueCurrencyController.new,
);

final class CatalogueCurrencyController extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String currency) => state = currency;
}

/// The currency the list is actually reading.
///
/// A stale selection from a previous deployment (or a hand-edited preference)
/// falls back to the config's base currency instead of asking for a code the
/// deployment does not know.
final catalogueEffectiveCurrencyProvider = Provider<String>((ref) {
  final config = ref.watch(bootstrapProvider).requireValue.systemConfig;
  final selected = ref.watch(catalogueCurrencyProvider);
  if (selected != null && config.currencies.contains(selected)) return selected;
  return config.baseCurrency;
});

/// The debounced search text; the list widget owns the 350 ms debounce.
final catalogueSearchProvider = NotifierProvider<CatalogueSearchController, String>(
  CatalogueSearchController.new,
);

final class CatalogueSearchController extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) {
    final next = value.trim();
    if (next != state) state = next;
  }
}

/// One item, for a detail screen opened without it in memory.
///
/// The list passes the item through `extra`, so the usual open does not fetch.
/// A deep link has only the SKU: the generated catalogue has no by-id endpoint,
/// and its search matches the SKU, so one search is the contract's own lookup.
final catalogueItemProvider = FutureProvider.family<CatalogItem, String>((ref, sku) async {
  final CatalogueState state = ref.read(catalogueControllerProvider);
  final CatalogItem? current = _bySku(state.items, sku);
  if (current != null) return current;

  final page = await ref
      .watch(catalogRepositoryProvider)
      .page(currency: ref.watch(catalogueEffectiveCurrencyProvider), search: sku, limit: 100);
  final exact = _bySku(page.items, sku);
  if (exact == null) {
    throw const NotFoundFailure(message: 'the item is not in this price list');
  }
  return exact;
});

CatalogItem? _bySku(Iterable<CatalogItem> items, String sku) {
  for (final item in items) {
    if (item.sku == sku) return item;
  }
  return null;
}
