import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:dio/dio.dart';

import '../domain/sales_return.dart';

/// What the return screens need from the network.
abstract interface class ReturnsSource {
  Future<ReturnPage> list({
    ReturnStatus? status,
    ReturnInventoryStatus? inventoryStatus,
    String? invoiceId,
    String? customerId,
    int limit,
    int offset,
  });

  Future<SalesReturn> get(String returnId);

  /// `POST /v1/returns` — credits the customer and restocks the `RESTOCK`
  /// lines; the answer is already confirmed.
  Future<SalesReturn> create(ReturnDraft draft, {required String idempotencyKey});

  /// `POST /v1/returns/:id/retry` — republishes the restock the inventory
  /// refused. The same key replays the first answer.
  Future<SalesReturn> retry(String returnId, {required String idempotencyKey});
}

/// `GET/POST /v1/returns` in the app's types.
///
/// The list sends only the filters design/03 names and omits the empty ones.
/// The overcome of a return over the invoiced quantity is the server's refusal
/// (`exceeds_sold_quantity`) and is shown as its localised message.
final class ReturnsRepository implements ReturnsSource {
  ReturnsRepository(this._dio);

  final Dio _dio;

  @override
  Future<ReturnPage> list({
    ReturnStatus? status,
    ReturnInventoryStatus? inventoryStatus,
    String? invoiceId,
    String? customerId,
    int limit = 20,
    int offset = 0,
  }) async {
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/v1/returns',
      queryParameters: <String, Object?>{
        'status': ?status?.wireName,
        'inventoryStatus': ?inventoryStatus?.wireName,
        'invoiceId': ?invoiceId,
        'customerId': ?customerId,
        'limit': limit,
        'offset': offset,
      },
    );
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw const FormatException('GET /v1/returns must answer a JSON object');
    }
    return ReturnPage.fromJson(data);
  }

  @override
  Future<SalesReturn> get(String returnId) async {
    final Response<dynamic> response = await _dio.get<dynamic>('/v1/returns/$returnId');
    return _salesReturn(response, 'GET /v1/returns/:id');
  }

  @override
  Future<SalesReturn> create(ReturnDraft draft, {required String idempotencyKey}) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/returns',
      data: draft.toJson(),
      options: _keyed(idempotencyKey),
    );
    return _salesReturn(response, 'POST /v1/returns');
  }

  @override
  Future<SalesReturn> retry(String returnId, {required String idempotencyKey}) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/returns/$returnId/retry',
      options: _keyed(idempotencyKey),
    );
    return _salesReturn(response, 'POST /v1/returns/:id/retry');
  }

  static Options _keyed(String idempotencyKey) => Options(
    headers: <String, Object?>{Idempotency.header: idempotencyKey},
    extra: <String, Object?>{Idempotency.extraKey: idempotencyKey},
  );

  SalesReturn _salesReturn(Response<dynamic> response, String route) {
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw FormatException('$route must answer a JSON object');
    }
    final Object? salesReturn = data['salesReturn'];
    if (salesReturn is! Map<String, Object?>) {
      throw FormatException('$route must carry a salesReturn');
    }
    return SalesReturn.fromJson(salesReturn);
  }
}
