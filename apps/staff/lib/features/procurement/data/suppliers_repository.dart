import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:dio/dio.dart';

import '../domain/supplier.dart';
import '../domain/supplier_statement.dart';

/// What the supplier screens need from the network; a test supplies its own.
abstract interface class SuppliersSource {
  Future<SupplierPage> list({String? search, int limit, int offset});

  Future<Supplier> get(String supplierId);

  /// `POST /v1/suppliers` — the master data, active from the start.
  Future<Supplier> create(SupplierWrite write, {required String idempotencyKey});

  /// `PATCH /v1/suppliers/:id` — a present null clears an optional field.
  Future<Supplier> update(String supplierId, SupplierWrite write, {required String idempotencyKey});

  /// `POST /v1/suppliers/:id/deactivate` — idempotent on the server.
  Future<Supplier> deactivate(String supplierId, {required String idempotencyKey});

  /// `POST /v1/suppliers/:id/opening-balance` — one signed entry per currency.
  Future<SupplierStatementEntry> openingBalance(
    String supplierId,
    SupplierOpeningBalance write, {
    required String idempotencyKey,
  });

  /// `GET /v1/suppliers/:id/statement` for one currency.
  Future<SupplierStatement> statement(String supplierId, {required String currency});
}

/// The supplier routes in the app's types.
///
/// The list sends the search and the paging only: the pinned contract lists no
/// query parameter on this route, so the app does not invent a filter the
/// gateway may reject. The statement sends only the currency the gateway's
/// schema names; the CSV is rendered in the app because that route has no
/// `format=CSV`. Every write carries an `Idempotency-Key`.
final class SuppliersRepository implements SuppliersSource {
  SuppliersRepository(this._dio);

  final Dio _dio;

  static Options _keyed(String idempotencyKey) => Options(
    headers: <String, Object?>{Idempotency.header: idempotencyKey},
    extra: <String, Object?>{Idempotency.extraKey: idempotencyKey},
  );

  @override
  Future<SupplierPage> list({String? search, int limit = 20, int offset = 0}) async {
    final String trimmed = search?.trim() ?? '';
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/v1/suppliers',
      queryParameters: <String, Object?>{
        'search': ?(trimmed.isEmpty ? null : trimmed),
        'limit': limit,
        'offset': offset,
      },
    );
    return SupplierPage.fromJson(_object(response, 'GET /v1/suppliers'));
  }

  @override
  Future<Supplier> get(String supplierId) async {
    final Response<dynamic> response = await _dio.get<dynamic>('/v1/suppliers/$supplierId');
    return _supplier(response, 'GET /v1/suppliers/:id');
  }

  @override
  Future<Supplier> create(SupplierWrite write, {required String idempotencyKey}) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/suppliers',
      data: write.toJson(includeNulls: false),
      options: _keyed(idempotencyKey),
    );
    return _supplier(response, 'POST /v1/suppliers');
  }

  @override
  Future<Supplier> update(
    String supplierId,
    SupplierWrite write, {
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.patch<dynamic>(
      '/v1/suppliers/$supplierId',
      data: write.toJson(includeNulls: true),
      options: _keyed(idempotencyKey),
    );
    return _supplier(response, 'PATCH /v1/suppliers/:id');
  }

  @override
  Future<Supplier> deactivate(String supplierId, {required String idempotencyKey}) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/suppliers/$supplierId/deactivate',
      options: _keyed(idempotencyKey),
    );
    return _supplier(response, 'POST /v1/suppliers/:id/deactivate');
  }

  @override
  Future<SupplierStatementEntry> openingBalance(
    String supplierId,
    SupplierOpeningBalance write, {
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/suppliers/$supplierId/opening-balance',
      data: write.toJson(),
      options: _keyed(idempotencyKey),
    );
    final Map<String, Object?> data = _object(response, 'POST /v1/suppliers/:id/opening-balance');
    final Object? entry = data['entry'];
    if (entry is! Map<String, Object?>) {
      throw const FormatException('the opening-balance answer must carry an entry');
    }
    return SupplierStatementEntry.fromJson(entry);
  }

  @override
  Future<SupplierStatement> statement(String supplierId, {required String currency}) async {
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/v1/suppliers/$supplierId/statement',
      queryParameters: <String, Object?>{'currency': currency},
    );
    return SupplierStatement.fromJson(_object(response, 'GET /v1/suppliers/:id/statement'));
  }

  Map<String, Object?> _object(Response<dynamic> response, String route) {
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw FormatException('$route must answer a JSON object');
    }
    return data;
  }

  Supplier _supplier(Response<dynamic> response, String route) {
    final Map<String, Object?> data = _object(response, route);
    final Object? supplier = data['supplier'];
    if (supplier is! Map<String, Object?>) {
      throw FormatException('$route must carry a supplier');
    }
    return Supplier.fromJson(supplier);
  }
}
