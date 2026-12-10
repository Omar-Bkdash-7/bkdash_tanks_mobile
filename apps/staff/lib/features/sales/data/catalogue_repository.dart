import 'package:dio/dio.dart';

import '../domain/catalogue_item.dart';

/// The item picker's catalogue source.
abstract interface class CatalogueSource {
  Future<CataloguePage> list({String? search, int limit, int offset});
}

/// `GET /v1/items`: the only catalogue route, and it requires `inventory:read`.
///
/// A sales-only account gets a 403 here; the order and invoice forms show the
/// picker as unavailable instead of pretending an empty catalogue is the truth.
final class CatalogueRepository implements CatalogueSource {
  CatalogueRepository(this._dio);

  final Dio _dio;

  @override
  Future<CataloguePage> list({String? search, int limit = 50, int offset = 0}) async {
    final String trimmed = search?.trim() ?? '';
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/v1/items',
      queryParameters: <String, Object?>{
        'search': ?(trimmed.isEmpty ? null : trimmed),
        'includeArchived': 'false',
        'limit': limit,
        'offset': offset,
      },
    );
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw const FormatException('GET /v1/items must answer a JSON object');
    }
    return CataloguePage.fromJson(data);
  }
}
