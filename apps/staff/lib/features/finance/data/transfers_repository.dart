import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:dio/dio.dart';

import '../domain/transfer.dart';

/// What the transfer screens need from the network (S8.3).
abstract interface class TransfersSource {
  /// `GET /v1/transfers` — newest first, optionally filtered.
  Future<TransferPage> list({
    String? fromAccountId,
    String? toAccountId,
    TransferStatus? status,
    BusinessDate? from,
    BusinessDate? to,
    int limit,
    int offset,
  });

  /// `GET /v1/transfers/:transferId`.
  Future<AccountTransfer> get(String transferId);

  /// `POST /v1/transfers`.
  Future<TransferResult> create(TransferCreateWrite write, {required String idempotencyKey});
}

/// The transfer routes in the app's types.
///
/// Query parameters follow the gateway's strict Zod schema: an absent filter is
/// omitted rather than sent empty. Every create sends one `Idempotency-Key` in
/// both the header and `Options.extra`, and reads `X-Rate-Deviation-Warning`
/// from the response that belongs to that request.
final class TransfersRepository implements TransfersSource {
  TransfersRepository(this._dio);

  final Dio _dio;

  /// The gateway header design/07 names, lower-case as Dio stores it.
  static const String deviationHeader = 'x-rate-deviation-warning';

  static Options _keyed(String idempotencyKey) => Options(
    headers: <String, Object?>{Idempotency.header: idempotencyKey},
    extra: <String, Object?>{Idempotency.extraKey: idempotencyKey},
  );

  @override
  Future<TransferPage> list({
    String? fromAccountId,
    String? toAccountId,
    TransferStatus? status,
    BusinessDate? from,
    BusinessDate? to,
    int limit = 20,
    int offset = 0,
  }) async {
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/v1/transfers',
      queryParameters: <String, Object?>{
        'fromAccountId': ?fromAccountId,
        'toAccountId': ?toAccountId,
        'status': ?status?.wireName,
        'from': ?from?.iso8601,
        'to': ?to?.iso8601,
        'limit': limit,
        'offset': offset,
      },
    );
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw const FormatException('GET /v1/transfers must answer a JSON object');
    }
    return TransferPage.fromJson(data);
  }

  @override
  Future<AccountTransfer> get(String transferId) async {
    final Response<dynamic> response = await _dio.get<dynamic>('/v1/transfers/$transferId');
    return _transfer(response, 'GET /v1/transfers/:transferId');
  }

  @override
  Future<TransferResult> create(TransferCreateWrite write, {required String idempotencyKey}) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/transfers',
      data: write.toJson(),
      options: _keyed(idempotencyKey),
    );
    return TransferResult(
      transfer: _transfer(response, 'POST /v1/transfers'),
      deviationWarning: _warning(response),
    );
  }

  AccountTransfer _transfer(Response<dynamic> response, String route) {
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw FormatException('$route must answer a JSON object');
    }
    final Object? transfer = data['transfer'];
    if (transfer is! Map<String, Object?>) {
      throw FormatException('$route must carry a transfer');
    }
    return AccountTransfer.fromJson(transfer);
  }

  String? _warning(Response<dynamic> response) {
    final String? raw = response.headers.value(deviationHeader);
    return raw == null || raw.trim().isEmpty ? null : raw;
  }
}
