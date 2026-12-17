import 'dart:convert';
import 'dart:typed_data';

import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_staff/features/finance/data/accounts_repository.dart';
import 'package:bkdash_staff/features/finance/data/expenses_repository.dart';
import 'package:bkdash_staff/features/finance/data/financial_reports_repository.dart';
import 'package:bkdash_staff/features/finance/data/rates_repository.dart';
import 'package:bkdash_staff/features/finance/data/transfers_repository.dart';
import 'package:bkdash_staff/features/finance/domain/account.dart';
import 'package:bkdash_staff/features/finance/domain/exchange_rate.dart';
import 'package:bkdash_staff/features/finance/domain/expense.dart';
import 'package:bkdash_staff/features/finance/domain/financial_report.dart';
import 'package:bkdash_staff/features/finance/domain/transfer.dart';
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

  group('ExpensesRepository', () {
    test('categories and list send only the filters that were set', () async {
      final _FakeAdapter adapter = _FakeAdapter((options) {
        if (options.path == '/v1/expense-categories') {
          return <String, Object?>{
            'categories': <Map<String, Object?>>[expenseCategoryBody()],
            'total': 1,
            'limit': 200,
            'offset': 0,
          };
        }
        return <String, Object?>{
          'expenses': <Map<String, Object?>>[expenseBody()],
          'total': 1,
          'limit': 10,
          'offset': 20,
        };
      });
      final ExpensesRepository repository = ExpensesRepository(_dio(adapter));

      final ExpenseCategoryPage categories = await repository.categories(limit: 200);
      expect(categories.categories.single.nameEn, 'Rent');
      final RequestOptions categoryRequest = adapter.requests[0];
      expect(categoryRequest.method, 'GET');
      expect(categoryRequest.path, '/v1/expense-categories');
      expect(categoryRequest.uri.queryParameters, <String, String>{'limit': '200', 'offset': '0'});

      final ExpensePage page = await repository.list(limit: 10, offset: 20);
      expect(page.expenses.single.expenseId, 'exp-1');
      expect(page.total, 1);
      final RequestOptions bareList = adapter.requests[1];
      expect(bareList.method, 'GET');
      expect(bareList.path, '/v1/expenses');
      expect(bareList.uri.queryParameters, <String, String>{'limit': '10', 'offset': '20'});

      await repository.list(
        categoryId: 'cat-1',
        accountId: 'acc-1',
        status: ExpenseStatus.voided,
        from: BusinessDate(2026, 5, 1),
        to: BusinessDate(2026, 5, 31),
        limit: 10,
        offset: 20,
      );
      final RequestOptions filteredList = adapter.requests[2];
      expect(filteredList.path, '/v1/expenses');
      expect(filteredList.uri.queryParameters, <String, String>{
        'categoryId': 'cat-1',
        'accountId': 'acc-1',
        'status': 'VOIDED',
        'from': '2026-05-01',
        'to': '2026-05-31',
        'limit': '10',
        'offset': '20',
      });

      await repository.categories(isActive: true, limit: 50, offset: 5);
      final RequestOptions activeCategories = adapter.requests[3];
      expect(activeCategories.uri.queryParameters, <String, String>{
        'isActive': 'true',
        'limit': '50',
        'offset': '5',
      });
    });

    test('create sends one key in the header and in the request extra', () async {
      final _FakeAdapter adapter = _FakeAdapter(
        (options) => options.method == 'POST'
            ? <String, Object?>{'expense': expenseBody(id: 'exp-new', docNo: 'EXP-NEW')}
            : <String, Object?>{'expense': expenseBody()},
      );
      final ExpensesRepository repository = ExpensesRepository(_dio(adapter));
      final ExpenseCreateWrite write = ExpenseCreateWrite(
        categoryId: 'cat-1',
        accountId: 'acc-1',
        description: ' Office rent ',
        amount: '12000.50',
        currency: 'SYP',
        expenseDate: BusinessDate(2026, 5, 10),
        payee: ' Landlord ',
        reference: ' ',
      );

      final Expense created = await repository.create(write, idempotencyKey: 'expense-key');
      expect(created.expenseId, 'exp-new');
      final RequestOptions createRequest = adapter.requests.single;
      expect(createRequest.method, 'POST');
      expect(createRequest.path, '/v1/expenses');
      expect(createRequest.data, <String, Object?>{
        'categoryId': 'cat-1',
        'accountId': 'acc-1',
        'description': 'Office rent',
        'amount': '12000.50',
        'currency': 'SYP',
        'fxRate': '1',
        'expenseDate': '2026-05-10',
        'payee': 'Landlord',
      });
      expect(createRequest.headers[Idempotency.header], 'expense-key');
      expect(createRequest.extra[Idempotency.extraKey], 'expense-key');

      final Expense read = await repository.get('exp-1');
      expect(read.expenseId, 'exp-1');
      final RequestOptions getRequest = adapter.requests.last;
      expect(getRequest.method, 'GET');
      expect(getRequest.path, '/v1/expenses/exp-1');
    });
  });

  group('TransfersRepository', () {
    test('list omits absent filters and sends the set ones with paging', () async {
      final _FakeAdapter adapter = _FakeAdapter(
        (options) => <String, Object?>{
          'transfers': <Map<String, Object?>>[transferBody()],
          'total': 1,
          'limit': 20,
          'offset': 0,
        },
      );
      final TransfersRepository repository = TransfersRepository(_dio(adapter));

      final TransferPage bare = await repository.list();
      expect(bare.transfers.single.transferId, 'trf-1');
      final RequestOptions bareRequest = adapter.requests[0];
      expect(bareRequest.method, 'GET');
      expect(bareRequest.path, '/v1/transfers');
      expect(bareRequest.uri.queryParameters, <String, String>{'limit': '20', 'offset': '0'});

      await repository.list(
        fromAccountId: 'acc-1',
        toAccountId: 'acc-2',
        status: TransferStatus.confirmed,
        from: BusinessDate(2026, 5, 1),
        to: BusinessDate(2026, 5, 10),
        limit: 10,
        offset: 20,
      );
      final RequestOptions filtered = adapter.requests[1];
      expect(filtered.path, '/v1/transfers');
      expect(filtered.uri.queryParameters, <String, String>{
        'fromAccountId': 'acc-1',
        'toAccountId': 'acc-2',
        'status': 'CONFIRMED',
        'from': '2026-05-01',
        'to': '2026-05-10',
        'limit': '10',
        'offset': '20',
      });
    });

    test('create sends one key and carries the deviation warning header', () async {
      final _FakeAdapter adapter = _FakeAdapter((options) {
        if (options.method == 'POST') {
          return ResponseBody.fromString(
            jsonEncode(<String, Object?>{
              'transfer': transferBody(id: 'trf-new', docNo: 'TRF-NEW'),
            }),
            201,
            headers: <String, List<String>>{
              Headers.contentTypeHeader: <String>[Headers.jsonContentType],
              'x-rate-deviation-warning': <String>['Rate differs from the official rate by 4.2%'],
            },
          );
        }
        return <String, Object?>{'transfer': transferBody()};
      });
      final TransfersRepository repository = TransfersRepository(_dio(adapter));
      final TransferCreateWrite write = TransferCreateWrite(
        fromAccountId: 'acc-1',
        toAccountId: 'acc-2',
        fromAmount: '125000.00',
        fxRate: ' 13125 ',
        transferDate: BusinessDate(2026, 5, 10),
        note: ' Monthly transfer ',
      );

      final TransferResult result = await repository.create(write, idempotencyKey: 'transfer-key');
      expect(result.transfer.transferId, 'trf-new');
      expect(result.deviationWarning, 'Rate differs from the official rate by 4.2%');
      final RequestOptions createRequest = adapter.requests.single;
      expect(createRequest.method, 'POST');
      expect(createRequest.path, '/v1/transfers');
      expect(createRequest.data, <String, Object?>{
        'fromAccountId': 'acc-1',
        'toAccountId': 'acc-2',
        'fromAmount': '125000.00',
        'fxRate': '13125',
        'transferDate': '2026-05-10',
        'note': 'Monthly transfer',
      });
      expect(createRequest.headers[Idempotency.header], 'transfer-key');
      expect(createRequest.extra[Idempotency.extraKey], 'transfer-key');

      final AccountTransfer read = await repository.get('trf-1');
      expect(read.transferId, 'trf-1');
      final RequestOptions getRequest = adapter.requests.last;
      expect(getRequest.method, 'GET');
      expect(getRequest.path, '/v1/transfers/trf-1');
    });

    test('create without the header has no warning', () async {
      final _FakeAdapter adapter = _FakeAdapter(
        (_) => <String, Object?>{'transfer': transferBody(id: 'trf-new')},
      );
      final TransfersRepository repository = TransfersRepository(_dio(adapter));

      final TransferResult result = await repository.create(
        TransferCreateWrite(
          fromAccountId: 'acc-1',
          toAccountId: 'acc-1',
          fromAmount: '10.00',
          transferDate: BusinessDate(2026, 5, 10),
        ),
        idempotencyKey: 'transfer-key',
      );
      expect(result.deviationWarning, isNull);
      expect(adapter.requests.single.data, <String, Object?>{
        'fromAccountId': 'acc-1',
        'toAccountId': 'acc-1',
        'fromAmount': '10.00',
        'transferDate': '2026-05-10',
      });
    });
  });

  group('RatesRepository', () {
    test('current reads the /current alias and parses the base and rates', () async {
      final _FakeAdapter adapter = _FakeAdapter(
        (_) => <String, Object?>{
          'baseCurrency': 'SYP',
          'rates': <Map<String, Object?>>[rateSnapshotBody()],
        },
      );
      final RatesRepository repository = RatesRepository(_dio(adapter));

      final CurrentRates current = await repository.current();

      expect(current.baseCurrency, 'SYP');
      expect(current.rateOf('USD'), '12500');
      expect(current.rateOf('SYP'), isNull);
      final RequestOptions request = adapter.requests.single;
      expect(request.method, 'GET');
      expect(request.path, '/v1/exchange-rates/current');
    });

    test('history sends the default limit and only the filters that were set', () async {
      final _FakeAdapter adapter = _FakeAdapter(
        (_) => <String, Object?>{
          'baseCurrency': 'SYP',
          'rates': <Map<String, Object?>>[rateHistoryBody()],
          'nextCursor': 'cursor-next',
        },
      );
      final RatesRepository repository = RatesRepository(_dio(adapter));

      final RateHistoryPage bare = await repository.history();
      expect(bare.rates.single.id, 'rate-1');
      expect(bare.nextCursor, 'cursor-next');
      final RequestOptions bareRequest = adapter.requests[0];
      expect(bareRequest.method, 'GET');
      expect(bareRequest.path, '/v1/exchange-rates/history');
      expect(bareRequest.uri.queryParameters, <String, String>{'limit': '50'});

      await repository.history(
        currency: 'USD',
        from: DateTime.utc(2026, 1, 1),
        to: DateTime.parse('2026-05-10T12:00:00+03:00'),
        limit: 10,
        cursor: 'cursor-abc',
      );
      final RequestOptions filtered = adapter.requests[1];
      expect(filtered.path, '/v1/exchange-rates/history');
      expect(filtered.uri.queryParameters, <String, String>{
        'currency': 'USD',
        'from': '2026-01-01T00:00:00.000Z',
        'to': '2026-05-10T09:00:00.000Z',
        'limit': '10',
        'cursor': 'cursor-abc',
      });
    });

    test('set sends one key and the exact contract body without a note', () async {
      final _FakeAdapter adapter = _FakeAdapter(
        (options) => ResponseBody.fromString(
          jsonEncode(<String, Object?>{'rate': rateSnapshotBody(rate: '13000.50')}),
          201,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        ),
      );
      final RatesRepository repository = RatesRepository(_dio(adapter));

      final ExchangeRateSnapshot created = await repository.set(
        RateWrite(
          currency: ' usd ',
          rate: ' 13000.50 ',
          effectiveAt: DateTime.parse('2026-05-10T12:00:00+03:00'),
        ),
        idempotencyKey: 'rate-key',
      );
      expect(created.currency, 'USD');
      expect(created.rate, '13000.50');
      final RequestOptions request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/v1/exchange-rates');
      expect(request.data, <String, Object?>{
        'currency': 'USD',
        'rate': '13000.50',
        'effectiveAt': '2026-05-10T09:00:00.000Z',
      });
      expect((request.data! as Map<String, Object?>).containsKey('note'), isFalse);
      expect(request.headers[Idempotency.header], 'rate-key');
      expect(request.extra[Idempotency.extraKey], 'rate-key');

      await repository.set(
        const RateWrite(currency: 'USD', rate: '13000'),
        idempotencyKey: 'rate-key-2',
      );
      final RequestOptions minimal = adapter.requests.last;
      expect(minimal.data, <String, Object?>{'currency': 'USD', 'rate': '13000'});
    });
  });

  group('FinancialReportsRepository', () {
    test('the four routes send only from and to and keep the server strings', () async {
      final _FakeAdapter adapter = _FakeAdapter(
        (options) => switch (options.path) {
          '/v1/reports/profit-loss' => profitLossReportBody(netProfit: '-5.25'),
          '/v1/reports/cash-flow' => cashFlowReportBody(),
          '/v1/reports/expenses' => categoryExpenseReportBody(totalBase: '200000.00'),
          '/v1/reports/tank-cost' => tankCostReportBody(),
          _ => throw StateError('unexpected route ${options.path}'),
        },
      );
      final FinancialReportsRepository repository = FinancialReportsRepository(_dio(adapter));
      final BusinessDate from = BusinessDate(2026, 5, 1);
      final BusinessDate to = BusinessDate(2026, 5, 10);

      final ProfitLossReport profitLoss = await repository.profitLoss(from: from, to: to);
      expect(profitLoss.revenue, '1250000.00');
      expect(profitLoss.netProfit, '-5.25');

      final CashFlowReport cashFlow = await repository.cashFlow(from: from, to: to);
      expect(cashFlow.accounts, hasLength(2));
      expect(cashFlow.accounts.first.currency, 'SYP');
      expect(cashFlow.netBase, '675000.00');

      final CategoryExpenseReport expenses = await repository.expenses(from: from, to: to);
      expect(expenses.rows.first.categoryId, 'cat-1');
      expect(expenses.totalBase, '200000.00');

      final TankCostReport tankCost = await repository.tankCost(from: from, to: to);
      expect(tankCost.rows.first.unitCostBase, '55000.000000');
      expect(tankCost.totals.totalBase, '1375000.00');

      expect(adapter.requests.map((RequestOptions request) => request.path), <String>[
        '/v1/reports/profit-loss',
        '/v1/reports/cash-flow',
        '/v1/reports/expenses',
        '/v1/reports/tank-cost',
      ]);
      for (final RequestOptions request in adapter.requests) {
        expect(request.method, 'GET');
        expect(request.uri.queryParameters, <String, String>{
          'from': '2026-05-01',
          'to': '2026-05-10',
        });
        expect(request.uri.queryParameters.containsKey('currency'), isFalse);
        expect(request.responseType, ResponseType.plain);
      }
    });

    test('a malformed body names the route and does not echo what was received', () async {
      const String body = '{"secret":"sentinel-value"';
      final _FakeAdapter adapter = _FakeAdapter(
        (_) => ResponseBody.fromString(
          body,
          200,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        ),
      );
      final FinancialReportsRepository repository = FinancialReportsRepository(_dio(adapter));

      Object? caught;
      try {
        await repository.profitLoss(from: BusinessDate(2026, 5, 1), to: BusinessDate(2026, 5, 10));
      } on Object catch (error) {
        caught = error;
      }

      expect(caught, isA<FormatException>());
      final FormatException failure = caught! as FormatException;
      expect(failure.message, 'GET /v1/reports/profit-loss did not answer valid JSON');
      expect(failure.message, isNot(contains('sentinel-value')));
    });

    test('a JSON body that is not an object is refused with the route name', () async {
      final _FakeAdapter adapter = _FakeAdapter(
        (_) => ResponseBody.fromString(
          '[]',
          200,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        ),
      );
      final FinancialReportsRepository repository = FinancialReportsRepository(_dio(adapter));

      await expectLater(
        repository.cashFlow(from: BusinessDate(2026, 5, 1), to: BusinessDate(2026, 5, 10)),
        throwsA(
          isA<FormatException>().having(
            (FormatException error) => error.message,
            'message',
            'GET /v1/reports/cash-flow must answer a JSON object',
          ),
        ),
      );
    });

    test('a contract break names the route and fails loudly', () async {
      final _FakeAdapter adapter = _FakeAdapter(
        (_) => cashFlowReportBody(
          accounts: <Map<String, Object?>>[cashFlowAccountBody()..remove('closingBalance')],
        ),
      );
      final FinancialReportsRepository repository = FinancialReportsRepository(_dio(adapter));

      await expectLater(
        repository.cashFlow(from: BusinessDate(2026, 5, 1), to: BusinessDate(2026, 5, 10)),
        throwsA(
          isA<FormatException>().having(
            (FormatException error) => error.message,
            'message',
            startsWith('GET /v1/reports/cash-flow: '),
          ),
        ),
      );
    });
  });
}
