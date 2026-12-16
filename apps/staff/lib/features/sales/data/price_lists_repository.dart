import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:dio/dio.dart';

import '../domain/price_list.dart';

/// What the price-list screens need from the network.
abstract interface class PriceListsSource {
  Future<PriceListPage> list({String? search, bool includeInactive, int limit, int offset});

  Future<PriceListDetail> get(String priceListId);

  Future<PriceListDetail> create({
    required String code,
    required String name,
    bool isDefault,
    bool isActive,
    required String idempotencyKey,
  });

  Future<PriceListDetail> update(
    String priceListId, {
    String? code,
    String? name,
    bool? isDefault,
    bool? isActive,
    required String idempotencyKey,
  });

  /// Sets or replaces one or more `(item, currency, minQty)` tiers.
  Future<PriceListDetail> upsertItems(
    String priceListId,
    List<PriceListItemInput> items, {
    required String idempotencyKey,
  });

  /// Removes one tier of one item.
  Future<PriceListDetail> removeItem(
    String priceListId, {
    required String itemId,
    required String currency,
    required String minQty,
    required String idempotencyKey,
  });
}

/// `GET/POST /v1/price-lists` and its tier routes.
final class PriceListsRepository implements PriceListsSource {
  PriceListsRepository(this._dio);

  final Dio _dio;

  static Options _keyed(String idempotencyKey) => Options(
    headers: <String, Object?>{Idempotency.header: idempotencyKey},
    extra: <String, Object?>{Idempotency.extraKey: idempotencyKey},
  );

  @override
  Future<PriceListPage> list({
    String? search,
    bool includeInactive = false,
    int limit = 20,
    int offset = 0,
  }) async {
    final String trimmed = search?.trim() ?? '';
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/v1/price-lists',
      queryParameters: <String, Object?>{
        'search': ?(trimmed.isEmpty ? null : trimmed),
        'includeInactive': includeInactive ? 'true' : 'false',
        'limit': limit,
        'offset': offset,
      },
    );
    return PriceListPage.fromJson(_object(response, 'GET /v1/price-lists'));
  }

  @override
  Future<PriceListDetail> get(String priceListId) async {
    final Response<dynamic> response = await _dio.get<dynamic>('/v1/price-lists/$priceListId');
    return _detail(response, 'GET /v1/price-lists/:id');
  }

  @override
  Future<PriceListDetail> create({
    required String code,
    required String name,
    bool isDefault = false,
    bool isActive = true,
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/price-lists',
      data: <String, Object?>{
        'code': code,
        'name': name,
        'isDefault': isDefault,
        'isActive': isActive,
      },
      options: _keyed(idempotencyKey),
    );
    return _detail(response, 'POST /v1/price-lists');
  }

  @override
  Future<PriceListDetail> update(
    String priceListId, {
    String? code,
    String? name,
    bool? isDefault,
    bool? isActive,
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.patch<dynamic>(
      '/v1/price-lists/$priceListId',
      data: <String, Object?>{
        'code': ?code,
        'name': ?name,
        'isDefault': ?isDefault,
        'isActive': ?isActive,
      },
      options: _keyed(idempotencyKey),
    );
    return _detail(response, 'PATCH /v1/price-lists/:id');
  }

  @override
  Future<PriceListDetail> upsertItems(
    String priceListId,
    List<PriceListItemInput> items, {
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/price-lists/$priceListId/items',
      data: <String, Object?>{
        'items': <Map<String, Object?>>[for (final item in items) item.toJson()],
      },
      options: _keyed(idempotencyKey),
    );
    return _detail(response, 'POST /v1/price-lists/:id/items');
  }

  @override
  Future<PriceListDetail> removeItem(
    String priceListId, {
    required String itemId,
    required String currency,
    required String minQty,
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.delete<dynamic>(
      '/v1/price-lists/$priceListId/items/$itemId',
      queryParameters: <String, Object?>{'currency': currency, 'minQty': minQty},
      options: _keyed(idempotencyKey),
    );
    return _detail(response, 'DELETE /v1/price-lists/:id/items/:itemId');
  }

  PriceListDetail _detail(Response<dynamic> response, String route) {
    final Map<String, Object?> data = _object(response, route);
    final Object? priceList = data['priceList'];
    if (priceList is! Map<String, Object?>) {
      throw FormatException('$route must carry a priceList');
    }
    return PriceListDetail.fromJson(priceList);
  }

  Map<String, Object?> _object(Response<dynamic> response, String route) {
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw FormatException('$route must answer a JSON object');
    }
    return data;
  }
}
