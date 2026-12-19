import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:dio/dio.dart';

import '../domain/stock_adjustment.dart';

/// The stocktake documents of design/04.
abstract interface class AdjustmentsSource {
  Future<AdjustmentPage> list({
    AdjustmentStatus? status,
    AdjustmentType? type,
    int limit,
    int offset,
  });

  Future<StockAdjustment> get(String adjustmentId);

  Future<StockAdjustment> create(AdjustmentCreate draft, {required String idempotencyKey});

  /// `PATCH` with the version the draft was read at.
  Future<StockAdjustment> update(
    String adjustmentId,
    AdjustmentUpdate update, {
    required String idempotencyKey,
  });

  /// The irreversible step: the ledger is written in one saga.
  Future<StockAdjustment> confirm(String adjustmentId, {required String idempotencyKey});

  Future<StockAdjustment> cancel(
    String adjustmentId, {
    required String reason,
    required String idempotencyKey,
  });
}

/// `POST/GET/PATCH /v1/stock-adjustments` in the app's types.
///
/// Every write carries an `Idempotency-Key`: a timed-out confirm may already
/// have applied the count, so its retry must be the same intent.
///
/// The list takes the filters of the gateway's `listQuerySchema`
/// (`apps/gateway/src/inventory/stock-adjustments.controller.ts`): `type`,
/// `status`, `limit`, `offset`. The schema is `.strict()`, so no other name may
/// be sent. The pinned OpenAPI does not document these parameters; the backend
/// source does.
final class AdjustmentsRepository implements AdjustmentsSource {
  AdjustmentsRepository(this._dio);

  final Dio _dio;

  static Options _keyed(String idempotencyKey) => Options(
    headers: <String, Object?>{Idempotency.header: idempotencyKey},
    extra: <String, Object?>{Idempotency.extraKey: idempotencyKey},
  );

  @override
  Future<AdjustmentPage> list({
    AdjustmentStatus? status,
    AdjustmentType? type,
    int limit = 20,
    int offset = 0,
  }) async {
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/v1/stock-adjustments',
      queryParameters: <String, Object?>{
        'status': ?status?.wireName,
        'type': ?type?.wireName,
        'limit': limit,
        'offset': offset,
      },
    );
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw const FormatException('GET /v1/stock-adjustments must answer a JSON object');
    }
    return AdjustmentPage.fromJson(data);
  }

  @override
  Future<StockAdjustment> get(String adjustmentId) async {
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/v1/stock-adjustments/$adjustmentId',
    );
    return _adjustmentOf(response, 'GET /v1/stock-adjustments/:id');
  }

  @override
  Future<StockAdjustment> create(AdjustmentCreate draft, {required String idempotencyKey}) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/stock-adjustments',
      data: draft.toJson(),
      options: _keyed(idempotencyKey),
    );
    return _adjustmentOf(response, 'POST /v1/stock-adjustments');
  }

  @override
  Future<StockAdjustment> update(
    String adjustmentId,
    AdjustmentUpdate update, {
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.patch<dynamic>(
      '/v1/stock-adjustments/$adjustmentId',
      data: update.toJson(),
      options: _keyed(idempotencyKey),
    );
    return _adjustmentOf(response, 'PATCH /v1/stock-adjustments/:id');
  }

  @override
  Future<StockAdjustment> confirm(String adjustmentId, {required String idempotencyKey}) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/stock-adjustments/$adjustmentId/confirm',
      // The contract documents no request body, but the gateway pipes the
      // body through a strict object schema and Express 5 leaves it undefined
      // when none is sent (`body_validation`). An empty JSON object is valid
      // for the all-optional schema.
      data: const <String, Object?>{},
      options: _keyed(idempotencyKey),
    );
    return _adjustmentOf(response, 'POST /v1/stock-adjustments/:id/confirm');
  }

  @override
  Future<StockAdjustment> cancel(
    String adjustmentId, {
    required String reason,
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/stock-adjustments/$adjustmentId/cancel',
      data: <String, Object?>{'reason': reason},
      options: _keyed(idempotencyKey),
    );
    return _adjustmentOf(response, 'POST /v1/stock-adjustments/:id/cancel');
  }

  StockAdjustment _adjustmentOf(Response<dynamic> response, String route) {
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw FormatException('$route must answer a JSON object');
    }
    final Object? adjustment = data['adjustment'];
    if (adjustment is! Map<String, Object?>) {
      throw FormatException('$route must carry an adjustment');
    }
    return StockAdjustment.fromJson(adjustment);
  }
}
