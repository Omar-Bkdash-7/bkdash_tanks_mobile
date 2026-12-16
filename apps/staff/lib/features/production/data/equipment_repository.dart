import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:dio/dio.dart';

import '../domain/equipment.dart';

/// What the equipment screens need from the network; a test supplies its own.
abstract interface class EquipmentSource {
  Future<EquipmentPage> list({
    String? search,
    EquipmentType? type,
    bool includeRetired,
    int limit,
    int offset,
  });

  Future<Equipment> get(String equipmentId);

  Future<Equipment> create(EquipmentWrite write, {required String idempotencyKey});

  Future<Equipment> update(
    String equipmentId,
    EquipmentWrite write, {
    required String idempotencyKey,
  });
}

/// The `/v1/equipment` routes in the app's types.
///
/// The pinned OpenAPI omits the `@Query` schema, so the parameter names come
/// from the gateway's own schema: `search`, `type`, `includeRetired`, `limit`
/// and `offset`. Every write carries an `Idempotency-Key`.
final class EquipmentRepository implements EquipmentSource {
  EquipmentRepository(this._dio);

  final Dio _dio;

  static Options _keyed(String idempotencyKey) => Options(
    headers: <String, Object?>{Idempotency.header: idempotencyKey},
    extra: <String, Object?>{Idempotency.extraKey: idempotencyKey},
  );

  @override
  Future<EquipmentPage> list({
    String? search,
    EquipmentType? type,
    bool includeRetired = false,
    int limit = 20,
    int offset = 0,
  }) async {
    final String trimmed = search?.trim() ?? '';
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/v1/equipment',
      queryParameters: <String, Object?>{
        if (trimmed.isNotEmpty) 'search': trimmed,
        if (type != null) 'type': type.wireName,
        if (includeRetired) 'includeRetired': true,
        'limit': limit,
        'offset': offset,
      },
    );
    return EquipmentPage.fromJson(_object(response, 'GET /v1/equipment'));
  }

  @override
  Future<Equipment> get(String equipmentId) async {
    final Response<dynamic> response = await _dio.get<dynamic>('/v1/equipment/$equipmentId');
    return _equipment(response, 'GET /v1/equipment/:id');
  }

  @override
  Future<Equipment> create(EquipmentWrite write, {required String idempotencyKey}) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/equipment',
      data: write.toJson(includeNulls: false),
      options: _keyed(idempotencyKey),
    );
    return _equipment(response, 'POST /v1/equipment');
  }

  @override
  Future<Equipment> update(
    String equipmentId,
    EquipmentWrite write, {
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.patch<dynamic>(
      '/v1/equipment/$equipmentId',
      data: write.toJson(includeNulls: true),
      options: _keyed(idempotencyKey),
    );
    return _equipment(response, 'PATCH /v1/equipment/:id');
  }

  Map<String, Object?> _object(Response<dynamic> response, String route) {
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw FormatException('$route must answer a JSON object');
    }
    return data;
  }

  Equipment _equipment(Response<dynamic> response, String route) {
    final Object? equipment = _object(response, route)['equipment'];
    if (equipment is! Map<String, Object?>) {
      throw FormatException('$route must carry equipment');
    }
    return Equipment.fromJson(equipment);
  }
}
