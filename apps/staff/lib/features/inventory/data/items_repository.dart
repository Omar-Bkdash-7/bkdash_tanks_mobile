import 'dart:convert';
import 'dart:typed_data';

import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:dio/dio.dart';

import '../domain/item.dart';
import '../domain/item_image.dart';
import '../domain/item_write.dart';

/// What the inventory screens need from `GET /v1/items` and its writes.
abstract interface class ItemsSource {
  Future<ItemPage> list({
    String? search,
    ItemType? type,
    String? categoryId,
    bool includeArchived,
    int limit,
    int offset,
  });

  Future<Item> create(ItemWrite write, {required String idempotencyKey});

  /// `PATCH /v1/items/:id`: only the fields that differ reach the wire.
  Future<Item> update(
    String itemId,
    ItemWrite write, {
    required ItemIdentity baseline,
    required String idempotencyKey,
  });

  Future<Item> archive(String itemId, {required String idempotencyKey});

  /// `POST /v1/items/images`: stores the bytes and returns the key to attach.
  Future<ItemImageUpload> uploadImage(
    Uint8List bytes,
    String contentType, {
    required String idempotencyKey,
  });
}

/// `GET/POST/PATCH /v1/items`, all under `inventory:read`/`inventory:adjust`.
///
/// The list omits an empty filter instead of sending `search=`: the gateway
/// validates its query strictly. Every write carries an `Idempotency-Key`, even
/// the archive the contract marks optional — one convention beats a list of
/// exceptions.
final class ItemsRepository implements ItemsSource {
  ItemsRepository(this._dio);

  final Dio _dio;

  /// The key travels on `Options.extra` for [IdempotencyInterceptor] and on the
  /// contract header for the wire.
  static Options _keyed(String idempotencyKey) => Options(
    headers: <String, Object?>{Idempotency.header: idempotencyKey},
    extra: <String, Object?>{Idempotency.extraKey: idempotencyKey},
  );

  @override
  Future<ItemPage> list({
    String? search,
    ItemType? type,
    String? categoryId,
    bool includeArchived = false,
    int limit = 20,
    int offset = 0,
  }) async {
    final String trimmed = search?.trim() ?? '';
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/v1/items',
      queryParameters: <String, Object?>{
        'search': ?(trimmed.isEmpty ? null : trimmed),
        'type': ?type?.wireName,
        'categoryId': ?categoryId,
        'includeArchived': includeArchived ? 'true' : 'false',
        'limit': limit,
        'offset': offset,
      },
    );
    return ItemPage.fromJson(_object(response.data, 'GET /v1/items'));
  }

  @override
  Future<Item> create(ItemWrite write, {required String idempotencyKey}) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/items',
      data: write.toCreateJson(),
      options: _keyed(idempotencyKey),
    );
    return _itemOf(response, 'POST /v1/items');
  }

  @override
  Future<Item> update(
    String itemId,
    ItemWrite write, {
    required ItemIdentity baseline,
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.patch<dynamic>(
      '/v1/items/$itemId',
      data: write.toPatchJson(baseline),
      options: _keyed(idempotencyKey),
    );
    return _itemOf(response, 'PATCH /v1/items/:id');
  }

  @override
  Future<Item> archive(String itemId, {required String idempotencyKey}) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/items/$itemId/archive',
      options: _keyed(idempotencyKey),
    );
    return _itemOf(response, 'POST /v1/items/:id/archive');
  }

  @override
  Future<ItemImageUpload> uploadImage(
    Uint8List bytes,
    String contentType, {
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/items/images',
      data: <String, Object?>{'contentType': contentType, 'dataBase64': base64Encode(bytes)},
      options: _keyed(idempotencyKey),
    );
    return ItemImageUpload.fromJson(_object(response.data, 'POST /v1/items/images'));
  }

  Item _itemOf(Response<dynamic> response, String route) {
    final Map<String, Object?> body = _object(response.data, route);
    final Object? item = body['item'];
    if (item is! Map<String, Object?>) {
      throw FormatException('$route must carry an item');
    }
    return Item.fromJson(item);
  }

  Map<String, Object?> _object(Object? data, String route) {
    if (data is! Map<String, Object?>) {
      throw FormatException('$route must answer a JSON object');
    }
    return data;
  }
}
