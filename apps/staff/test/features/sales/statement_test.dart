import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:bkdash_staff/app/bootstrap.dart';
import 'package:bkdash_staff/app/providers.dart';
import 'package:bkdash_staff/features/sales/application/customers_controller.dart';
import 'package:bkdash_staff/features/sales/application/statement_controller.dart';
import 'package:bkdash_staff/features/sales/data/customers_repository.dart';
import 'package:bkdash_staff/features/sales/domain/customer.dart';
import 'package:bkdash_staff/features/sales/domain/statement.dart';
import 'package:bkdash_staff/features/sales/presentation/customer_statement_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/staff_harness.dart';

/// The one row the tests work with: an invoice debit and a payment credit, so
/// the closing balance is crossed into the minus.
Map<String, Object?> statementBody({
  String currency = 'SYP',
  String opening = '100.00',
  String? closing,
  List<Map<String, Object?>>? entries,
  String? csv = 'date,type,amount\n2026-12-02,INVOICE,250.00\n',
}) => <String, Object?>{
  'customerId': 'c-1',
  'customerName': 'ACME Trading',
  'currency': currency,
  'openingBalance': opening,
  'entries':
      entries ??
      <Map<String, Object?>>[
        entryBody(entryId: 'e-1', type: 'INVOICE', amount: '250.00', sourceId: 'inv-1'),
        entryBody(entryId: 'e-2', type: 'PAYMENT', amount: '-400.00', sourceId: 'pay-1'),
      ],
  'closingBalance': closing ?? '-50.00',
  'csv': ?csv,
};

Map<String, Object?> entryBody({
  required String entryId,
  required String type,
  required String amount,
  String? sourceId,
  String date = '2026-12-02',
  String? note,
}) => <String, Object?>{
  'entryId': entryId,
  'entryType': type,
  'amount': amount,
  'fxRate': '1.000000',
  'baseAmount': amount,
  'sourceType': type == 'PAYMENT' ? 'PAYMENT' : 'INVOICE',
  'sourceId': sourceId,
  'reversalOfId': null,
  'businessDate': date,
  'occurredAt': '${date}T09:00:00.000Z',
  'note': note,
};

final class _FakeStatement implements CustomersSource {
  _FakeStatement({Map<String, Object?>? body}) : body = body ?? statementBody();

  Map<String, Object?> body;
  int calls = 0;
  String? lastCurrency;
  String? lastFrom;
  String? lastTo;
  StatementFormat? lastFormat;

  @override
  Future<Customer> create(CustomerWrite write, {required String idempotencyKey}) =>
      throw UnimplementedError('the statement tests never write a customer');

  @override
  Future<Customer> update(
    String customerId,
    CustomerWrite write, {
    required String idempotencyKey,
  }) => throw UnimplementedError('the statement tests never write a customer');

  @override
  Future<Customer> approve(
    String customerId, {
    required CustomerType type,
    String? priceListId,
    String locale = 'ar',
    required String idempotencyKey,
  }) => throw UnimplementedError('the statement tests never approve a customer');

  @override
  Future<CustomerMergeResult> merge(
    String customerId, {
    required String intoCustomerId,
    required String idempotencyKey,
  }) => throw UnimplementedError('the statement tests never merge a customer');

  @override
  Future<StatementEntry> openingBalance(
    String customerId,
    OpeningBalanceWrite write, {
    required String idempotencyKey,
  }) => throw UnimplementedError('the statement tests never write an opening balance');

  @override
  Future<CustomerStatement> statement(
    String customerId, {
    required String currency,
    String? from,
    String? to,
    StatementFormat format = StatementFormat.json,
  }) async {
    calls++;
    lastCurrency = currency;
    lastFrom = from;
    lastTo = to;
    lastFormat = format;
    return CustomerStatement.fromJson(<String, Object?>{
      ...body,
      'format': format.wireName,
      // A CSV read renders the document; the JSON window is the same.
      if (format == StatementFormat.csv) 'csv': body['csv'],
    });
  }

  @override
  Future<CustomerPage> list({
    String? search,
    CustomerStatus? status,
    CustomerType? type,
    String? priceListId,
    bool includeMerged = false,
    int limit = 20,
    int offset = 0,
  }) => throw UnimplementedError('the statement tests never read the list');

  @override
  Future<Customer> get(String customerId) =>
      throw UnimplementedError('the statement tests never read a customer');
}

MoneyScale _scale() => MoneyScale(
  baseCurrency: 'SYP',
  baseDecimals: 2,
  secondaryCurrency: 'USD',
  secondaryDecimals: 2,
);

/// Pumps the statement screen with its own router, so a tap on an entry can
/// land on the invoice route.
Future<void> _pump(
  WidgetTester tester,
  _FakeStatement source, {
  String initialLocation = '/sales/customers/c-1/statement',
  Locale locale = const Locale('en'),
  List<Override> overrides = const <Override>[],
  Clock? clock,
}) async {
  final AuthModule module = staffAuthModule(session: staffSession());
  addTearDown(module.dispose);
  await module.controller.restore();

  final GoRouter router = GoRouter(
    initialLocation: initialLocation,
    routes: <RouteBase>[
      GoRoute(
        path: '/sales/customers/:customerId/statement',
        builder: (context, state) => CustomerStatementScreen(
          customerId: state.pathParameters['customerId']!,
          initialCurrency: state.uri.queryParameters['currency'],
        ),
      ),
      GoRoute(
        path: '/sales/invoices/:invoiceId',
        builder: (context, state) =>
            Scaffold(body: Text('invoice ${state.pathParameters['invoiceId']}')),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        authModuleProvider.overrideWithValue(module),
        customersRepositoryProvider.overrideWithValue(source),
        systemConfigProvider.overrideWith((ref) async => staffTestConfig()),
        if (clock != null) clockProvider.overrideWithValue(clock),
        ...overrides,
      ],
      child: MaterialApp.router(
        theme: BkdTheme.light(brand: BkdBrand.staff),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('CustomerStatement running balance', () {
    test('each entry moves the balance and the last one is the closing balance', () {
      final CustomerStatement statement = CustomerStatement.fromJson(statementBody());
      final List<Money> running = statement.runningBalances(_scale());

      expect(running.map((Money money) => money.amount.toStringAsFixed(2)), <String>[
        '350.00',
        '-50.00',
      ]);
      expect(running.last.compareTo(statement.closing(_scale())), 0);
    });

    test('a window with no entries keeps the opening as the closing balance', () {
      final CustomerStatement statement = CustomerStatement.fromJson(
        statementBody(opening: '75.50', entries: const <Map<String, Object?>>[], closing: '75.50'),
      );

      expect(statement.runningBalances(_scale()), isEmpty);
      expect(statement.closing(_scale()).compareTo(statement.opening(_scale())), 0);
    });

    test('an unknown entry kind fails instead of showing a blank line', () {
      expect(
        () => CustomerStatement.fromJson(
          statementBody(
            entries: <Map<String, Object?>>[
              entryBody(entryId: 'x', type: 'REFUND', amount: '1.00'),
            ],
          ),
        ),
        throwsFormatException,
      );
    });
  });

  group('statement windows', () {
    test('last month closes both ends and the year opens one', () {
      final BusinessDate today = BusinessDate(2026, 12, 10);

      expect(statementWindow(StatementRangePreset.lastMonth, today), (
        from: '2026-11-01',
        to: '2026-11-30',
      ));
      expect(statementWindow(StatementRangePreset.thisYear, today), (from: '2026-01-01', to: null));
      expect(statementWindow(StatementRangePreset.allTime, today), (from: null, to: null));
    });

    test('30 days reaches back 29 days and stays open', () {
      expect(statementWindow(StatementRangePreset.lastThirtyDays, BusinessDate(2026, 12, 10)), (
        from: '2026-11-11',
        to: null,
      ));
    });

    test('last month in January crosses the year', () {
      expect(statementWindow(StatementRangePreset.lastMonth, BusinessDate(2026, 1, 5)), (
        from: '2025-12-01',
        to: '2025-12-31',
      ));
    });
  });

  group('CustomerStatementScreen', () {
    testWidgets('shows the opening, the entries and the closing balance', (tester) async {
      final _FakeStatement source = _FakeStatement();
      await _pump(tester, source);

      expect(find.text('Opening balance'), findsWidgets);
      expect(find.textContaining('100.00'), findsOneWidget);
      expect(find.text('Invoice'), findsOneWidget);
      expect(find.text('Payment'), findsOneWidget);
      // The closing balance and the balance after the last entry are the same
      // number, which is the vector the server promises.
      expect(find.textContaining('-50.00'), findsNWidgets(2));
      expect(source.lastCurrency, 'SYP');
    });

    testWidgets('the default period is this month from the server day', (tester) async {
      final _FakeStatement source = _FakeStatement();
      await _pump(tester, source, clock: FixedClock(DateTime.utc(2026, 12, 10, 8)));

      expect(source.lastFrom, '2026-12-01');
      expect(source.lastTo, isNull);
      expect(source.lastFormat, StatementFormat.json);
    });

    testWidgets('the range chips send their own window', (tester) async {
      final _FakeStatement source = _FakeStatement();
      await _pump(tester, source, clock: FixedClock(DateTime.utc(2026, 12, 10, 8)));

      await tester.tap(find.text('Last month'));
      await tester.pumpAndSettle();

      expect(source.lastFrom, '2026-11-01');
      expect(source.lastTo, '2026-11-30');
    });

    testWidgets('the currency switch asks for the secondary currency', (tester) async {
      final _FakeStatement source = _FakeStatement(body: statementBody(currency: 'USD'));
      await _pump(tester, source);

      await tester.tap(
        find.descendant(of: find.byType(BkdCurrencySwitch), matching: find.text('USD')),
      );
      await tester.pumpAndSettle();

      expect(source.lastCurrency, 'USD');
    });

    testWidgets('an invoice entry opens its invoice', (tester) async {
      final _FakeStatement source = _FakeStatement();
      await _pump(tester, source);

      final Finder entry = find.byKey(const Key('statement_entry_e-1'));
      await tester.ensureVisible(entry);
      await tester.pumpAndSettle();
      await tester.tap(entry);
      await tester.pumpAndSettle();

      expect(find.text('invoice inv-1'), findsOneWidget);
    });

    testWidgets('a payment entry has no document screen yet', (tester) async {
      final _FakeStatement source = _FakeStatement();
      await _pump(tester, source);

      final Finder payment = find.byKey(const Key('statement_entry_e-2'));
      await tester.ensureVisible(payment);
      await tester.pumpAndSettle();
      await tester.tap(payment);
      await tester.pumpAndSettle();

      expect(find.textContaining('invoice '), findsNothing);
    });

    testWidgets('an Arabic screen keeps the minus of a credit on the left', (tester) async {
      final _FakeStatement source = _FakeStatement();
      await _pump(tester, source, locale: const Locale('ar'));

      final Finder credit = find.textContaining('-400.00');
      expect(credit, findsOneWidget);
      final String text = tester.widget<Text>(credit).data!;
      // The formatter isolates the number, so the minus keeps its left place
      // inside an RTL line instead of flipping to the right.
      expect(text.indexOf('-') < text.indexOf('4'), isTrue);
      expect(Directionality.of(tester.element(credit)), TextDirection.rtl);
    });

    testWidgets('the share reads the CSV window and hands it on', (tester) async {
      final _FakeStatement source = _FakeStatement();
      String? shared;
      await _pump(
        tester,
        source,
        overrides: <Override>[
          statementShareProvider.overrideWithValue((csv) async => shared = csv),
        ],
      );

      await tester.tap(find.byKey(const Key('statement_share_csv')));
      await tester.pumpAndSettle();

      expect(source.lastFormat, StatementFormat.csv);
      expect(shared, startsWith('date,type,amount'));
      expect(find.text('The CSV is on the clipboard.'), findsOneWidget);
    });

    testWidgets('the PDF action opens the printed statement', (tester) async {
      final _FakeStatement source = _FakeStatement();
      await _pump(tester, source);

      await tester.tap(find.byKey(const Key('statement_share_pdf')));
      await tester.pumpAndSettle();

      expect(find.text('Account statement'), findsWidgets);
      expect(find.text('Share the PDF'), findsOneWidget);
    });

    testWidgets('an empty window says so', (tester) async {
      final _FakeStatement source = _FakeStatement(
        body: statementBody(
          opening: '0.00',
          entries: const <Map<String, Object?>>[],
          closing: '0.00',
        ),
      );
      await _pump(tester, source);

      expect(find.text('No entries in this period.'), findsOneWidget);
    });
  });
}
