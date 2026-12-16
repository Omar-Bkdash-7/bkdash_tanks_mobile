import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:dio/dio.dart';

import '../domain/payroll.dart';

/// What the payroll screens need from the network.
abstract interface class PayrollSource {
  Future<PayrollPeriodPage> list({PayrollStatus? status, int limit, int offset});

  Future<PayrollPeriodDetail> get(String periodId);

  Future<PayrollPeriod> create(PayrollCreateWrite write, {required String idempotencyKey});

  /// `POST /v1/payroll/:id/calculate` — DRAFT only.
  Future<PayrollCalculation> calculate(
    String periodId, {
    required Map<String, String> fxRates,
    required String idempotencyKey,
  });

  /// `POST /v1/payroll/:id/approve` — CALCULATED only.
  Future<PayrollPeriod> approve(String periodId, {required String idempotencyKey});

  /// `POST /v1/payroll/:id/cancel` — refused once any item is paid.
  Future<PayrollPeriod> cancel(
    String periodId, {
    required String reason,
    required String idempotencyKey,
  });

  /// `POST /v1/payroll/items/:itemId/pay` — one payment, one key.
  Future<PayrollPayment> payItem(
    String itemId,
    PayrollItemPayWrite write, {
    required String idempotencyKey,
  });
}

/// The payroll routes in the app's types.
final class PayrollRepository implements PayrollSource {
  PayrollRepository(this._dio);

  final Dio _dio;

  static Options _keyed(String idempotencyKey) => Options(
    headers: <String, Object?>{Idempotency.header: idempotencyKey},
    extra: <String, Object?>{Idempotency.extraKey: idempotencyKey},
  );

  @override
  Future<PayrollPeriodPage> list({PayrollStatus? status, int limit = 20, int offset = 0}) async {
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/v1/payroll',
      queryParameters: <String, Object?>{
        'status': ?status?.wireName,
        'limit': limit,
        'offset': offset,
      },
    );
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw const FormatException('GET /v1/payroll must answer a JSON object');
    }
    return PayrollPeriodPage.fromJson(data);
  }

  @override
  Future<PayrollPeriodDetail> get(String periodId) async {
    final Response<dynamic> response = await _dio.get<dynamic>('/v1/payroll/$periodId');
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw const FormatException('GET /v1/payroll/:id must answer a JSON object');
    }
    return PayrollPeriodDetail.fromJson(data);
  }

  @override
  Future<PayrollPeriod> create(PayrollCreateWrite write, {required String idempotencyKey}) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/payroll',
      data: write.toJson(),
      options: _keyed(idempotencyKey),
    );
    return _period(response, 'POST /v1/payroll');
  }

  @override
  Future<PayrollCalculation> calculate(
    String periodId, {
    required Map<String, String> fxRates,
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/payroll/$periodId/calculate',
      data: <String, Object?>{'fxRates': fxRates},
      options: _keyed(idempotencyKey),
    );
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw const FormatException('POST /v1/payroll/:id/calculate must answer a JSON object');
    }
    final Object? period = data['period'];
    final Object? items = data['items'];
    final Object? totalNetBase = data['totalNetBase'];
    if (period is! Map<String, Object?> || items is! int || totalNetBase is! String) {
      throw const FormatException(
        'POST /v1/payroll/:id/calculate must carry period, items and totalNetBase',
      );
    }
    return PayrollCalculation(
      period: PayrollPeriod.fromJson(period),
      itemCount: items,
      totalNetBase: totalNetBase,
    );
  }

  @override
  Future<PayrollPeriod> approve(String periodId, {required String idempotencyKey}) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/payroll/$periodId/approve',
      options: _keyed(idempotencyKey),
    );
    return _period(response, 'POST /v1/payroll/:id/approve');
  }

  @override
  Future<PayrollPeriod> cancel(
    String periodId, {
    required String reason,
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/payroll/$periodId/cancel',
      data: <String, Object?>{'reason': reason},
      options: _keyed(idempotencyKey),
    );
    return _period(response, 'POST /v1/payroll/:id/cancel');
  }

  @override
  Future<PayrollPayment> payItem(
    String itemId,
    PayrollItemPayWrite write, {
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/payroll/items/$itemId/pay',
      data: write.toJson(),
      options: _keyed(idempotencyKey),
    );
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw const FormatException('POST /v1/payroll/items/:id/pay must answer a JSON object');
    }
    return PayrollPayment.fromJson(data);
  }

  PayrollPeriod _period(Response<dynamic> response, String route) {
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw FormatException('$route must answer a JSON object');
    }
    final Object? period = data['period'];
    if (period is! Map<String, Object?>) {
      throw FormatException('$route must carry a period');
    }
    return PayrollPeriod.fromJson(period);
  }
}
