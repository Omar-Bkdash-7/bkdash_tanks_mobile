import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:dio/dio.dart';

import '../domain/supplier_payment.dart';

/// What the supplier payment screens need from the network.
abstract interface class SupplierPaymentsSource {
  Future<SupplierPaymentPage> list({String? supplierId, int limit, int offset});

  Future<SupplierPayment> get(String paymentId);

  /// `POST /v1/supplier-payments` — confirmed at once, with its allocations.
  Future<SupplierPayment> create(SupplierPaymentWrite write, {required String idempotencyKey});

  /// `POST /v1/supplier-payments/:id/void` — a reversing entry that frees the
  /// invoices it settled.
  Future<SupplierPayment> voidPayment(
    String paymentId, {
    String? reason,
    required String idempotencyKey,
  });
}

/// The supplier payment routes in the app's types.
final class SupplierPaymentsRepository implements SupplierPaymentsSource {
  SupplierPaymentsRepository(this._dio);

  final Dio _dio;

  static Options _keyed(String idempotencyKey) => Options(
    headers: <String, Object?>{Idempotency.header: idempotencyKey},
    extra: <String, Object?>{Idempotency.extraKey: idempotencyKey},
  );

  @override
  Future<SupplierPaymentPage> list({String? supplierId, int limit = 20, int offset = 0}) async {
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/v1/supplier-payments',
      queryParameters: <String, Object?>{
        'supplierId': ?supplierId,
        'limit': limit,
        'offset': offset,
      },
    );
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw const FormatException('GET /v1/supplier-payments must answer a JSON object');
    }
    return SupplierPaymentPage.fromJson(data);
  }

  @override
  Future<SupplierPayment> get(String paymentId) async {
    final Response<dynamic> response = await _dio.get<dynamic>('/v1/supplier-payments/$paymentId');
    return _payment(response, 'GET /v1/supplier-payments/:id');
  }

  @override
  Future<SupplierPayment> create(
    SupplierPaymentWrite write, {
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/supplier-payments',
      data: write.toJson(),
      options: _keyed(idempotencyKey),
    );
    return _payment(response, 'POST /v1/supplier-payments');
  }

  @override
  Future<SupplierPayment> voidPayment(
    String paymentId, {
    String? reason,
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/supplier-payments/$paymentId/void',
      // The pinned OpenAPI omits the body, but the gateway accepts an optional
      // reason (strict, max 2,000) and the service stores it on the payment.
      data: <String, Object?>{'reason': ?reason},
      options: _keyed(idempotencyKey),
    );
    return _payment(response, 'POST /v1/supplier-payments/:id/void');
  }

  SupplierPayment _payment(Response<dynamic> response, String route) {
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw FormatException('$route must answer a JSON object');
    }
    final Object? payment = data['payment'];
    if (payment is! Map<String, Object?>) {
      throw FormatException('$route must carry a payment');
    }
    return SupplierPayment.fromJson(payment);
  }
}
