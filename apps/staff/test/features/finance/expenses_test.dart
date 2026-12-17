import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_staff/app/routes.dart';
import 'package:bkdash_staff/features/finance/application/expenses_controller.dart';
import 'package:bkdash_staff/features/finance/domain/expense.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/finance_harness.dart';

Future<void> _fillExpenseForm(
  WidgetTester tester, {
  String accountLabel = 'CASH-SYP · Main cashbox (SYP)',
  String categoryLabel = 'Rent',
  String amount = '12000.50',
  String note = 'Office rent for May',
}) async {
  await tester.tap(find.byKey(const Key('finance_expense_account')));
  await tester.pumpAndSettle();
  await tester.tap(find.text(accountLabel).last);
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('finance_expense_category')));
  await tester.pumpAndSettle();
  await tester.tap(find.text(categoryLabel).last);
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('finance_expense_amount')), amount);
  await tester.enterText(find.byKey(const Key('finance_expense_note')), note);
  await tester.ensureVisible(find.byKey(const Key('finance_expense_save')));
  await tester.pumpAndSettle();
}

void main() {
  group('S8.2 expense domain', () {
    test('parses the expense snapshot, category page and fails loudly on breaks', () {
      final Expense expense = Expense.fromJson(
        expenseBody(
          id: 'exp-7',
          docNo: 'EXP-2026-0007',
          description: 'Diesel refill',
          amount: '100.50',
          currency: 'USD',
          fxRate: '12000',
          amountBase: '1206000.00',
          expenseDate: '2026-05-07',
          equipmentId: 'eq-4',
          status: 'VOIDED',
          voidedAt: '2026-05-08T10:00:00.000Z',
        ),
      );

      expect(expense.expenseId, 'exp-7');
      expect(expense.docNo, 'EXP-2026-0007');
      expect(expense.amount, '100.50');
      expect(expense.currency, 'USD');
      expect(expense.fxRate, '12000');
      expect(expense.amountBase, '1206000.00');
      expect(expense.expenseDate.iso8601, '2026-05-07');
      expect(expense.equipmentId, 'eq-4');
      expect(expense.status, ExpenseStatus.voided);
      expect(expense.isVoided, isTrue);
      expect(expense.voidedAt, '2026-05-08T10:00:00.000Z');

      final Map<String, Object?> missingNullable = Map<String, Object?>.of(expenseBody())
        ..remove('payee');
      expect(() => Expense.fromJson(missingNullable), throwsFormatException);
      expect(() => Expense.fromJson(expenseBody(status: 'DRAFT')), throwsFormatException);
      expect(
        () => Expense.fromJson(expenseBody(expenseDate: '2026-02-30')),
        throwsA(anyOf(isA<FormatException>(), isA<ArgumentError>())),
      );

      final ExpenseCategory category = ExpenseCategory.fromJson(
        expenseCategoryBody(id: 'cat-3', name: 'قديم', nameEn: null, isActive: false),
      );
      expect(category.categoryId, 'cat-3');
      expect(category.name, 'قديم');
      expect(category.nameEn, isNull);
      expect(category.isActive, isFalse);
      final Map<String, Object?> missingNameEn = Map<String, Object?>.of(expenseCategoryBody())
        ..remove('nameEn');
      expect(() => ExpenseCategory.fromJson(missingNameEn), throwsFormatException);

      final ExpensePage page = ExpensePage.fromJson(<String, Object?>{
        'expenses': <Map<String, Object?>>[expenseBody(), expenseBody(id: 'exp-2')],
        'total': 2,
        'limit': 20,
        'offset': 0,
      });
      expect(page.expenses, hasLength(2));
      expect(page.total, 2);
      expect(
        () => ExpensePage.fromJson(<String, Object?>{
          'expenses': 'not a list',
          'total': 1,
          'limit': 20,
          'offset': 0,
        }),
        throwsFormatException,
      );
      expect(
        () => ExpenseCategoryPage.fromJson(<String, Object?>{
          'categories': <Object?>[
            <String, Object?>{'categoryId': 'cat-1'},
          ],
          'total': 1,
          'limit': 100,
          'offset': 0,
        }),
        throwsFormatException,
      );
    });

    test('a create write matches the contract patterns and trims optional text', () {
      final ExpenseCreateWrite minimal = ExpenseCreateWrite(
        categoryId: 'cat-1',
        accountId: 'acc-1',
        description: '  Office rent  ',
        amount: ' 12000.50 ',
        currency: ' SYP ',
        expenseDate: BusinessDate(2026, 5, 10),
      );
      expect(minimal.toJson(), <String, Object?>{
        'categoryId': 'cat-1',
        'accountId': 'acc-1',
        'description': 'Office rent',
        'amount': '12000.50',
        'currency': 'SYP',
        'fxRate': '1',
        'expenseDate': '2026-05-10',
      });

      final ExpenseCreateWrite full = ExpenseCreateWrite(
        categoryId: 'cat-2',
        accountId: 'acc-2',
        description: 'Generator fuel',
        amount: '75.50',
        currency: 'USD',
        expenseDate: BusinessDate(2026, 5, 8),
        payee: '  Fuel station ',
        fxRate: ' 12000.5 ',
        reference: ' REF-9 ',
        equipmentId: ' eq-4 ',
      );
      expect(full.toJson(), <String, Object?>{
        'categoryId': 'cat-2',
        'accountId': 'acc-2',
        'description': 'Generator fuel',
        'amount': '75.50',
        'currency': 'USD',
        'fxRate': '12000.5',
        'expenseDate': '2026-05-08',
        'payee': 'Fuel station',
        'reference': 'REF-9',
        'equipmentId': 'eq-4',
      });

      expect(ExpenseCreateWrite.amountPattern.hasMatch('1234567890123456.12'), isTrue);
      expect(ExpenseCreateWrite.amountPattern.hasMatch('12.345'), isFalse);
      expect(ExpenseCreateWrite.amountPattern.hasMatch('.50'), isFalse);
      expect(ExpenseCreateWrite.amountPattern.hasMatch('-10'), isFalse);
      expect(ExpenseCreateWrite.currencyPattern.hasMatch('SYP'), isTrue);
      expect(ExpenseCreateWrite.currencyPattern.hasMatch('syp'), isFalse);
      expect(ExpenseCreateWrite.currencyPattern.hasMatch('SY'), isFalse);
      expect(ExpenseCreateWrite.fxRatePattern.hasMatch('12000.123456'), isTrue);
      expect(ExpenseCreateWrite.fxRatePattern.hasMatch('12000.1234567'), isFalse);
    });

    test('the expense routes survive the login redirect', () {
      expect(AppRoutes.intendedTarget(AppRoutes.expenses), AppRoutes.expenses);
      expect(AppRoutes.intendedTarget(AppRoutes.expenseNew), AppRoutes.expenseNew);
      expect(AppRoutes.intendedTarget(AppRoutes.expense('exp-1')), '/more/finance/expenses/exp-1');
      expect(AppRoutes.intendedTarget('/more/finance/../login'), isNull);
      expect(AppRoutes.isIntendedPath('/more/finance/expenses/..'), isFalse);
    });
  });

  group('ExpensesController filters (S8.2)', () {
    test('forwards each filter and clears back to the unfiltered list', () async {
      final FakeExpenses expenses = FakeExpenses();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[expensesRepositoryProvider.overrideWithValue(expenses)],
      );
      addTearDown(container.dispose);
      container.listen(expensesControllerProvider, (_, _) {});
      final ExpensesController controller = container.read(expensesControllerProvider.notifier);
      await Future<void>.delayed(Duration.zero);

      expect(expenses.lastLimit, 20);
      expect(expenses.lastOffset, 0);
      expect(container.read(expensesControllerProvider).items, hasLength(2));

      controller.setCategory('cat-1');
      await Future<void>.delayed(Duration.zero);
      expect(expenses.lastListCategoryId, 'cat-1');
      expect(expenses.lastListAccountId, isNull);
      expect(
        container.read(expensesControllerProvider).items.map((item) => item.expenseId),
        <String>['exp-1'],
      );

      controller.setAccount('acc-1');
      await Future<void>.delayed(Duration.zero);
      expect(expenses.lastListCategoryId, 'cat-1');
      expect(expenses.lastListAccountId, 'acc-1');

      controller.setStatus(ExpenseStatus.voided);
      await Future<void>.delayed(Duration.zero);
      expect(expenses.lastListStatus, ExpenseStatus.voided);
      expect(container.read(expensesControllerProvider).items, isEmpty);

      controller.setPeriod(BusinessDate(2026, 5, 1), BusinessDate(2026, 5, 9));
      await Future<void>.delayed(Duration.zero);
      expect(expenses.lastFrom?.iso8601, '2026-05-01');
      expect(expenses.lastTo?.iso8601, '2026-05-09');
      expect(expenses.lastListStatus, ExpenseStatus.voided);

      controller.clearFilters();
      await Future<void>.delayed(Duration.zero);
      expect(expenses.lastListCategoryId, isNull);
      expect(expenses.lastListAccountId, isNull);
      expect(expenses.lastListStatus, isNull);
      expect(expenses.lastFrom, isNull);
      expect(expenses.lastTo, isNull);
      expect(container.read(expensesControllerProvider).items, hasLength(2));

      // Setting the same filter twice does not trigger another read.
      final int calls = expenses.listCalls;
      controller.setCategory(null);
      await Future<void>.delayed(Duration.zero);
      expect(expenses.listCalls, calls);
    });
  });

  group('ExpensesScreen (S8.2)', () {
    testWidgets('lists expenses newest first with category, account, money and status', (
      tester,
    ) async {
      final FakeExpenses expenses = FakeExpenses();
      await pumpFinance(tester, expenses: expenses, location: '/more/finance/expenses');

      expect(find.text('Expenses'), findsOneWidget);
      final Finder row1 = find.byKey(const Key('expense_row_exp-1'));
      final Finder row2 = find.byKey(const Key('expense_row_exp-2'));
      expect(row1, findsOneWidget);
      expect(row2, findsOneWidget);
      expect(find.descendant(of: row1, matching: find.text('Office rent')), findsOneWidget);
      expect(
        find.descendant(of: row1, matching: find.textContaining('Rent · CASH-SYP · Main cashbox')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: row1, matching: find.textContaining('500,000.00')),
        findsOneWidget,
      );
      expect(find.descendant(of: row1, matching: find.text('Confirmed')), findsOneWidget);
      expect(find.descendant(of: row2, matching: find.text('Generator fuel')), findsOneWidget);
      expect(
        find.descendant(of: row2, matching: find.textContaining('Fuel · BANK-USD · Bank in USD')),
        findsOneWidget,
      );
      expect(find.descendant(of: row2, matching: find.textContaining('75.50')), findsOneWidget);
      expect(find.descendant(of: row2, matching: find.text('Voided')), findsOneWidget);

      // Newest row comes first in the list.
      expect(tester.getTopLeft(row1).dy, lessThan(tester.getTopLeft(row2).dy));
      expect(find.byKey(const Key('finance_expense_new')), findsOneWidget);
      expect(expenses.lastListCategoryId, isNull);
      expect(expenses.lastListAccountId, isNull);
      expect(expenses.lastListStatus, isNull);
      expect(expenses.lastFrom, isNull);
      expect(expenses.lastTo, isNull);
    });

    testWidgets('filters by category, account and status, and clears them', (tester) async {
      final FakeExpenses expenses = FakeExpenses();
      await pumpFinance(tester, expenses: expenses, location: '/more/finance/expenses');

      await tester.tap(find.byKey(const Key('finance_expense_filter_category')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rent').last);
      await tester.pumpAndSettle();
      expect(expenses.lastListCategoryId, 'cat-1');
      expect(find.byKey(const Key('expense_row_exp-1')), findsOneWidget);
      expect(find.byKey(const Key('expense_row_exp-2')), findsNothing);
      expect(find.byKey(const Key('finance_expense_filter_clear')), findsOneWidget);

      await tester.tap(find.byKey(const Key('finance_expense_filter_clear')));
      await tester.pumpAndSettle();
      expect(expenses.lastListCategoryId, isNull);
      expect(find.byKey(const Key('expense_row_exp-2')), findsOneWidget);
      expect(find.byKey(const Key('finance_expense_filter_clear')), findsNothing);

      await tester.tap(find.byKey(const Key('finance_expense_filter_VOIDED')));
      await tester.pumpAndSettle();
      expect(expenses.lastListStatus, ExpenseStatus.voided);
      expect(find.byKey(const Key('expense_row_exp-2')), findsOneWidget);
      expect(find.byKey(const Key('expense_row_exp-1')), findsNothing);

      await tester.tap(find.byKey(const Key('finance_expense_filter_clear')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('finance_expense_filter_account')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('BANK-USD · Bank in USD').last);
      await tester.pumpAndSettle();
      expect(expenses.lastListAccountId, 'acc-2');
      expect(find.byKey(const Key('expense_row_exp-2')), findsOneWidget);
      expect(find.byKey(const Key('expense_row_exp-1')), findsNothing);

      await tester.tap(find.byKey(const Key('finance_expense_filter_clear')));
      await tester.pumpAndSettle();
      expect(expenses.lastListAccountId, isNull);
      expect(find.byKey(const Key('expense_row_exp-1')), findsOneWidget);
    });

    testWidgets('shows the empty state when there are no expenses', (tester) async {
      await pumpFinance(
        tester,
        expenses: FakeExpenses(rows: <Map<String, Object?>>[]),
        location: '/more/finance/expenses',
      );

      expect(find.text('No expenses yet'), findsOneWidget);
      expect(find.text('Record the first expense to see it here.'), findsOneWidget);
      expect(find.byKey(const Key('finance_expense_new')), findsOneWidget);
    });

    testWidgets('read-only hides the create action; no finance:read is forbidden', (tester) async {
      final FakeExpenses expenses = FakeExpenses();
      await pumpFinance(
        tester,
        expenses: expenses,
        permissions: const <String>['finance:read'],
        location: '/more/finance/expenses',
      );

      expect(find.byKey(const Key('expense_row_exp-1')), findsOneWidget);
      expect(find.byKey(const Key('finance_expense_new')), findsNothing);

      await pumpFinance(
        tester,
        expenses: expenses,
        permissions: const <String>['finance:write'],
        location: '/more/finance/expenses',
      );
      expect(find.text('You do not have permission for this action'), findsOneWidget);
      expect(find.byKey(const Key('expense_row_exp-1')), findsNothing);
      expect(find.byKey(const Key('finance_expense_new')), findsNothing);
      expect(find.byKey(const Key('finance_expense_filter_category')), findsNothing);
    });

    testWidgets('a 403 refusal shows the forbidden state', (tester) async {
      final FakeExpenses expenses = FakeExpenses()..listFailure = const ForbiddenFailure();
      await pumpFinance(tester, expenses: expenses, location: '/more/finance/expenses');

      expect(find.text('You do not have permission for this action'), findsOneWidget);
      expect(find.byKey(const Key('expense_row_exp-1')), findsNothing);
    });

    testWidgets('the accounts screen opens expenses and hides the action without read', (
      tester,
    ) async {
      await pumpFinance(tester, location: '/more/finance');
      expect(find.byKey(const Key('finance_expenses_open')), findsOneWidget);

      await tester.tap(find.byKey(const Key('finance_expenses_open')));
      await tester.pumpAndSettle();
      expect(find.text('Expenses'), findsOneWidget);
      expect(find.byKey(const Key('expense_row_exp-1')), findsOneWidget);

      await pumpFinance(
        tester,
        permissions: const <String>['finance:write'],
        location: '/more/finance',
      );
      expect(find.byKey(const Key('finance_expenses_open')), findsNothing);
    });

    testWidgets('renders Arabic category names and status labels', (tester) async {
      await pumpFinance(tester, location: '/more/finance/expenses', locale: const Locale('ar'));

      expect(find.text('المصروفات'), findsOneWidget);
      expect(find.textContaining('إيجار'), findsOneWidget);
      expect(find.text('مؤكد'), findsWidgets);
    });
  });

  group('ExpenseDetailScreen (S8.2)', () {
    testWidgets('shows the full snapshot including optional fields and base amount', (
      tester,
    ) async {
      final FakeExpenses expenses = FakeExpenses(
        rows: <Map<String, Object?>>[
          expenseBody(
            id: 'exp-full',
            docNo: 'EXP-2026-0777',
            description: 'Diesel refill',
            amount: '100.50',
            currency: 'USD',
            fxRate: '12000',
            amountBase: '1206000.00',
            expenseDate: '2026-05-07',
            payee: 'Fuel Co',
            reference: 'REF-9',
            equipmentId: 'eq-4',
          ),
        ],
      );
      await pumpFinance(tester, expenses: expenses, location: '/more/finance/expenses');

      await tester.tap(find.byKey(const Key('expense_row_exp-full')));
      await tester.pumpAndSettle();

      expect(find.text('Expense details'), findsOneWidget);
      expect(find.byKey(const Key('expense_detail_exp-full')), findsOneWidget);
      expect(expenses.lastGetId, 'exp-full');
      expect(find.text('EXP-2026-0777'), findsOneWidget);
      expect(find.text('Confirmed'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('expense_detail_category')),
          matching: find.text('Rent'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('expense_detail_account')),
          matching: find.text('CASH-SYP · Main cashbox'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('expense_detail_date')),
          matching: find.text('2026-05-07'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('expense_detail_amount')),
          matching: find.textContaining('100.50'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('expense_detail_fx_rate')),
          matching: find.text('12000'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('expense_detail_amount_base')),
          matching: find.textContaining('1,206,000.00'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('expense_detail_note')),
          matching: find.text('Diesel refill'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('expense_detail_payee')),
          matching: find.text('Fuel Co'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('expense_detail_reference')),
          matching: find.text('REF-9'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('expense_detail_equipment')),
          matching: find.text('eq-4'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('expense_detail_voided_at')), findsNothing);
    });

    testWidgets('shows voided state, omits null optional fields and falls back to Arabic name', (
      tester,
    ) async {
      final FakeExpenses expenses = FakeExpenses(
        rows: <Map<String, Object?>>[
          expenseBody(
            id: 'exp-v',
            categoryId: 'cat-3',
            accountId: 'acc-2',
            description: 'Old charge',
            payee: null,
            amount: '20.00',
            currency: 'USD',
            fxRate: '1',
            amountBase: '20.00',
            expenseDate: '2026-05-08',
            reference: null,
            equipmentId: null,
            status: 'VOIDED',
            voidedAt: '2026-05-09T10:00:00.000Z',
          ),
        ],
      );
      await pumpFinance(tester, expenses: expenses, location: '/more/finance/expenses/exp-v');

      expect(find.text('Voided'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('expense_detail_category')),
          matching: find.text('قديم'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('expense_detail_account')),
          matching: find.text('BANK-USD · Bank in USD'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('expense_detail_voided_at')),
          matching: find.text('2026-05-09T10:00:00.000Z'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('expense_detail_payee')), findsNothing);
      expect(find.byKey(const Key('expense_detail_reference')), findsNothing);
      expect(find.byKey(const Key('expense_detail_equipment')), findsNothing);
    });

    testWidgets('a 403 refusal shows the forbidden state', (tester) async {
      final FakeExpenses expenses = FakeExpenses()..getFailure = const ForbiddenFailure();
      await pumpFinance(tester, expenses: expenses, location: '/more/finance/expenses/exp-1');

      expect(find.text('You do not have permission for this action'), findsOneWidget);
      expect(find.byKey(const Key('expense_detail_exp-1')), findsNothing);
    });
  });

  group('ExpenseFormScreen (S8.2)', () {
    testWidgets('stops an empty form before the network', (tester) async {
      final FakeExpenses expenses = FakeExpenses();
      await pumpFinance(tester, expenses: expenses, location: '/more/finance/expenses/new');

      expect(find.text('Record expense'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('finance_expense_save')));
      await tester.tap(find.byKey(const Key('finance_expense_save')));
      await tester.pumpAndSettle();

      expect(expenses.lastCreate, isNull);
      expect(expenses.keys, isEmpty);
      expect(find.text('This field is required.'), findsNWidgets(4));
    });

    testWidgets('rejects an amount with more than two decimals before the network', (tester) async {
      final FakeExpenses expenses = FakeExpenses();
      await pumpFinance(tester, expenses: expenses, location: '/more/finance/expenses/new');

      await _fillExpenseForm(tester, amount: '12.345');
      await tester.tap(find.byKey(const Key('finance_expense_save')));
      await tester.pumpAndSettle();

      expect(expenses.lastCreate, isNull);
      expect(expenses.keys, isEmpty);
      expect(find.text('Enter an amount of at most two decimals.'), findsOneWidget);
    });

    testWidgets('records an expense once on a double tap with the contract body', (tester) async {
      final FakeExpenses expenses = FakeExpenses();
      await pumpFinance(tester, expenses: expenses, location: '/more/finance/expenses/new');

      await _fillExpenseForm(tester, note: ' Office rent for May ');
      await tester.tap(find.byKey(const Key('finance_expense_save')));
      await tester.tap(find.byKey(const Key('finance_expense_save')), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(expenses.keys, hasLength(1));
      expect(expenses.keys.single, isNotEmpty);
      final ExpenseCreateWrite write = expenses.lastCreate!;
      expect(write.categoryId, 'cat-1');
      expect(write.accountId, 'acc-1');
      expect(write.description, 'Office rent for May');
      expect(write.amount, '12000.50');
      expect(write.currency, 'SYP');
      expect(write.fxRate, '1');
      expect(write.expenseDate.iso8601, '2026-05-10');
      expect(write.payee, isNull);
      expect(write.reference, isNull);
      expect(write.equipmentId, isNull);
      expect(write.toJson(), <String, Object?>{
        'categoryId': 'cat-1',
        'accountId': 'acc-1',
        'description': 'Office rent for May',
        'amount': '12000.50',
        'currency': 'SYP',
        'fxRate': '1',
        'expenseDate': '2026-05-10',
      });

      expect(find.text('The expense was recorded.'), findsOneWidget);
      expect(find.text('Expenses'), findsOneWidget);
      expect(find.byKey(const Key('expense_row_exp-new')), findsOneWidget);
    });

    testWidgets('switching currency resets the account and offers only matching ones', (
      tester,
    ) async {
      final FakeExpenses expenses = FakeExpenses();
      await pumpFinance(tester, expenses: expenses, location: '/more/finance/expenses/new');

      await tester.tap(find.byKey(const Key('finance_expense_account')));
      await tester.pumpAndSettle();
      expect(find.text('CASH-SYP · Main cashbox (SYP)'), findsWidgets);
      expect(find.text('BANK-USD · Bank in USD (USD)'), findsNothing);
      await tester.tap(find.text('CASH-SYP · Main cashbox (SYP)').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('USD'));
      await tester.pumpAndSettle();
      expect(find.text('CASH-SYP · Main cashbox (SYP)'), findsNothing);

      await tester.tap(find.byKey(const Key('finance_expense_category')));
      await tester.pumpAndSettle();
      expect(find.text('Rent'), findsWidgets);
      expect(find.text('Fuel'), findsWidgets);
      expect(find.text('قديم'), findsNothing);
      await tester.tap(find.text('Fuel').last);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('finance_expense_account')));
      await tester.pumpAndSettle();
      expect(find.text('CASH-SYP · Main cashbox (SYP)'), findsNothing);
      await tester.tap(find.text('BANK-USD · Bank in USD (USD)').last);
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('finance_expense_amount')), '75.50');
      await tester.enterText(find.byKey(const Key('finance_expense_note')), 'Generator fuel');
      await tester.ensureVisible(find.byKey(const Key('finance_expense_save')));
      await tester.tap(find.byKey(const Key('finance_expense_save')));
      await tester.pumpAndSettle();

      final ExpenseCreateWrite write = expenses.lastCreate!;
      expect(write.categoryId, 'cat-2');
      expect(write.accountId, 'acc-2');
      expect(write.currency, 'USD');
      expect(write.amount, '75.50');
      expect(write.description, 'Generator fuel');
      expect(expenses.keys, hasLength(1));
    });

    testWidgets('defaults the expense date to the local device day', (tester) async {
      final DateTime instant = DateTime.utc(2026, 5, 10, 22, 30);
      final DateTime local = instant.toLocal();
      final String expected = BusinessDate(local.year, local.month, local.day).iso8601;
      final FakeExpenses expenses = FakeExpenses();
      await pumpFinance(
        tester,
        expenses: expenses,
        location: '/more/finance/expenses/new',
        now: instant,
      );

      await _fillExpenseForm(tester);
      await tester.tap(find.byKey(const Key('finance_expense_save')));
      await tester.pumpAndSettle();

      expect(expenses.lastCreate!.expenseDate.iso8601, expected);
      expect(find.byKey(const Key('expense_row_exp-new')), findsOneWidget);
    });

    testWidgets('maps a business refusal to the catalogue sentence and keeps the form', (
      tester,
    ) async {
      final FakeExpenses expenses = FakeExpenses()
        ..createFailure = const BusinessFailure('currency_mismatch');
      await pumpFinance(tester, expenses: expenses, location: '/more/finance/expenses/new');

      await _fillExpenseForm(tester);
      await tester.tap(find.byKey(const Key('finance_expense_save')));
      await tester.pumpAndSettle();

      expect(find.text('The currency does not match the document'), findsOneWidget);
      expect(expenses.keys, hasLength(1));
      expect(find.text('Record expense'), findsOneWidget);
    });

    testWidgets('without finance:write the save action never writes', (tester) async {
      final FakeExpenses expenses = FakeExpenses();
      await pumpFinance(
        tester,
        expenses: expenses,
        permissions: const <String>['finance:read'],
        location: '/more/finance/expenses/new',
      );

      await _fillExpenseForm(tester);
      await tester.tap(find.byKey(const Key('finance_expense_save')));
      await tester.pumpAndSettle();

      expect(expenses.lastCreate, isNull);
      expect(expenses.keys, isEmpty);
    });

    testWidgets('a categories lookup failure shows no categories instead of blocking', (
      tester,
    ) async {
      final FakeExpenses expenses = FakeExpenses()..categoriesFailure = const ForbiddenFailure();
      await pumpFinance(tester, expenses: expenses, location: '/more/finance/expenses/new');

      expect(find.text('No expense categories available.'), findsOneWidget);
      expect(find.byKey(const Key('finance_expense_category')), findsNothing);
      expect(find.byKey(const Key('finance_expense_save')), findsOneWidget);
      expect(expenses.categoryCalls, 1);
    });

    testWidgets('the category provider loads all categories including inactive ones', (
      tester,
    ) async {
      final FakeExpenses expenses = FakeExpenses();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[expensesRepositoryProvider.overrideWithValue(expenses)],
      );
      addTearDown(container.dispose);
      container.listen(expenseCategoriesProvider, (_, _) {});

      final List<ExpenseCategory> categories = await container.read(
        expenseCategoriesProvider.future,
      );
      expect(categories.map((category) => category.categoryId), <String>[
        'cat-1',
        'cat-2',
        'cat-3',
      ]);
      expect(expenses.lastIsActive, isNull);
      expect(expenses.lastCategoryLimit, 200);

      final FakeExpenses failing = FakeExpenses()
        ..categoriesFailure = const BusinessFailure('unknown_category');
      final ProviderContainer failedContainer = ProviderContainer(
        overrides: <Override>[expensesRepositoryProvider.overrideWithValue(failing)],
      );
      addTearDown(failedContainer.dispose);
      failedContainer.listen(expenseCategoriesProvider, (_, _) {});
      expect(await failedContainer.read(expenseCategoriesProvider.future), isEmpty);
    });
  });
}
