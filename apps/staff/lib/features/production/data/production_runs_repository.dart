import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:dio/dio.dart';

import '../domain/production_run.dart';

/// What the run screens need from the network.
abstract interface class ProductionRunsSource {
  Future<RunPage> list({
    RunStatus? status,
    RunInventoryStatus? inventoryStatus,
    String? equipmentId,
    BusinessDate? from,
    BusinessDate? to,
    int limit,
    int offset,
  });

  Future<ProductionRun> get(String runId);

  /// `POST /v1/production-runs` — always `PLANNED`.
  Future<ProductionRun> create(RunPlan plan, {required String idempotencyKey});

  /// `PATCH /v1/production-runs/:id` — the plan or the counted actuals.
  Future<ProductionRun> update(String runId, RunActuals actuals, {required String idempotencyKey});

  Future<ProductionRun> start(String runId, {required String idempotencyKey});

  Future<ProductionRun> complete(
    String runId,
    RunCompletion completion, {
    required String idempotencyKey,
  });

  Future<ProductionRun> cancel(String runId, {String? reason, required String idempotencyKey});

  /// Republish the stock effects of a `FAILED` completion.
  Future<ProductionRun> resend(String runId, {required String idempotencyKey});

  Future<ProductionRun> reverse(String runId, {String? reason, required String idempotencyKey});
}

/// The `/v1/production-runs` routes in the app's types.
///
/// The pinned OpenAPI omits the `@Query` schema, so the parameter names come
/// from the gateway's own schema: `status`, `inventoryStatus`, `equipmentId`,
/// `from`, `to`, `limit` and `offset`. Every write carries an
/// `Idempotency-Key`.
final class ProductionRunsRepository implements ProductionRunsSource {
  ProductionRunsRepository(this._dio);

  final Dio _dio;

  static Options _keyed(String idempotencyKey) => Options(
    headers: <String, Object?>{Idempotency.header: idempotencyKey},
    extra: <String, Object?>{Idempotency.extraKey: idempotencyKey},
  );

  @override
  Future<RunPage> list({
    RunStatus? status,
    RunInventoryStatus? inventoryStatus,
    String? equipmentId,
    BusinessDate? from,
    BusinessDate? to,
    int limit = 20,
    int offset = 0,
  }) async {
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/v1/production-runs',
      queryParameters: <String, Object?>{
        'status': ?status?.wireName,
        'inventoryStatus': ?inventoryStatus?.wireName,
        'equipmentId': ?equipmentId,
        'from': ?from?.iso8601,
        'to': ?to?.iso8601,
        'limit': limit,
        'offset': offset,
      },
    );
    return RunPage.fromJson(_object(response, 'GET /v1/production-runs'));
  }

  @override
  Future<ProductionRun> get(String runId) async {
    final Response<dynamic> response = await _dio.get<dynamic>('/v1/production-runs/$runId');
    return _run(response, 'GET /v1/production-runs/:id');
  }

  @override
  Future<ProductionRun> create(RunPlan plan, {required String idempotencyKey}) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/production-runs',
      data: plan.toJson(),
      options: _keyed(idempotencyKey),
    );
    return _run(response, 'POST /v1/production-runs');
  }

  @override
  Future<ProductionRun> update(
    String runId,
    RunActuals actuals, {
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.patch<dynamic>(
      '/v1/production-runs/$runId',
      data: actuals.toJson(),
      options: _keyed(idempotencyKey),
    );
    return _run(response, 'PATCH /v1/production-runs/:id');
  }

  @override
  Future<ProductionRun> start(String runId, {required String idempotencyKey}) async {
    return _post('/v1/production-runs/$runId/start', 'start', idempotencyKey);
  }

  @override
  Future<ProductionRun> complete(
    String runId,
    RunCompletion completion, {
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/production-runs/$runId/complete',
      data: completion.toJson(),
      options: _keyed(idempotencyKey),
    );
    return _run(response, 'POST /v1/production-runs/:id/complete');
  }

  @override
  Future<ProductionRun> cancel(
    String runId, {
    String? reason,
    required String idempotencyKey,
  }) async {
    return _post('/v1/production-runs/$runId/cancel', 'cancel', idempotencyKey, reason: reason);
  }

  @override
  Future<ProductionRun> resend(String runId, {required String idempotencyKey}) async {
    return _post('/v1/production-runs/$runId/resend', 'resend', idempotencyKey);
  }

  @override
  Future<ProductionRun> reverse(
    String runId, {
    String? reason,
    required String idempotencyKey,
  }) async {
    return _post('/v1/production-runs/$runId/reverse', 'reverse', idempotencyKey, reason: reason);
  }

  /// The three bodyless-or-optional-reason transitions share one shape.
  Future<ProductionRun> _post(
    String path,
    String route,
    String idempotencyKey, {
    String? reason,
  }) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      path,
      // The pinned OpenAPI omits the body for cancel/reverse, but the
      // gateway's schemas accept an optional reason (max 2,000).
      data: reason == null ? null : <String, Object?>{'reason': reason},
      options: _keyed(idempotencyKey),
    );
    return _run(response, 'POST $path ($route)');
  }

  Map<String, Object?> _object(Response<dynamic> response, String route) {
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw FormatException('$route must answer a JSON object');
    }
    return data;
  }

  ProductionRun _run(Response<dynamic> response, String route) {
    final Object? run = _object(response, route)['run'];
    if (run is! Map<String, Object?>) {
      throw FormatException('$route must carry a run');
    }
    return ProductionRun.fromJson(run);
  }
}
