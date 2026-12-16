import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:dio/dio.dart';

import '../domain/invoice.dart';

/// What the invoice screens need from the network.
abstract interface class InvoicesSource {
  Future<InvoicePage> list({
    String? search,
    InvoiceStatus? status,
    InvoicePaymentStatus? paymentStatus,
    String? customerId,
    String? orderId,
    int limit,
    int offset,
  });

  Future<Invoice> get(String invoiceId);

  /// `POST /v1/invoices` — direct, or from an order; always a `DRAFT`.
  Future<Invoice> create(InvoiceDraft draft, {required String idempotencyKey});

  /// `POST /v1/invoices/:id/confirm` — the saga starts and answers `CONFIRMING`.
  ///
  /// The header is required by the contract: the same key replays the first
  /// answer instead of starting a second saga.
  Future<Invoice> confirm(
    String invoiceId, {
    bool overrideCredit,
    int? expectedVersion,
    required String idempotencyKey,
  });

  /// `POST /v1/invoices/:id/cancel` — the reversal and the restock.
  Future<Invoice> cancel(
    String invoiceId, {
    String? reason,
    int? expectedVersion,
    required String idempotencyKey,
  });
}

/// `GET/POST /v1/invoices` in the app's types.
///
/// The list sends only the filters design/03 names and omits the empty ones; the
/// gateway validates its query strictly. The create carries an
/// `Idempotency-Key`, and a manual line price only travels when the caller holds
/// `sales:override-price` — the server refuses it otherwise.
final class InvoicesRepository implements InvoicesSource {
  InvoicesRepository(this._dio);

  final Dio _dio;

  static Options _keyed(String idempotencyKey) => Options(
    headers: <String, Object?>{Idempotency.header: idempotencyKey},
    extra: <String, Object?>{Idempotency.extraKey: idempotencyKey},
  );

  @override
  Future<InvoicePage> list({
    String? search,
    InvoiceStatus? status,
    InvoicePaymentStatus? paymentStatus,
    String? customerId,
    String? orderId,
    int limit = 20,
    int offset = 0,
  }) async {
    final String trimmed = search?.trim() ?? '';
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/v1/invoices',
      queryParameters: <String, Object?>{
        'search': ?(trimmed.isEmpty ? null : trimmed),
        'status': ?status?.wireName,
        'paymentStatus': ?paymentStatus?.wireName,
        'customerId': ?customerId,
        'orderId': ?orderId,
        'limit': limit,
        'offset': offset,
      },
    );
    return InvoicePage.fromJson(_object(response, 'GET /v1/invoices'));
  }

  @override
  Future<Invoice> get(String invoiceId) async {
    final Response<dynamic> response = await _dio.get<dynamic>('/v1/invoices/$invoiceId');
    return _invoice(response, 'GET /v1/invoices/:id');
  }

  @override
  Future<Invoice> create(InvoiceDraft draft, {required String idempotencyKey}) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/invoices',
      data: draft.toJson(),
      options: _keyed(idempotencyKey),
    );
    return _invoice(response, 'POST /v1/invoices');
  }

  @override
  Future<Invoice> confirm(
    String invoiceId, {
    bool overrideCredit = false,
    int? expectedVersion,
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/invoices/$invoiceId/confirm',
      data: <String, Object?>{
        if (overrideCredit) 'overrideCredit': true,
        'expectedVersion': ?expectedVersion,
      },
      options: _keyed(idempotencyKey),
    );
    return _invoice(response, 'POST /v1/invoices/:id/confirm');
  }

  @override
  Future<Invoice> cancel(
    String invoiceId, {
    String? reason,
    int? expectedVersion,
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/invoices/$invoiceId/cancel',
      data: <String, Object?>{'reason': ?reason, 'expectedVersion': ?expectedVersion},
      options: _keyed(idempotencyKey),
    );
    return _invoice(response, 'POST /v1/invoices/:id/cancel');
  }

  Map<String, Object?> _object(Response<dynamic> response, String route) {
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw FormatException('$route must answer a JSON object');
    }
    return data;
  }

  Invoice _invoice(Response<dynamic> response, String route) {
    final Map<String, Object?> data = _object(response, route);
    final Object? invoice = data['invoice'];
    if (invoice is! Map<String, Object?>) {
      throw FormatException('$route must carry an invoice');
    }
    return Invoice.fromJson(invoice);
  }
}
