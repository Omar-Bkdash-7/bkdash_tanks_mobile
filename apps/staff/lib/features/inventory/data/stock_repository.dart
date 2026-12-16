import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:dio/dio.dart';

import '../domain/stock.dart';

/// The read side of stock: balances, the ledger and the quick check.
abstract interface class StockSource {
  Future<StockBalancePage> balances({bool lowStockOnly, int limit, int offset});

  Future<MovementPage> ledger({
    String? itemId,
    MovementType? type,
    BusinessDate? from,
    BusinessDate? to,
    int limit,
    int offset,
  });

  /// `POST /v1/stock/availability` — never a reservation (design/04).
  Future<AvailabilityResult> availability(List<AvailabilityRequestLine> lines);
}

/// `GET /v1/stock/balances`, `GET /v1/stock/ledger` and the check route.
///
/// All three need `inventory:read`. The balance and ledger answers carry their
/// own `costsVisible`, so a caller without `costs:read` receives no cost value
/// to hide; the screens read that flag instead of guessing from permissions.
///
/// Query names come from the gateway's own zod schemas
/// (`apps/gateway/src/inventory/stock.controller.ts` in the backend repository),
/// which are `.strict()`: an unknown parameter is a `400`.
///
/// - balances: `search`, `type`, `categoryId`, `lowStockOnly` (`'true'`/
///   `'false'`), `limit`, `offset`. There is **no** `itemId` filter.
/// - ledger: `itemId`, `type`, `sourceType`, `sourceId`, `from`, `to`, `limit`,
///   `offset`.
///
/// Only the names the screens use are sent.
final class StockRepository implements StockSource {
  StockRepository(this._dio);

  final Dio _dio;

  @override
  Future<StockBalancePage> balances({
    bool lowStockOnly = false,
    int limit = 20,
    int offset = 0,
  }) async {
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/v1/stock/balances',
      queryParameters: <String, Object?>{
        if (lowStockOnly) 'lowStockOnly': 'true',
        'limit': limit,
        'offset': offset,
      },
    );
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw const FormatException('GET /v1/stock/balances must answer a JSON object');
    }
    return StockBalancePage.fromJson(data);
  }

  @override
  Future<MovementPage> ledger({
    String? itemId,
    MovementType? type,
    BusinessDate? from,
    BusinessDate? to,
    int limit = 20,
    int offset = 0,
  }) async {
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/v1/stock/ledger',
      queryParameters: <String, Object?>{
        // The ledger screen uses the empty string for "no item"; the gateway's
        // strict schema expects a uuid, so an empty scope must not be sent.
        'itemId': ?(itemId == null || itemId.isEmpty ? null : itemId),
        'type': ?type?.wireName,
        'from': ?from?.iso8601,
        'to': ?to?.iso8601,
        'limit': limit,
        'offset': offset,
      },
    );
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw const FormatException('GET /v1/stock/ledger must answer a JSON object');
    }
    return MovementPage.fromJson(data);
  }

  @override
  Future<AvailabilityResult> availability(List<AvailabilityRequestLine> lines) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/stock/availability',
      data: <String, Object?>{
        'lines': <Map<String, Object?>>[for (final line in lines) line.toJson()],
      },
      // The contract's exempt read-only POST: the interceptor rejects an unsafe
      // request without a key unless it carries the explicit skip flag.
      options: Options(extra: <String, Object?>{Idempotency.skipKey: true}),
    );
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw const FormatException('POST /v1/stock/availability must answer a JSON object');
    }
    // The route refuses an item it does not know with `ok: false` and a reason,
    // not with a page of zeroes.
    if (data['ok'] == false) {
      final Object? reason = data['reason'];
      throw BusinessFailure(reason is String ? reason : 'unknown_item');
    }
    return AvailabilityResult.fromJson(data);
  }
}
