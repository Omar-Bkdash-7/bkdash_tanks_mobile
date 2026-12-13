import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_customer/features/statement/data/statement_repository.dart';
import 'package:bkdash_customer/features/statement/domain/statement.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'statement_fixture.dart';

void main() {
  final MoneyScale scale = MoneyScale(
    baseCurrency: 'SYP',
    baseDecimals: 2,
    secondaryCurrency: 'USD',
    secondaryDecimals: 2,
  );
  late MockDioAdapter adapter;

  StatementRepository repositoryFor(DioResponder responder) {
    adapter = MockDioAdapter(responder);
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.test'))..httpClientAdapter = adapter;
    return StatementRepository(BkdashApi(dio).me);
  }

  test('maps a 5,000-entry statement without touching the server balance', () async {
    final Map<String, Object?> body = statementJson(
      opening: '0.00',
      closing: '5000.00',
      entries: invoiceEntries(5000),
    );
    final StatementRepository repository = repositoryFor((_) => jsonResponse(body));

    final CustomerStatement statement = await repository.statement(
      const StatementQuery(currency: 'SYP'),
    );

    expect(statement.entries, hasLength(5000));
    expect(statement.entries.first.entryId, 'e-1');
    expect(statement.entries.last.entryId, 'e-5000');
    expect(statement.closing(scale).toApiString(), '5000.00');
    expect(adapter.requests.single.path, '/v1/me/statement');
    expect(adapter.requests.single.queryParameters, <String, Object?>{
      'format': 'JSON',
      'currency': 'SYP',
    });
  });

  test('passes the window and the format to the contract', () async {
    final Map<String, Object?> body = statementJson(
      currency: 'USD',
      closing: '0.00',
      entries: <Map<String, Object?>>[],
      format: 'CSV',
      csv: 'date,type,amount\n',
    );
    final StatementRepository repository = repositoryFor((_) => jsonResponse(body));

    final String csv = await repository.csv(
      const StatementQuery(currency: 'USD', from: '2026-01-01', to: '2026-01-31'),
    );

    expect(csv, 'date,type,amount\n');
    expect(adapter.requests.single.queryParameters, <String, Object?>{
      'currency': 'USD',
      'from': '2026-01-01',
      'to': '2026-01-31',
      'format': 'CSV',
    });
  });

  test('a CSV answer without a document is an error, not an empty share', () async {
    final StatementRepository repository = repositoryFor(
      (_) => jsonResponse(
        statementJson(closing: '0.00', entries: <Map<String, Object?>>[], format: 'CSV', csv: '  '),
      ),
    );

    await expectLater(repository.csv(const StatementQuery(currency: 'SYP')), throwsFormatException);
  });
}
