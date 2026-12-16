import 'dart:convert';
import 'dart:typed_data';

import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_staff/features/finance/data/accounts_repository.dart';
import 'package:bkdash_staff/features/finance/domain/account.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/finance_harness.dart';

/// Answers every request with one fixed body and keeps the request for the
/// route, body and idempotency checks.
final class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.answer);

  Object? Function(RequestOptions options) answer;
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final Object? body = answer(options);
    if (body is ResponseBody) return body;
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Dio _dio(_FakeAdapter adapter) {
  final Dio dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
  dio.httpClientAdapter = adapter;
  return dio;
}

void main() {
  group('AccountsRepository', () {
    test('create sends one key in the header and in the request extra', () async {
      final _FakeAdapter adapter = _FakeAdapter(
        (_) => <String, Object?>{'account': financeAccountBody()},
      );
      final AccountsRepository repository = AccountsRepository(_dio(adapter));
      final FinanceAccountCreateWrite write = FinanceAccountCreateWrite(
        code: 'CASH-SYP',
        name: 'Main cashbox',
        type: FinanceAccountType.cash,
        currency: 'SYP',
        openingDate: BusinessDate(2026, 1, 1),
        openingBalance: '1000.00',
        isDefault: true,
      );

      final FinanceAccount account = await repository.create(
        write,
        idempotencyKey: 'accounts-create-key',
      );

      expect(account.accountId, 'acc-1');
      final RequestOptions request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/v1/accounts');
      expect(request.data, write.toJson());
      expect(request.headers[Idempotency.header], 'accounts-create-key');
      expect(request.extra[Idempotency.extraKey], 'accounts-create-key');
    });
  });
}
