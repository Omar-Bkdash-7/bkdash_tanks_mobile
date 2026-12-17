import 'dart:io';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:bkdash_staff/app/providers.dart';
import 'package:bkdash_staff/app/routes.dart';
import 'package:bkdash_staff/features/finance/application/financial_reports_controller.dart';
import 'package:bkdash_staff/features/finance/domain/financial_report.dart';
import 'package:bkdash_staff/features/finance/presentation/financial_report_chart.dart';
import 'package:bkdash_staff/features/finance/presentation/financial_report_csv.dart';
import 'package:bkdash_staff/features/finance/presentation/financial_report_frame.dart';
import 'package:bkdash_staff/features/finance/presentation/financial_report_line.dart';
import 'package:bkdash_staff/features/finance/presentation/financial_report_share_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/finance_harness.dart';

const String _asOfStamp = '10/05/2026 09:00';

FinancialReportPeriod _period(
  int fromYear,
  int fromMonth,
  int fromDay,
  int toYear,
  int toMonth,
  int toDay,
) {
  return FinancialReportPeriod(
    from: BusinessDate(fromYear, fromMonth, fromDay),
    to: BusinessDate(toYear, toMonth, toDay),
  );
}

String _textOf(WidgetTester tester, Finder finder) {
  final Iterable<Text> texts = tester.widgetList<Text>(
    find.descendant(of: finder, matching: find.byType(Text)),
  );
  return stripBidiMarks(
    texts.map((Text text) => text.data ?? text.textSpan?.toPlainText() ?? '').join('\n'),
  );
}

Future<void> _openReports(
  WidgetTester tester, {
  FakeFinancialReports? reports,
  List<String> permissions = const <String>['reports:read'],
  List<Override> overrides = const <Override>[],
  Locale locale = const Locale('en'),
  DateTime? now,
}) async {
  await pumpFinance(
    tester,
    location: '/more/finance/reports',
    reports: reports,
    permissions: permissions,
    overrides: overrides,
    locale: locale,
    now: now ?? DateTime(2026, 5, 10, 9),
  );
}

Future<void> _openTab(WidgetTester tester, String name) async {
  await tester.tap(find.byKey(Key('finance_report_tab_$name')));
  await tester.pumpAndSettle();
}

Future<void> _selectCurrency(WidgetTester tester, String code) async {
  await tester.tap(find.byKey(Key('finance_report_currency_$code')));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('S8.5 financial report domain', () {
    test('parses every report and keeps amounts as the server strings', () {
      final ProfitLossReport profitLoss = ProfitLossReport.fromJson(
        profitLossReportBody(revenue: '1250000.00', netProfit: '-5.25'),
      );
      expect(profitLoss.from, '2026-05-01');
      expect(profitLoss.to, '2026-05-10');
      expect(profitLoss.baseCurrency, 'SYP');
      expect(profitLoss.revenue, '1250000.00');
      expect(profitLoss.returns, '50000.00');
      expect(profitLoss.costOfGoodsSold, '700000.00');
      expect(profitLoss.grossProfit, '500000.00');
      expect(profitLoss.expenses, '120000.00');
      expect(profitLoss.wages, '80000.00');
      expect(profitLoss.netProfit, '-5.25');

      final CashFlowReport cashFlow = CashFlowReport.fromJson(
        cashFlowReportBody(
          accounts: <Map<String, Object?>>[
            cashFlowAccountBody(),
            cashFlowAccountBody(
              accountId: 'acc-2',
              code: 'BANK-USD',
              name: 'Bank in USD',
              type: 'BANK',
              currency: 'USD',
              net: '30.00',
              netBase: '375000.00',
            ),
          ],
        ),
      );
      expect(cashFlow.accounts, hasLength(2));
      expect(cashFlow.accounts.first.type, CashFlowAccountType.cash);
      expect(cashFlow.accounts.last.type, CashFlowAccountType.bank);
      expect(cashFlow.accounts.last.currency, 'USD');
      expect(cashFlow.accounts.last.net, '30.00');
      expect(cashFlow.accounts.last.netBase, '375000.00');
      expect(cashFlow.currencies, hasLength(2));
      expect(cashFlow.currencies.last.currency, 'USD');
      expect(cashFlow.netBase, '675000.00');

      final CategoryExpenseReport expenses = CategoryExpenseReport.fromJson(
        categoryExpenseReportBody(
          rows: <Map<String, Object?>>[
            categoryExpenseRowBody(categoryId: null),
            categoryExpenseRowBody(code: 'FUEL', name: 'Fuel', categoryId: 'cat-2'),
          ],
          totalBase: '200000.00',
        ),
      );
      expect(expenses.rows, hasLength(2));
      expect(expenses.rows.first.categoryId, isNull);
      expect(expenses.rows.last.categoryId, 'cat-2');
      expect(expenses.rows.first.amountBase, '120000.00');
      expect(expenses.totalBase, '200000.00');

      final TankCostReport tankCost = TankCostReport.fromJson(tankCostReportBody());
      expect(tankCost.rows, hasLength(2));
      expect(tankCost.rows.first.itemId, 'item-1');
      expect(tankCost.rows.first.goodUnits, '10.000');
      expect(tankCost.rows.first.unitCostBase, '55000.000000');
      expect(tankCost.totals.goodUnits, '25.000');
      expect(tankCost.totals.materialsBase, '1000000.00');
      expect(tankCost.totals.fuelBase, '250000.00');
      expect(tankCost.totals.wagesBase, '125000.00');
      expect(tankCost.totals.totalBase, '1375000.00');
    });

    test('fails loudly on contract breaks', () {
      expect(
        () => ProfitLossReport.fromJson(
          Map<String, Object?>.of(profitLossReportBody())..remove('netProfit'),
        ),
        throwsFormatException,
      );
      expect(
        () => ProfitLossReport.fromJson(profitLossReportBody(baseCurrency: 'syp')),
        throwsFormatException,
      );
      expect(
        () => ProfitLossReport.fromJson(profitLossReportBody(revenue: '')),
        throwsFormatException,
      );
      expect(
        () => CashFlowReport.fromJson(
          cashFlowReportBody(accounts: <Map<String, Object?>>[cashFlowAccountBody(type: 'LOAN')]),
        ),
        throwsFormatException,
      );
      expect(
        () => CashFlowReport.fromJson(
          cashFlowReportBody(
            accounts: <Map<String, Object?>>[cashFlowAccountBody()..remove('closingBalance')],
          ),
        ),
        throwsFormatException,
      );
      expect(
        () => CashFlowReport.fromJson(cashFlowReportBody(netBase: 'not an amount')),
        throwsFormatException,
      );
      expect(
        () => CategoryExpenseReport.fromJson(
          categoryExpenseReportBody(
            rows: <Map<String, Object?>>[categoryExpenseRowBody()..remove('categoryId')],
          ),
        ),
        throwsFormatException,
      );
      expect(
        () => CategoryExpenseReport.fromJson(
          categoryExpenseReportBody(
            rows: <Map<String, Object?>>[categoryExpenseRowBody()..['categoryId'] = 7],
          ),
        ),
        throwsFormatException,
      );
      expect(
        () => TankCostReport.fromJson(
          tankCostReportBody(
            totals: Map<String, Object?>.of(tankCostTotalsBody())..remove('totalBase'),
          ),
        ),
        throwsFormatException,
      );
      expect(
        () => TankCostReport.fromJson(
          tankCostReportBody(
            rows: <Map<String, Object?>>[tankCostRowBody()..remove('unitCostBase')],
          ),
        ),
        throwsFormatException,
      );
    });

    test('a unit cost is formatted at six decimals without rounding', () {
      expect(stripBidiMarks(formatReportUnitCost('55000.000000', 'SYP')), 'SYP 55,000.000000');
      expect(stripBidiMarks(formatReportUnitCost('12500.5', 'USD')), 'USD 12,500.500000');
      expect(formatReportUnitCost('', 'SYP'), '—');
      expect(formatReportUnitCost(null, 'SYP'), '—');
      expect(formatReportUnitCost('not-a-rate', 'SYP'), 'SYP not-a-rate');
      expect(formatReportUnitCost('-5', 'SYP'), 'SYP -5');
      expect(stripBidiMarks(Rate.parse('55000.000000').toString()), '55000.000000');
    });

    test('report naming and chart decimals handle malformed input safely', () {
      expect(
        reportFileName('profit-loss', '2026-05-01', '2026-05-10'),
        'profit-loss_2026-05-01_2026-05-10',
      );
      expect(reportFileName('cash-flow', '2026/05/01', 'a b'), 'cash-flow_2026-05-01_a-b');
      expect(reportDecimal(' 12.50 '), Decimal.parse('12.50'));
      expect(reportDecimal('-3.25'), Decimal.parse('-3.25'));
      expect(reportDecimal('not a number'), Decimal.zero);
      expect(reportDecimal(''), Decimal.zero);
    });

    test('the report routes are signed-in and safe deep-link targets', () {
      expect(AppRoutes.financeReports, '/more/finance/reports');
      expect(AppRoutes.signedInOnly, contains(AppRoutes.financeReports));
      expect(AppRoutes.intendedOnly, contains(AppRoutes.financeReports));
      expect(AppRoutes.intendedTarget(AppRoutes.financeReports), AppRoutes.financeReports);
      expect(AppRoutes.intendedTarget('/login'), isNull);
      expect(AppRoutes.intendedTarget('/more/finance/../login/..'), isNull);
    });
  });

  group('FinancialReportPeriod and controllers', () {
    test('presets cover this month, last month and this year', () {
      final DateTime now = DateTime(2026, 5, 10, 9);
      expect(FinancialReportPreset.thisMonth.periodFor(now), _period(2026, 5, 1, 2026, 5, 10));
      expect(FinancialReportPreset.lastMonth.periodFor(now), _period(2026, 4, 1, 2026, 4, 30));
      expect(FinancialReportPreset.thisYear.periodFor(now), _period(2026, 1, 1, 2026, 5, 10));
      expect(
        FinancialReportPreset.lastMonth.periodFor(DateTime(2026, 1, 15, 9)),
        _period(2025, 12, 1, 2025, 12, 31),
      );
      expect(
        FinancialReportPreset.lastMonth.periodFor(DateTime(2024, 3, 10, 9)),
        _period(2024, 2, 1, 2024, 2, 29),
      );
      expect(
        <String>[
          FinancialReportPreset.thisMonth.keyName,
          FinancialReportPreset.lastMonth.keyName,
          FinancialReportPreset.thisYear.keyName,
        ],
        <String>['thisMonth', 'lastMonth', 'thisYear'],
      );
    });

    test('the period defaults to this month and the currency defaults to all', () {
      final DateTime now = DateTime(2026, 5, 10, 9);
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[clockProvider.overrideWithValue(FixedClock(now))],
      );
      addTearDown(container.dispose);

      expect(container.read(financialReportPeriodProvider), _period(2026, 5, 1, 2026, 5, 10));
      expect(container.read(financialReportCurrencyProvider), isNull);

      container.read(financialReportPeriodProvider.notifier).set(_period(2026, 4, 1, 2026, 4, 30));
      expect(container.read(financialReportPeriodProvider), _period(2026, 4, 1, 2026, 4, 30));

      container.read(financialReportCurrencyProvider.notifier).set('USD');
      expect(container.read(financialReportCurrencyProvider), 'USD');
      container.read(financialReportCurrencyProvider.notifier).set(null);
      expect(container.read(financialReportCurrencyProvider), isNull);
    });

    test('the four report providers fetch by period and stamp asOf from the clock', () async {
      final FakeFinancialReports source = FakeFinancialReports();
      final DateTime now = DateTime(2026, 5, 10, 9);
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          financialReportsRepositoryProvider.overrideWithValue(source),
          clockProvider.overrideWithValue(FixedClock(now)),
        ],
      );
      addTearDown(container.dispose);
      final FinancialReportPeriod period = _period(2026, 4, 1, 2026, 4, 30);

      final FinancialReportResult<ProfitLossReport> profitLoss = await container.read(
        profitLossReportProvider(period).future,
      );
      final FinancialReportResult<CashFlowReport> cashFlow = await container.read(
        cashFlowReportProvider(period).future,
      );
      final FinancialReportResult<CategoryExpenseReport> expenses = await container.read(
        categoryExpenseReportProvider(period).future,
      );
      final FinancialReportResult<TankCostReport> tankCost = await container.read(
        tankCostReportProvider(period).future,
      );

      expect(profitLoss.report.netProfit, '300000.00');
      expect(cashFlow.report.netBase, '675000.00');
      expect(expenses.report.totalBase, '200000.00');
      expect(tankCost.report.totals.totalBase, '1375000.00');
      expect(
        <DateTime>[profitLoss.asOf, cashFlow.asOf, expenses.asOf, tankCost.asOf],
        <DateTime>[now.toUtc(), now.toUtc(), now.toUtc(), now.toUtc()],
      );
      expect(source.requests.map((request) => request.report), <String>[
        'profit-loss',
        'cash-flow',
        'expenses',
        'tank-cost',
      ]);
      for (final request in source.requests) {
        expect(request.from, period.from);
        expect(request.to, period.to);
      }
      expect(source.profitLossCalls, 1);
      expect(source.cashFlowCalls, 1);
      expect(source.expensesCalls, 1);
      expect(source.tankCostCalls, 1);
    });
  });

  group('Financial report CSV', () {
    test('each report writes its header, rows and totals with RFC quoting', () async {
      final AppLocalizations l10n = await AppLocalizations.delegate.load(const Locale('en'));

      final ProfitLossReport profitLoss = ProfitLossReport.fromJson(profitLossReportBody());
      final List<String> profitLines = profitLossCsv(l10n, profitLoss).split('\n');
      expect(profitLines.first, 'Metric,Amount');
      expect(profitLines, contains('Revenue,1250000.00'));
      expect(profitLines, contains('Cost of goods sold,700000.00'));
      expect(profitLines, contains('Net profit,300000.00'));

      final CashFlowReport cashFlow = CashFlowReport.fromJson(
        cashFlowReportBody(
          accounts: <Map<String, Object?>>[
            cashFlowAccountBody(code: 'CASH,1', name: 'Main "cash"'),
          ],
        ),
      );
      final String cashCsv = cashFlowCsv(l10n, cashFlow);
      expect(
        cashCsv,
        contains(
          'Code,Name,Currency,Opening balance,Inflow,Outflow,Net,Net (base currency),Closing balance',
        ),
      );
      expect(cashCsv, contains('"CASH,1","Main ""cash""",SYP'));
      expect(cashCsv, contains('Currency,Inflow,Outflow,Net'));
      expect(cashCsv.split('\n').last, contains('Net total (base currency),675000.00'));

      final CategoryExpenseReport expenses = CategoryExpenseReport.fromJson(
        categoryExpenseReportBody(),
      );
      final String expenseCsv = categoryExpenseCsv(l10n, expenses);
      expect(expenseCsv, contains('Code,Category,Amount (base currency)'));
      expect(expenseCsv, contains('RENT,Rent,120000.00'));
      expect(expenseCsv.split('\n').last, 'Total expenses,,200000.00');

      final TankCostReport tankCost = TankCostReport.fromJson(tankCostReportBody());
      final List<String> tankLines = tankCostCsv(l10n, tankCost).split('\n');
      expect(
        tankLines.first,
        'Produced item,Good units,Materials cost,Fuel cost,Wages cost,Total cost,Unit cost',
      );
      expect(
        tankLines,
        contains('item-1,10.000,400000.00,100000.00,50000.00,550000.00,55000.000000'),
      );
      expect(tankLines.last, 'Cost totals,25.000,1000000.00,250000.00,125000.00,1375000.00,');
    });
  });

  group('FinancialReportsScreen', () {
    testWidgets('shows backend totals, the period, the as-of stamp and chart semantics', (
      tester,
    ) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      final FakeFinancialReports source = FakeFinancialReports(
        profitLoss: profitLossReportBody(
          revenue: '987654.32',
          returns: '1000.00',
          costOfGoodsSold: '12345.67',
          grossProfit: '974308.65',
          expenses: '2000.01',
          wages: '500.00',
          netProfit: '971808.64',
        ),
      );
      await _openReports(tester, reports: source);

      expect(find.text('Financial reports'), findsOneWidget);
      expect(find.byKey(const Key('finance_report_tab_profitLoss')), findsOneWidget);
      expect(find.byKey(const Key('finance_report_tab_cashFlow')), findsOneWidget);
      expect(find.byKey(const Key('finance_report_tab_expenses')), findsOneWidget);
      expect(find.byKey(const Key('finance_report_tab_tankCost')), findsOneWidget);

      final String meta = _textOf(tester, find.byKey(const Key('finance_report_meta')));
      expect(meta, contains('Period'));
      expect(meta, contains('From 2026-05-01 to 2026-05-10'));
      expect(meta, contains('Currency'));
      expect(meta, contains('SYP'));
      expect(meta, contains('As of $_asOfStamp'));

      final String totals = _textOf(
        tester,
        find.byKey(const Key('finance_report_profitLoss_totals')),
      );
      expect(totals, contains('SYP 987,654.32'));
      expect(totals, contains('SYP 1,000.00'));
      expect(totals, contains('SYP 12,345.67'));
      expect(totals, contains('SYP 974,308.65'));
      expect(totals, contains('SYP 2,000.01'));
      expect(totals, contains('SYP 500.00'));
      expect(totals, contains('SYP 971,808.64'));

      expect(
        find.bySemanticsLabel(
          RegExp(
            r'^Profit and loss\. Revenue: 987654\.32, Cost of goods sold: 12345\.67, Expenses: 2000\.01$',
          ),
        ),
        findsOneWidget,
      );
      semantics.dispose();
      expect(source.profitLossCalls, 1);
      expect(source.requests.single.report, 'profit-loss');
      expect(source.requests.single.from, BusinessDate(2026, 5, 1));
      expect(source.requests.single.to, BusinessDate(2026, 5, 10));
    });

    testWidgets('cash-flow, expenses and tank-cost tabs fetch on first open', (tester) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      final FakeFinancialReports source = FakeFinancialReports();
      await _openReports(tester, reports: source);

      await _openTab(tester, 'cashFlow');
      expect(source.cashFlowCalls, 1);
      expect(source.requests.last.report, 'cash-flow');
      expect(find.byKey(const Key('finance_report_cashFlow_account_acc-1')), findsOneWidget);
      expect(find.byKey(const Key('finance_report_cashFlow_account_acc-2')), findsOneWidget);
      expect(find.byKey(const Key('finance_report_cashFlow_currencies')), findsOneWidget);
      final String cashTotals = _textOf(
        tester,
        find.byKey(const Key('finance_report_cashFlow_totals')),
      );
      expect(cashTotals, contains('SYP 675,000.00'));
      final String account = _textOf(
        tester,
        find.byKey(const Key('finance_report_cashFlow_account_acc-1')),
      );
      expect(account, contains('CASH-SYP · Main cashbox'));
      expect(account, contains('Cashbox · SYP'));
      expect(account, contains('Opening balance'));
      expect(account, contains('SYP 1,000,000.00'));
      expect(account, contains('SYP 500,000.00'));
      expect(account, contains('SYP 200,000.00'));
      expect(account, contains('SYP 300,000.00'));
      expect(account, contains('SYP 1,300,000.00'));
      expect(
        find.bySemanticsLabel(
          RegExp(r'^Cash flow by account\. CASH-SYP: 300000, BANK-USD: 375000$'),
        ),
        findsOneWidget,
      );
      semantics.dispose();

      await _openTab(tester, 'expenses');
      expect(source.expensesCalls, 1);
      expect(source.requests.last.report, 'expenses');
      expect(find.byKey(const Key('finance_report_expense_row_RENT')), findsOneWidget);
      expect(find.byKey(const Key('finance_report_expense_row_FUEL')), findsOneWidget);
      final String expenseTotals = _textOf(
        tester,
        find.byKey(const Key('finance_report_expenses_totals')),
      );
      expect(expenseTotals, contains('SYP 200,000.00'));
      final String rentRow = _textOf(
        tester,
        find.byKey(const Key('finance_report_expense_row_RENT')),
      );
      expect(rentRow, contains('Rent'));
      expect(rentRow, contains('RENT'));
      expect(rentRow, contains('SYP 120,000.00'));

      await _openTab(tester, 'tankCost');
      expect(source.tankCostCalls, 1);
      expect(source.requests.last.report, 'tank-cost');
      expect(find.byKey(const Key('finance_report_tank_row_item-1')), findsOneWidget);
      final String tankRow = _textOf(
        tester,
        find.byKey(const Key('finance_report_tank_row_item-1')),
      );
      expect(tankRow, contains('10.000'));
      expect(tankRow, contains('SYP 400,000.00'));
      expect(tankRow, contains('SYP 550,000.00'));
      expect(tankRow, contains('SYP 55,000.000000'));
      final String tankTotals = _textOf(
        tester,
        find.byKey(const Key('finance_report_tankCost_totals')),
      );
      expect(tankTotals, contains('25.000'));
      expect(tankTotals, contains('SYP 1,375,000.00'));
    });

    testWidgets('the currency selector filters cash flow without refetching', (tester) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      final FakeFinancialReports source = FakeFinancialReports();
      await _openReports(tester, reports: source);
      await _openTab(tester, 'cashFlow');
      expect(source.cashFlowCalls, 1);

      await _selectCurrency(tester, 'USD');

      expect(find.byKey(const Key('finance_report_cashFlow_account_acc-1')), findsNothing);
      expect(find.byKey(const Key('finance_report_cashFlow_account_acc-2')), findsOneWidget);
      expect(find.byKey(const Key('finance_report_baseOnly_note')), findsNothing);
      final String currenciesCard = _textOf(
        tester,
        find.byKey(const Key('finance_report_cashFlow_currencies')),
      );
      expect(currenciesCard, contains('USD'));
      expect(currenciesCard, isNot(contains('SYP 500,000.00')));
      final String cashTotals = _textOf(
        tester,
        find.byKey(const Key('finance_report_cashFlow_totals')),
      );
      expect(cashTotals, contains('SYP 675,000.00'));
      expect(
        find.bySemanticsLabel(RegExp(r'^Cash flow by account\. BANK-USD: 375000$')),
        findsOneWidget,
      );
      semantics.dispose();
      expect(source.cashFlowCalls, 1);
      expect(source.requests, hasLength(2));

      await _selectCurrency(tester, 'all');
      expect(find.byKey(const Key('finance_report_cashFlow_account_acc-1')), findsOneWidget);
      expect(source.cashFlowCalls, 1);
      expect(source.requests, hasLength(2));
    });

    testWidgets('base-only tabs note a non-base selection and never refetch', (tester) async {
      final FakeFinancialReports source = FakeFinancialReports();
      await _openReports(tester, reports: source);
      expect(source.profitLossCalls, 1);

      await _selectCurrency(tester, 'USD');
      expect(find.byKey(const Key('finance_report_baseOnly_note')), findsOneWidget);
      expect(
        _textOf(tester, find.byKey(const Key('finance_report_baseOnly_note'))),
        contains(
          'This report is only available in the base currency (SYP); amounts are shown in SYP.',
        ),
      );
      expect(source.profitLossCalls, 1);
      expect(source.requests, hasLength(1));

      await _openTab(tester, 'expenses');
      expect(find.byKey(const Key('finance_report_baseOnly_note')), findsOneWidget);
      await _openTab(tester, 'tankCost');
      expect(find.byKey(const Key('finance_report_baseOnly_note')), findsOneWidget);
      expect(source.profitLossCalls, 1);
      expect(source.expensesCalls, 1);
      expect(source.tankCostCalls, 1);

      await _selectCurrency(tester, 'SYP');
      expect(find.byKey(const Key('finance_report_baseOnly_note')), findsNothing);
      expect(source.tankCostCalls, 1);
    });

    testWidgets('presets change the window and reload the report', (tester) async {
      final FakeFinancialReports source = FakeFinancialReports();
      await _openReports(tester, reports: source);
      expect(source.profitLossCalls, 1);

      await tester.tap(find.byKey(const Key('finance_report_period_lastMonth')));
      await tester.pumpAndSettle();

      expect(source.profitLossCalls, 2);
      expect(source.requests.last.from, BusinessDate(2026, 4, 1));
      expect(source.requests.last.to, BusinessDate(2026, 4, 30));
      final String meta = _textOf(tester, find.byKey(const Key('finance_report_meta')));
      expect(meta, contains('From 2026-04-01 to 2026-04-30'));

      await tester.tap(find.byKey(const Key('finance_report_period_thisYear')));
      await tester.pumpAndSettle();
      expect(source.profitLossCalls, 3);
      expect(source.requests.last.from, BusinessDate(2026, 1, 1));
      expect(source.requests.last.to, BusinessDate(2026, 5, 10));

      await tester.tap(find.byKey(const Key('finance_report_period_thisMonth')));
      await tester.pumpAndSettle();
      expect(source.profitLossCalls, 4);
      expect(source.requests.last.from, BusinessDate(2026, 5, 1));
      expect(source.requests.last.to, BusinessDate(2026, 5, 10));
    });

    testWidgets('the range picker opens over the current period and cancel keeps it', (
      tester,
    ) async {
      final FakeFinancialReports source = FakeFinancialReports();
      await _openReports(tester, reports: source);

      await tester.tap(find.byKey(const Key('finance_report_range')));
      await tester.pumpAndSettle();
      expect(find.byType(DateRangePickerDialog), findsOneWidget);

      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();
      expect(find.byType(DateRangePickerDialog), findsNothing);
      expect(source.profitLossCalls, 1);
      expect(
        _textOf(tester, find.byKey(const Key('finance_report_meta'))),
        contains('From 2026-05-01 to 2026-05-10'),
      );
    });

    testWidgets('empty reports show their empty states and empty charts', (tester) async {
      final FakeFinancialReports source = FakeFinancialReports(
        cashFlow: cashFlowReportBody(
          accounts: <Map<String, Object?>>[],
          currencies: <Map<String, Object?>>[],
        ),
        expenses: categoryExpenseReportBody(rows: <Map<String, Object?>>[]),
        tankCost: tankCostReportBody(rows: <Map<String, Object?>>[]),
      );
      await _openReports(tester, reports: source);

      await _openTab(tester, 'cashFlow');
      expect(find.byKey(const Key('finance_report_cashFlow_empty')), findsOneWidget);
      expect(find.byKey(const Key('finance_report_cashFlow_currencies')), findsNothing);
      expect(find.textContaining('No rows in this period.'), findsWidgets);
      expect(
        _textOf(tester, find.byKey(const Key('finance_report_cashFlow_totals'))),
        contains('SYP 675,000.00'),
      );

      await _openTab(tester, 'expenses');
      expect(find.byKey(const Key('finance_report_expenses_empty')), findsOneWidget);
      expect(find.byKey(const Key('finance_report_expenses_rows')), findsNothing);
      expect(find.textContaining('No rows in this period.'), findsWidgets);

      await _openTab(tester, 'tankCost');
      expect(find.byKey(const Key('finance_report_tankCost_empty')), findsOneWidget);
      expect(find.textContaining('No rows in this period.'), findsWidgets);
    });

    testWidgets('no reports:read shows the forbidden state and sends no request', (tester) async {
      final FakeFinancialReports source = FakeFinancialReports();
      await _openReports(tester, reports: source, permissions: const <String>['finance:read']);

      expect(find.byType(BkdForbiddenState), findsOneWidget);
      expect(find.byKey(const Key('finance_report_tab_profitLoss')), findsNothing);
      expect(find.byKey(const Key('finance_report_period_thisMonth')), findsNothing);
      expect(source.requests, isEmpty);
    });

    testWidgets('a forbidden report answer shows the forbidden state', (tester) async {
      final FakeFinancialReports source = FakeFinancialReports(
        profitLossFailure: const ForbiddenFailure(),
      );
      await _openReports(tester, reports: source);

      expect(find.byType(BkdForbiddenState), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(source.profitLossCalls, 1);
    });

    testWidgets('a failure offers retry and the retry reloads the report', (tester) async {
      final FakeFinancialReports source = FakeFinancialReports(
        profitLossFailure: const UnknownFailure(message: 'boom'),
      );
      await _openReports(tester, reports: source);

      expect(find.byType(BkdErrorState), findsOneWidget);
      expect(find.text('Something went wrong'), findsWidgets);
      expect(find.byKey(const Key('finance_report_profitLoss_totals')), findsNothing);
      expect(source.profitLossCalls, 1);

      source.profitLossFailure = null;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(source.profitLossCalls, 2);
      expect(
        _textOf(tester, find.byKey(const Key('finance_report_profitLoss_totals'))),
        contains('SYP 300,000.00'),
      );
    });

    testWidgets('a failure carries the server support code without duplicating it', (tester) async {
      final FakeFinancialReports source = FakeFinancialReports(
        profitLossFailure: const ServerFailure(correlationId: 'req-42'),
      );
      await _openReports(tester, reports: source);

      expect(find.byType(BkdErrorState), findsOneWidget);
      expect(find.text('Something went wrong'), findsWidgets);
      expect(find.textContaining('req-42'), findsOneWidget);
    });

    testWidgets('CSV share sends the report file and announces success', (tester) async {
      String? sharedCsv;
      String? sharedFileName;
      String? sharedSubject;
      await _openReports(
        tester,
        overrides: <Override>[
          financialReportCsvShareProvider.overrideWithValue(({
            required String csv,
            required String fileName,
            required String subject,
          }) async {
            sharedCsv = csv;
            sharedFileName = fileName;
            sharedSubject = subject;
          }),
        ],
      );

      await tester.ensureVisible(find.byKey(const Key('finance_report_share_csv')));
      await tester.tap(find.byKey(const Key('finance_report_share_csv')));
      await tester.pumpAndSettle();

      expect(sharedFileName, 'profit-loss_2026-05-01_2026-05-10.csv');
      expect(sharedSubject, 'Profit & loss');
      expect(sharedCsv, contains('Metric,Amount'));
      expect(sharedCsv, contains('Net profit,300000.00'));
      expect(find.text('The report was shared.'), findsOneWidget);
    });

    testWidgets('a CSV share failure shows the error message', (tester) async {
      await _openReports(
        tester,
        overrides: <Override>[
          financialReportCsvShareProvider.overrideWithValue(({
            required String csv,
            required String fileName,
            required String subject,
          }) async {
            throw const FileSystemException('no share sheet');
          }),
        ],
      );

      await tester.ensureVisible(find.byKey(const Key('finance_report_share_csv')));
      await tester.tap(find.byKey(const Key('finance_report_share_csv')));
      await tester.pumpAndSettle();

      expect(find.text('Could not share the report.'), findsOneWidget);
    });

    testWidgets('the PDF page prints the report and shares a real PDF file', (tester) async {
      File? shared;
      String? sharedSubject;
      final FakeFinancialReports source = FakeFinancialReports();
      await _openReports(
        tester,
        reports: source,
        overrides: <Override>[
          financialReportPdfShareProvider.overrideWithValue(({
            required File file,
            required String subject,
          }) async {
            shared = file;
            sharedSubject = subject;
          }),
        ],
      );

      await tester.ensureVisible(find.byKey(const Key('finance_report_share_pdf')));
      await tester.tap(find.byKey(const Key('finance_report_share_pdf')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('finance_report_share_pdf_confirm')), findsOneWidget);
      final String page = _textOf(tester, find.byKey(const Key('finance_report_pdf_page')));
      expect(page, contains('Profit & loss'));
      expect(page, contains('From 2026-05-01 to 2026-05-10 · SYP'));
      expect(page, contains('As of $_asOfStamp'));
      expect(page, contains('Revenue'));
      expect(page, contains('SYP 1,250,000.00'));
      expect(page, contains('SYP 300,000.00'));

      await tester.tap(find.byKey(const Key('finance_report_share_pdf_confirm')));
      for (int i = 0; i < 50 && shared == null; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      }
      expect(shared, isNotNull, reason: 'the share completes');
      await tester.pumpAndSettle();

      final File file = shared!;
      final bool exists = file.existsSync();
      final String head = exists ? String.fromCharCodes(file.readAsBytesSync().take(5)) : '';
      if (exists) file.parent.deleteSync(recursive: true);

      expect(file.uri.pathSegments.last, 'profit-loss_2026-05-01_2026-05-10.pdf');
      expect(<Object?>[exists, head, sharedSubject], <Object?>[true, '%PDF-', 'Profit & loss']);
      expect(find.text('The report was shared.'), findsOneWidget);
    });

    testWidgets('Arabic labels render the localized title, tabs and period', (tester) async {
      await _openReports(tester, locale: const Locale('ar'));

      expect(find.text('التقارير المالية'), findsOneWidget);
      expect(find.text('الأرباح والخسائر'), findsWidgets);
      expect(find.text('التدفق النقدي'), findsOneWidget);
      expect(find.text('المصروفات حسب الفئة'), findsOneWidget);
      expect(find.text('تكلفة الخزان'), findsOneWidget);
      expect(
        _textOf(tester, find.byKey(const Key('finance_report_meta'))),
        contains('من 2026-05-01 إلى 2026-05-10'),
      );
      expect(
        _textOf(tester, find.byKey(const Key('finance_report_profitLoss_totals'))),
        contains('SYP 1,250,000.00'),
      );
    });
  });

  group('Accounts reports entry', () {
    testWidgets('an account with reports:read alone can open financial reports', (tester) async {
      final FakeFinancialReports reports = FakeFinancialReports();
      await pumpFinance(
        tester,
        location: '/more/finance',
        reports: reports,
        permissions: const <String>['reports:read'],
        now: DateTime(2026, 5, 10, 9),
      );

      expect(find.byKey(const Key('finance_reports_open')), findsOneWidget);
      await tester.tap(find.byKey(const Key('finance_reports_open')));
      await tester.pumpAndSettle();

      expect(find.text('Financial reports'), findsOneWidget);
      expect(find.byKey(const Key('finance_report_profitLoss_totals')), findsOneWidget);
      expect(reports.profitLossCalls, 1);
    });

    testWidgets('an account without reports:read has no reports action', (tester) async {
      await pumpFinance(
        tester,
        location: '/more/finance',
        permissions: const <String>['finance:read'],
        now: DateTime(2026, 5, 10, 9),
      );

      expect(find.byKey(const Key('finance_reports_open')), findsNothing);
    });
  });
}
