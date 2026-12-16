import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:dio/dio.dart';

import '../domain/purchase_invoice.dart';

/// What the purchase invoice screens need from the network.
abstract interface class PurchaseInvoicesSource {
  Future<PurchaseInvoicePage> list({String? supplierId, int limit, int offset});

  Future<PurchaseInvoice> get(String invoiceId);

  /// `POST /v1/purchase-invoices` — always a `DRAFT`.
  Future<PurchaseInvoice> create(PurchaseInvoiceWrite write, {required String idempotencyKey});

  /// `PATCH /v1/purchase-invoices/:id` — the editor's own version decides.
  Future<PurchaseInvoice> update(
    String invoiceId,
    PurchaseInvoiceWrite write, {
    required int expectedVersion,
    required String idempotencyKey,
  });

  /// `POST /v1/purchase-invoices/:id/confirm` — the ledger entry and the saga.
  Future<PurchaseInvoice> confirm(String invoiceId, {required String idempotencyKey});

  /// `POST /v1/purchase-invoices/:id/cancel` — the reversing entry.
  Future<PurchaseInvoice> cancel(
    String invoiceId, {
    String? reason,
    required String idempotencyKey,
  });

  /// `POST /v1/purchase-invoices/:id/retry` — republishes a `FAILED` posting.
  Future<PurchaseInvoice> retry(String invoiceId, {required String idempotencyKey});
}

/// The purchase invoice routes in the app's types.
///
/// The list sends the supplier and the paging only: the pinned contract lists
/// no query parameter on this route. Every write carries an `Idempotency-Key`.
final class PurchaseInvoicesRepository implements PurchaseInvoicesSource {
  PurchaseInvoicesRepository(this._dio);

  final Dio _dio;

  static Options _keyed(String idempotencyKey) => Options(
    headers: <String, Object?>{Idempotency.header: idempotencyKey},
    extra: <String, Object?>{Idempotency.extraKey: idempotencyKey},
  );

  @override
  Future<PurchaseInvoicePage> list({String? supplierId, int limit = 20, int offset = 0}) async {
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/v1/purchase-invoices',
      queryParameters: <String, Object?>{
        'supplierId': ?supplierId,
        'limit': limit,
        'offset': offset,
      },
    );
    return PurchaseInvoicePage.fromJson(_object(response, 'GET /v1/purchase-invoices'));
  }

  @override
  Future<PurchaseInvoice> get(String invoiceId) async {
    final Response<dynamic> response = await _dio.get<dynamic>('/v1/purchase-invoices/$invoiceId');
    return _invoice(response, 'GET /v1/purchase-invoices/:id');
  }

  @override
  Future<PurchaseInvoice> create(
    PurchaseInvoiceWrite write, {
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/purchase-invoices',
      data: write.toJson(),
      options: _keyed(idempotencyKey),
    );
    return _invoice(response, 'POST /v1/purchase-invoices');
  }

  @override
  Future<PurchaseInvoice> update(
    String invoiceId,
    PurchaseInvoiceWrite write, {
    required int expectedVersion,
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.patch<dynamic>(
      '/v1/purchase-invoices/$invoiceId',
      data: write.toUpdateJson(expectedVersion),
      options: _keyed(idempotencyKey),
    );
    return _invoice(response, 'PATCH /v1/purchase-invoices/:id');
  }

  @override
  Future<PurchaseInvoice> confirm(String invoiceId, {required String idempotencyKey}) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/purchase-invoices/$invoiceId/confirm',
      options: _keyed(idempotencyKey),
    );
    return _invoice(response, 'POST /v1/purchase-invoices/:id/confirm');
  }

  @override
  Future<PurchaseInvoice> cancel(
    String invoiceId, {
    String? reason,
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/purchase-invoices/$invoiceId/cancel',
      // The pinned OpenAPI omits the body, but the gateway accepts an optional
      // reason (strict, max 2,000) and the service stores it on the document.
      data: <String, Object?>{'reason': ?reason},
      options: _keyed(idempotencyKey),
    );
    return _invoice(response, 'POST /v1/purchase-invoices/:id/cancel');
  }

  @override
  Future<PurchaseInvoice> retry(String invoiceId, {required String idempotencyKey}) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/purchase-invoices/$invoiceId/retry',
      options: _keyed(idempotencyKey),
    );
    return _invoice(response, 'POST /v1/purchase-invoices/:id/retry');
  }

  Map<String, Object?> _object(Response<dynamic> response, String route) {
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw FormatException('$route must answer a JSON object');
    }
    return data;
  }

  PurchaseInvoice _invoice(Response<dynamic> response, String route) {
    final Map<String, Object?> data = _object(response, route);
    final Object? invoice = data['invoice'];
    if (invoice is! Map<String, Object?>) {
      throw FormatException('$route must carry an invoice');
    }
    return PurchaseInvoice.fromJson(invoice);
  }
}
