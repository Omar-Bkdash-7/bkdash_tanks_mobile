import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:dio/dio.dart' show CancelToken;

import '../domain/catalog_item.dart';

/// The one reader of `GET /v1/me/catalog`.
///
/// The generated client knows the route, the transport maps failures to
/// [AppFailure]s, and this repository only turns wire rows into the app's
/// decimal-safe entity. No screen parses a currency or a tier.
final class CatalogRepository {
  CatalogRepository(this._client);

  final MeClient _client;

  /// One page of the customer's price list.
  ///
  /// [currency] is always sent as the preferred currency; an item without a
  /// price row in it comes back in its fallback currency, so callers compare
  /// [CatalogItem.currency] before treating a row as a price for this cart.
  /// [search] matches the SKU or the name; an empty search is omitted rather
  /// than sent as `""`.
  Future<CatalogPage> page({
    required String currency,
    int offset = 0,
    int limit = 100,
    String? search,
    CancelToken? cancelToken,
  }) async {
    final bool hasSearch = search != null && search.trim().isNotEmpty;
    final response = await _client.meControllerCatalog(
      currency: currency,
      offset: offset,
      limit: limit,
      search: hasSearch ? search.trim() : null,
      cancelToken: cancelToken,
    );
    return CatalogPage.fromDto(response);
  }
}
