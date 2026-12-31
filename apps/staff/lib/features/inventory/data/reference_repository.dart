import 'dart:convert';
import 'dart:typed_data';

import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:dio/dio.dart';

import '../domain/item_image.dart';
import '../domain/item_write.dart';

/// The cached reference lists of the inventory forms: categories and units.
///
/// Both live behind `inventory:read` and change rarely, so the app reads them
/// once per session and reuses them for every picker.
abstract interface class ReferenceSource {
  Future<CategoryPage> categories({bool includeInactive, int limit});

  Future<ItemCategory> createCategory(CategoryWrite write, {required String idempotencyKey});

  /// `PATCH /v1/categories/:id`: absent fields stay, null clears.
  Future<ItemCategory> updateCategory(
    String categoryId,
    CategoryUpdate write, {
    required String idempotencyKey,
  });

  /// `DELETE /v1/categories/:id`: refused with `category_in_use` while items
  /// still reference it.
  Future<void> deleteCategory(String categoryId, {required String idempotencyKey});

  /// `POST /v1/categories/images`: stores the bytes and returns the key.
  Future<ItemImageUpload> uploadCategoryImage(
    Uint8List bytes,
    String contentType, {
    required String idempotencyKey,
  });

  Future<List<MeasurementUnit>> units();

  /// `POST /v1/units`: adds a unit with its item-type availability.
  Future<MeasurementUnit> createUnit(UnitWrite write, {required String idempotencyKey});

  /// `PATCH /v1/units/:code`: edits the name, kind and item types. The code
  /// stays because items reference it.
  Future<MeasurementUnit> updateUnit(
    String code,
    UnitUpdate write, {
    required String idempotencyKey,
  });
}

/// `GET /v1/categories` and `GET /v1/units` in the app's types.
final class ReferenceRepository implements ReferenceSource {
  ReferenceRepository(this._dio);

  final Dio _dio;

  static Options _keyed(String idempotencyKey) => Options(
    headers: <String, Object?>{Idempotency.header: idempotencyKey},
    extra: <String, Object?>{Idempotency.extraKey: idempotencyKey},
  );

  @override
  Future<CategoryPage> categories({bool includeInactive = false, int limit = 100}) async {
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/v1/categories',
      queryParameters: <String, Object?>{
        'includeInactive': includeInactive ? 'true' : 'false',
        'limit': limit,
        'offset': 0,
      },
    );
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw const FormatException('GET /v1/categories must answer a JSON object');
    }
    return CategoryPage.fromJson(data);
  }

  @override
  Future<ItemCategory> createCategory(CategoryWrite write, {required String idempotencyKey}) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/categories',
      data: write.toJson(),
      options: _keyed(idempotencyKey),
    );
    return _categoryOf(response.data, 'POST /v1/categories');
  }

  @override
  Future<ItemCategory> updateCategory(
    String categoryId,
    CategoryUpdate write, {
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.patch<dynamic>(
      '/v1/categories/$categoryId',
      data: write.toJson(),
      options: _keyed(idempotencyKey),
    );
    return _categoryOf(response.data, 'PATCH /v1/categories/:id');
  }

  @override
  Future<void> deleteCategory(String categoryId, {required String idempotencyKey}) async {
    await _dio.delete<dynamic>('/v1/categories/$categoryId', options: _keyed(idempotencyKey));
  }

  @override
  Future<ItemImageUpload> uploadCategoryImage(
    Uint8List bytes,
    String contentType, {
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/categories/images',
      data: <String, Object?>{'contentType': contentType, 'dataBase64': base64Encode(bytes)},
      options: _keyed(idempotencyKey),
    );
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw const FormatException('POST /v1/categories/images must answer a JSON object');
    }
    return ItemImageUpload.fromJson(data);
  }

  ItemCategory _categoryOf(Object? data, String route) {
    if (data is! Map<String, Object?> || data['category'] is! Map<String, Object?>) {
      throw FormatException('$route must carry a category');
    }
    return ItemCategory.fromJson(data['category']! as Map<String, Object?>);
  }

  @override
  Future<List<MeasurementUnit>> units() async {
    final Response<dynamic> response = await _dio.get<dynamic>('/v1/units');
    final Object? data = response.data;
    if (data is! Map<String, Object?> || data['units'] is! List<Object?>) {
      throw const FormatException('GET /v1/units must answer a units list');
    }
    return <MeasurementUnit>[
      for (final row in data['units']! as List<Object?>)
        if (row is Map<String, Object?>)
          MeasurementUnit.fromJson(row)
        else
          throw const FormatException('a unit row must be an object'),
    ];
  }

  @override
  Future<MeasurementUnit> createUnit(UnitWrite write, {required String idempotencyKey}) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/units',
      data: write.toJson(),
      options: _keyed(idempotencyKey),
    );
    return _unitOf(response.data, 'POST /v1/units');
  }

  @override
  Future<MeasurementUnit> updateUnit(
    String code,
    UnitUpdate write, {
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.patch<dynamic>(
      '/v1/units/${Uri.encodeComponent(code)}',
      data: write.toJson(),
      options: _keyed(idempotencyKey),
    );
    return _unitOf(response.data, 'PATCH /v1/units/:code');
  }

  MeasurementUnit _unitOf(Object? data, String route) {
    if (data is! Map<String, Object?> || data['unit'] is! Map<String, Object?>) {
      throw FormatException('$route must carry a unit');
    }
    return MeasurementUnit.fromJson(data['unit']! as Map<String, Object?>);
  }
}
