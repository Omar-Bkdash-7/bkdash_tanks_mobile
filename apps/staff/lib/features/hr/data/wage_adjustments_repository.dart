import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:dio/dio.dart';

import '../domain/wage_adjustment.dart';

/// What the wage adjustment screens need from the network.
abstract interface class WageAdjustmentsSource {
  Future<WageAdjustmentPage> list({
    String? workerId,
    WageAdjustmentKind? kind,
    WageAdjustmentStatus? status,
    BusinessDate? from,
    BusinessDate? to,
    int limit,
    int offset,
  });

  Future<WageAdjustment> create(WageAdjustmentWrite write, {required String idempotencyKey});

  /// `POST /v1/wage-adjustments/:id/void`.
  Future<WageAdjustment> voidAdjustment(
    String adjustmentId, {
    required String reason,
    required String idempotencyKey,
  });
}

/// The wage adjustment routes in the app's types.
final class WageAdjustmentsRepository implements WageAdjustmentsSource {
  WageAdjustmentsRepository(this._dio);

  final Dio _dio;

  static Options _keyed(String idempotencyKey) => Options(
    headers: <String, Object?>{Idempotency.header: idempotencyKey},
    extra: <String, Object?>{Idempotency.extraKey: idempotencyKey},
  );

  @override
  Future<WageAdjustmentPage> list({
    String? workerId,
    WageAdjustmentKind? kind,
    WageAdjustmentStatus? status,
    BusinessDate? from,
    BusinessDate? to,
    int limit = 20,
    int offset = 0,
  }) async {
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/v1/wage-adjustments',
      queryParameters: <String, Object?>{
        'workerId': ?workerId,
        'kind': ?kind?.wireName,
        'status': ?status?.wireName,
        'from': ?from?.iso8601,
        'to': ?to?.iso8601,
        'limit': limit,
        'offset': offset,
      },
    );
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw const FormatException('GET /v1/wage-adjustments must answer a JSON object');
    }
    return WageAdjustmentPage.fromJson(data);
  }

  @override
  Future<WageAdjustment> create(WageAdjustmentWrite write, {required String idempotencyKey}) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/wage-adjustments',
      data: write.toJson(),
      options: _keyed(idempotencyKey),
    );
    return _adjustment(response, 'POST /v1/wage-adjustments');
  }

  @override
  Future<WageAdjustment> voidAdjustment(
    String adjustmentId, {
    required String reason,
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/wage-adjustments/$adjustmentId/void',
      data: <String, Object?>{'reason': reason},
      options: _keyed(idempotencyKey),
    );
    return _adjustment(response, 'POST /v1/wage-adjustments/:id/void');
  }

  WageAdjustment _adjustment(Response<dynamic> response, String route) {
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw FormatException('$route must answer a JSON object');
    }
    final Object? adjustment = data['adjustment'];
    if (adjustment is! Map<String, Object?>) {
      throw FormatException('$route must carry an adjustment');
    }
    return WageAdjustment.fromJson(adjustment);
  }
}
