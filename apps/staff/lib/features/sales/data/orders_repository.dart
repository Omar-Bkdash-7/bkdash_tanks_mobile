import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:dio/dio.dart';

import '../domain/sales_order.dart';

/// What the order screens need from the network.
abstract interface class OrdersSource {
  Future<OrderPage> list({
    String? search,
    OrderStatus? status,
    OrderSource? source,
    String? customerId,
    int limit,
    int offset,
  });

  Future<SalesOrder> get(String orderId);

  /// `POST /v1/orders` — staff master data, always `DRAFT`.
  Future<SalesOrder> create(SalesDocumentDraft draft, {required String idempotencyKey});

  Future<SalesOrder> confirm(String orderId, {required String idempotencyKey});

  Future<SalesOrder> reject(
    String orderId, {
    required String reason,
    required String idempotencyKey,
  });

  Future<SalesOrder> cancel(
    String orderId, {
    required String reason,
    required String idempotencyKey,
  });
}

/// `GET/POST /v1/orders` and its three transitions.
///
/// The list sends only the filters design/03 names and omits the empty ones; the
/// gateway validates its query strictly. Every write carries its own
/// `Idempotency-Key`.
final class OrdersRepository implements OrdersSource {
  OrdersRepository(this._dio);

  final Dio _dio;

  static Options _keyed(String idempotencyKey) => Options(
    headers: <String, Object?>{Idempotency.header: idempotencyKey},
    extra: <String, Object?>{Idempotency.extraKey: idempotencyKey},
  );

  @override
  Future<OrderPage> list({
    String? search,
    OrderStatus? status,
    OrderSource? source,
    String? customerId,
    int limit = 20,
    int offset = 0,
  }) async {
    final String trimmed = search?.trim() ?? '';
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/v1/orders',
      queryParameters: <String, Object?>{
        'search': ?(trimmed.isEmpty ? null : trimmed),
        'status': ?status?.wireName,
        'source': ?source?.wireName,
        'customerId': ?customerId,
        'limit': limit,
        'offset': offset,
      },
    );
    return OrderPage.fromJson(_object(response, 'GET /v1/orders'));
  }

  @override
  Future<SalesOrder> get(String orderId) async {
    final Response<dynamic> response = await _dio.get<dynamic>('/v1/orders/$orderId');
    return _order(response, 'GET /v1/orders/:id');
  }

  @override
  Future<SalesOrder> create(SalesDocumentDraft draft, {required String idempotencyKey}) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/orders',
      data: draft.toOrderJson(),
      options: _keyed(idempotencyKey),
    );
    return _order(response, 'POST /v1/orders');
  }

  @override
  Future<SalesOrder> confirm(String orderId, {required String idempotencyKey}) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/orders/$orderId/confirm',
      options: _keyed(idempotencyKey),
    );
    return _order(response, 'POST /v1/orders/:id/confirm');
  }

  @override
  Future<SalesOrder> reject(
    String orderId, {
    required String reason,
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/orders/$orderId/reject',
      data: <String, Object?>{'reason': reason},
      options: _keyed(idempotencyKey),
    );
    return _order(response, 'POST /v1/orders/:id/reject');
  }

  @override
  Future<SalesOrder> cancel(
    String orderId, {
    required String reason,
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/orders/$orderId/cancel',
      data: <String, Object?>{'reason': reason},
      options: _keyed(idempotencyKey),
    );
    return _order(response, 'POST /v1/orders/:id/cancel');
  }

  Map<String, Object?> _object(Response<dynamic> response, String route) {
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw FormatException('$route must answer a JSON object');
    }
    return data;
  }

  SalesOrder _order(Response<dynamic> response, String route) {
    final Map<String, Object?> data = _object(response, route);
    final Object? order = data['order'];
    if (order is! Map<String, Object?>) {
      throw FormatException('$route must carry an order');
    }
    return SalesOrder.fromJson(order);
  }
}
