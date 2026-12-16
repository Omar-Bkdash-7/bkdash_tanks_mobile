import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:dio/dio.dart';

import '../domain/account.dart';

/// What the finance account screens and pickers need from the network.
abstract interface class AccountsSource {
  Future<FinanceAccountPage> list({
    String? currency,
    FinanceAccountType? type,
    bool? isActive,
    int limit,
    int offset,
  });

  /// `POST /v1/accounts` — opens a cashbox or bank account.
  Future<FinanceAccount> create(FinanceAccountCreateWrite write, {required String idempotencyKey});
}

/// `GET /v1/accounts` and `POST /v1/accounts`.
final class AccountsRepository implements AccountsSource {
  AccountsRepository(this._dio);

  final Dio _dio;

  static Options _keyed(String idempotencyKey) => Options(
    headers: <String, Object?>{Idempotency.header: idempotencyKey},
    extra: <String, Object?>{Idempotency.extraKey: idempotencyKey},
  );

  @override
  Future<FinanceAccountPage> list({
    String? currency,
    FinanceAccountType? type,
    bool? isActive,
    int limit = 20,
    int offset = 0,
  }) async {
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/v1/accounts',
      queryParameters: <String, Object?>{
        'currency': ?currency,
        'type': ?type?.wireName,
        'isActive': ?isActive,
        'limit': limit,
        'offset': offset,
      },
    );
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw const FormatException('GET /v1/accounts must answer a JSON object');
    }
    return FinanceAccountPage.fromJson(data);
  }

  @override
  Future<FinanceAccount> create(
    FinanceAccountCreateWrite write, {
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/accounts',
      data: write.toJson(),
      options: _keyed(idempotencyKey),
    );
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw const FormatException('POST /v1/accounts must answer a JSON object');
    }
    final Object? account = data['account'];
    if (account is! Map<String, Object?>) {
      throw const FormatException('POST /v1/accounts must carry an account');
    }
    return FinanceAccount.fromJson(account);
  }
}
