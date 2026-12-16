import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:dio/dio.dart';

import '../domain/fuel_log.dart';
import '../domain/production_run.dart';

/// What the fuel screens need from `/v1/fuel-usage`.
abstract interface class FuelSource {
  Future<FuelPage> list({
    String? equipmentId,
    String? runId,
    FuelStatus? status,
    RunInventoryStatus? inventoryStatus,
    BusinessDate? from,
    BusinessDate? to,
    int limit,
    int offset,
  });

  Future<FuelLog> get(String usageId);

  Future<FuelLog> create(FuelWrite write, {required String idempotencyKey});

  /// `POST /v1/fuel-usage/:id/void` with a reason; the same key is safe.
  Future<FuelLog> voidUsage(String usageId, {String? reason, required String idempotencyKey});
}

/// `/v1/fuel-usage` in the app's types; every write carries its own key.
final class FuelRepository implements FuelSource {
  FuelRepository(this._dio);

  final Dio _dio;

  static Options _keyed(String idempotencyKey) => Options(
    headers: <String, Object?>{Idempotency.header: idempotencyKey},
    extra: <String, Object?>{Idempotency.extraKey: idempotencyKey},
  );

  @override
  Future<FuelPage> list({
    String? equipmentId,
    String? runId,
    FuelStatus? status,
    RunInventoryStatus? inventoryStatus,
    BusinessDate? from,
    BusinessDate? to,
    int limit = 20,
    int offset = 0,
  }) async {
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/v1/fuel-usage',
      queryParameters: <String, Object?>{
        'equipmentId': ?equipmentId,
        'runId': ?runId,
        'status': ?status?.wireName,
        'inventoryStatus': ?inventoryStatus?.wireName,
        'from': ?from?.iso8601,
        'to': ?to?.iso8601,
        'limit': limit,
        'offset': offset,
      },
    );
    return FuelPage.fromJson(_object(response, 'GET /v1/fuel-usage'));
  }

  @override
  Future<FuelLog> get(String usageId) async {
    final Response<dynamic> response = await _dio.get<dynamic>('/v1/fuel-usage/$usageId');
    return _log(response, 'GET /v1/fuel-usage/:id');
  }

  @override
  Future<FuelLog> create(FuelWrite write, {required String idempotencyKey}) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/fuel-usage',
      data: write.toJson(),
      options: _keyed(idempotencyKey),
    );
    return _log(response, 'POST /v1/fuel-usage');
  }

  @override
  Future<FuelLog> voidUsage(
    String usageId, {
    String? reason,
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/fuel-usage/$usageId/void',
      data: reason == null ? null : <String, Object?>{'reason': reason},
      options: _keyed(idempotencyKey),
    );
    return _log(response, 'POST /v1/fuel-usage/:id/void');
  }

  Map<String, Object?> _object(Response<dynamic> response, String route) {
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw FormatException('$route must answer a JSON object');
    }
    return data;
  }

  FuelLog _log(Response<dynamic> response, String route) {
    final Object? log = _object(response, route)['log'];
    if (log is! Map<String, Object?>) {
      throw FormatException('$route must carry a fuel record');
    }
    return FuelLog.fromJson(log);
  }
}
