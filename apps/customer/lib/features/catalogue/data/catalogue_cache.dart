import 'package:bkdash_data_cache/bkdash_data_cache.dart';

import '../domain/catalog_item.dart';

/// A catalogue page read back from the device.
final class CachedCatalogue {
  const CachedCatalogue({required this.page, required this.fetchedAt, required this.freshness});

  final CatalogPage page;

  /// When the server answered; the screen shows this as "updated hh:mm".
  final DateTime fetchedAt;

  final CacheFreshness freshness;

  bool get isFresh => freshness == CacheFreshness.fresh;

  /// Past its TTL but inside the stale window: show it and revalidate behind it.
  bool get isStale => freshness == CacheFreshness.stale;
}

/// The catalogue's slice of the shared reference cache.
///
/// One record per currency: the switch is the only filter that changes which
/// price list rows the customer sees, so it is the only thing the cache key
/// carries. A search is a network question — caching every query would turn the
/// cache into a second index that can disagree with the list.
///
/// The kind is [ReferenceKind.catalog], which follows the policy's default
/// ten-minute TTL (design/03); the stamp says when the rows were fetched.
final class CatalogueCache {
  CatalogueCache({required this.cache});

  static const ReferenceKind kind = ReferenceKind.catalog;

  /// The record id of one currency's first page.
  static String recordIdFor(String currency) => currency;

  final ReferenceCache cache;

  /// The cached first page of [currency], or null when it is absent or older
  /// than the stale window.
  ///
  /// A row the current model cannot read — a contract change, a hand-edited
  /// file — is deleted instead of thrown: a broken cache must not block the
  /// network, and keeping it would make every open pay the same failure.
  Future<CachedCatalogue?> read(String currency) async {
    try {
      final CachedReference? row = await cache.read(kind, recordIdFor(currency));
      if (row == null) return null;
      return CachedCatalogue(
        page: CatalogPage.fromJson(row.payload),
        fetchedAt: row.fetchedAt,
        freshness: row.freshness,
      );
    } on Object {
      await cache.invalidate(kind, recordId: recordIdFor(currency));
      return null;
    }
  }

  /// Stores [page] as the current answer for [currency].
  Future<CacheWriteOutcome> write(String currency, CatalogPage page) {
    return cache.write(kind, recordIdFor(currency), page.toJson());
  }

  /// Drops one currency's page, or every currency's when [currency] is null.
  ///
  /// C3 calls this after an order is accepted, so the next catalogue read
  /// cannot answer with the prices the order just replaced.
  Future<int> invalidate({String? currency}) {
    return cache.invalidate(kind, recordId: currency == null ? null : recordIdFor(currency));
  }

  /// Deletes every catalogue row this cache's owner holds, for logout.
  Future<int> purge() => purgeCachedReferences(cache.database, ownerId: cache.ownerId);
}
