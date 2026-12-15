import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:dio/dio.dart';

import '../domain/bom.dart';

/// What the recipe screens need from the network.
abstract interface class BomsSource {
  Future<BomPage> list({String? itemId, BomStatus? status, int limit, int offset});

  Future<Bom> get(String bomId);

  /// `POST /v1/boms` — always a `DRAFT`.
  Future<Bom> create(BomWrite write, {required String idempotencyKey});

  /// `PATCH /v1/boms/:id` — a draft only.
  Future<Bom> update(String bomId, BomWrite write, {required String idempotencyKey});

  /// `POST /v1/boms/:id/activate` — archives the previous active recipe.
  Future<Bom> activate(String bomId, {required String idempotencyKey});
}

/// The `/v1/boms` routes in the app's types.
///
/// The pinned OpenAPI omits the `@Query` schema, so the parameter names come
/// from the gateway's own schema: `itemId`, `status`, `limit` and `offset`.
/// Every write carries an `Idempotency-Key`.
final class BomsRepository implements BomsSource {
  BomsRepository(this._dio);

  final Dio _dio;

  static Options _keyed(String idempotencyKey) => Options(
    headers: <String, Object?>{Idempotency.header: idempotencyKey},
    extra: <String, Object?>{Idempotency.extraKey: idempotencyKey},
  );

  @override
  Future<BomPage> list({String? itemId, BomStatus? status, int limit = 20, int offset = 0}) async {
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/v1/boms',
      queryParameters: <String, Object?>{
        'itemId': ?itemId,
        'status': ?status?.wireName,
        'limit': limit,
        'offset': offset,
      },
    );
    return BomPage.fromJson(_object(response, 'GET /v1/boms'));
  }

  @override
  Future<Bom> get(String bomId) async {
    final Response<dynamic> response = await _dio.get<dynamic>('/v1/boms/$bomId');
    return _bom(response, 'GET /v1/boms/:id');
  }

  @override
  Future<Bom> create(BomWrite write, {required String idempotencyKey}) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/boms',
      data: write.toCreateJson(),
      options: _keyed(idempotencyKey),
    );
    return _bom(response, 'POST /v1/boms');
  }

  @override
  Future<Bom> update(String bomId, BomWrite write, {required String idempotencyKey}) async {
    final Response<dynamic> response = await _dio.patch<dynamic>(
      '/v1/boms/$bomId',
      data: write.toUpdateJson(),
      options: _keyed(idempotencyKey),
    );
    return _bom(response, 'PATCH /v1/boms/:id');
  }

  @override
  Future<Bom> activate(String bomId, {required String idempotencyKey}) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/boms/$bomId/activate',
      options: _keyed(idempotencyKey),
    );
    return _bom(response, 'POST /v1/boms/:id/activate');
  }

  Map<String, Object?> _object(Response<dynamic> response, String route) {
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw FormatException('$route must answer a JSON object');
    }
    return data;
  }

  Bom _bom(Response<dynamic> response, String route) {
    final Object? bom = _object(response, route)['bom'];
    if (bom is! Map<String, Object?>) {
      throw FormatException('$route must carry a recipe');
    }
    return Bom.fromJson(bom);
  }
}
