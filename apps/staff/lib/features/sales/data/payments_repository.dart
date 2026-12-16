import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:dio/dio.dart';

import '../domain/cash_sale.dart';
import '../domain/invoice.dart';
import '../domain/payment.dart';

/// What the payment screens need from the network.
abstract interface class PaymentsSource {
  /// `GET /v1/payments` — the receipt list, newest first.
  Future<PaymentPage> list({int limit, int offset});

  Future<Payment> get(String paymentId);

  /// `POST /v1/payments` — one receipt, auto-allocated or allocated by hand.
  Future<PaymentResult> create(PaymentDraft draft, {required String idempotencyKey});

  /// `POST /v1/payments/:id/void` — the reversing entry and the freed invoices.
  Future<PaymentResult> voidPayment(
    String paymentId, {
    String? reason,
    required String idempotencyKey,
  });

  /// `POST /v1/payments/cash-sale` — the invoice and its settlement together.
  Future<CashSaleResult> cashSale(CashSaleDraft draft, {required String idempotencyKey});
}

/// `GET/POST /v1/payments` in the app's types.
///
/// Every write carries an `Idempotency-Key`; the server replays the first
/// answer for a repeated key, so a retry after a timeout cannot double-post.
/// The two money writes also read `X-Rate-Deviation-Warning` from their own
/// answer, so the screen shows the warning that belongs to that request and
/// never a later one.
final class PaymentsRepository implements PaymentsSource {
  PaymentsRepository(this._dio);

  final Dio _dio;

  /// The gateway header design/05 names, lower-case as Dio stores it.
  static const String deviationHeader = 'x-rate-deviation-warning';

  /// A required write sends the key on `Options.extra` and the header; an
  /// optional one is exempt through [Idempotency.skipKey].
  static Options _keyed(String idempotencyKey, {bool required = true}) => required
      ? Options(
          headers: <String, Object?>{Idempotency.header: idempotencyKey},
          extra: <String, Object?>{Idempotency.extraKey: idempotencyKey},
        )
      : Options(extra: <String, Object?>{Idempotency.skipKey: true});

  @override
  Future<PaymentPage> list({int limit = 20, int offset = 0}) async {
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/v1/payments',
      queryParameters: <String, Object?>{'limit': limit, 'offset': offset},
    );
    return PaymentPage.fromJson(_object(response, 'GET /v1/payments'));
  }

  @override
  Future<Payment> get(String paymentId) async {
    final Response<dynamic> response = await _dio.get<dynamic>('/v1/payments/$paymentId');
    return _payment(response, 'GET /v1/payments/:id');
  }

  @override
  Future<PaymentResult> create(PaymentDraft draft, {required String idempotencyKey}) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/payments',
      data: draft.toJson(),
      options: _keyed(idempotencyKey),
    );
    return PaymentResult(
      payment: _payment(response, 'POST /v1/payments'),
      deviationWarning: _warning(response),
    );
  }

  @override
  Future<PaymentResult> voidPayment(
    String paymentId, {
    String? reason,
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/payments/$paymentId/void',
      data: <String, Object?>{'reason': ?reason},
      options: _keyed(idempotencyKey),
    );
    return PaymentResult(
      payment: _payment(response, 'POST /v1/payments/:id/void'),
      deviationWarning: _warning(response),
    );
  }

  @override
  Future<CashSaleResult> cashSale(CashSaleDraft draft, {required String idempotencyKey}) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/payments/cash-sale',
      data: draft.toJson(),
      options: _keyed(idempotencyKey),
    );
    final Map<String, Object?> data = _object(response, 'POST /v1/payments/cash-sale');
    final Object? invoice = data['invoice'];
    final Object? payment = data['payment'];
    if (invoice is! Map<String, Object?> || payment is! Map<String, Object?>) {
      throw const FormatException('a cash sale must answer an invoice and a payment');
    }
    return CashSaleResult(
      invoice: Invoice.fromJson(invoice),
      payment: Payment.fromJson(payment),
      deviationWarning: _warning(response),
    );
  }

  Map<String, Object?> _object(Response<dynamic> response, String route) {
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw FormatException('$route must answer a JSON object');
    }
    return data;
  }

  Payment _payment(Response<dynamic> response, String route) {
    final Object? payment = _object(response, route)['payment'];
    if (payment is! Map<String, Object?>) {
      throw FormatException('$route must carry a payment');
    }
    return Payment.fromJson(payment);
  }

  String? _warning(Response<dynamic> response) {
    final String? raw = response.headers.value(deviationHeader);
    return raw == null || raw.trim().isEmpty ? null : raw;
  }
}

/// The money rules the payment form shares with the server, kept in one place
/// so a screen cannot invent a different shape.
abstract final class PaymentRules {
  /// The contract's amount shape: a decimal string with at most six places.
  static final RegExp amount = RegExp(r'^\d{1,16}(\.\d{1,6})?$');

  /// The contract's rate shape: a positive decimal string.
  static final RegExp rate = RegExp(r'^\d{1,16}(\.\d{1,8})?$');

  /// Whether the two codes name the same currency; a same-currency receipt
  /// needs no rate and settles the tender amount exactly.
  static bool sameCurrency(String left, String right) =>
      left.trim().toUpperCase() == right.trim().toUpperCase();
}
