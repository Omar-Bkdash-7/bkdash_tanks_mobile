import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:bkdash_staff/app/routes.dart';
import 'package:bkdash_staff/features/finance/domain/account.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/finance_harness.dart';

void main() {
  group('S8.1 finance account domain', () {
    test('parses an account and fails loudly on a contract break', () {
      final Map<String, Object?> body = financeAccountBody(
        id: 'acc-2',
        code: 'BANK-USD',
        name: 'Bank in USD',
        type: 'BANK',
        currency: 'USD',
        openingBalance: '100.00',
        isDefault: false,
        balance: '250.00',
      );
      final FinanceAccount account = FinanceAccount.fromJson(body);

      expect(account.accountId, 'acc-2');
      expect(account.type, FinanceAccountType.bank);
      expect(account.balance, '250.00');
      expect(account.openingDate.iso8601, '2026-01-01');
      expect(account.isDefault, isFalse);
      expect(account.label, 'BANK-USD · Bank in USD');

      final Map<String, Object?> missing = Map<String, Object?>.of(body)..remove('balance');
      expect(() => FinanceAccount.fromJson(missing), throwsFormatException);
      expect(
        () => FinanceAccount.fromJson(financeAccountBody(type: 'LOAN')),
        throwsFormatException,
      );
      expect(() => FinanceAccountType.parse('CARD'), throwsFormatException);
    });

    test('sums balances per currency as decimals', () {
      final List<FinanceAccount> accounts = <FinanceAccount>[
        FinanceAccount.fromJson(financeAccountBody()),
        FinanceAccount.fromJson(financeAccountBody(id: 'acc-2', code: 'CASH-2', balance: '250.25')),
        FinanceAccount.fromJson(
          financeAccountBody(
            id: 'acc-3',
            code: 'BANK-USD',
            type: 'BANK',
            currency: 'USD',
            balance: '100.10',
          ),
        ),
      ];

      final Map<String, String> totals = financeTotalsByCurrency(accounts);
      expect(totals.keys, <String>['SYP', 'USD']);
      expect(Decimal.parse(totals['SYP']!), Decimal.parse('1500250.25'));
      expect(Decimal.parse(totals['USD']!), Decimal.parse('100.10'));
    });

    test('a create body carries the contract fields and defaults', () {
      final FinanceAccountCreateWrite write = FinanceAccountCreateWrite(
        code: ' BANK-SYP ',
        name: ' Main bank ',
        type: FinanceAccountType.bank,
        currency: 'SYP',
        openingBalance: ' 100.50 ',
        openingDate: BusinessDate(2026, 5, 1),
        isDefault: true,
      );

      expect(write.toJson(), <String, Object?>{
        'code': 'BANK-SYP',
        'name': 'Main bank',
        'type': 'BANK',
        'currency': 'SYP',
        'openingBalance': '100.50',
        'openingDate': '2026-05-01',
        'isDefault': true,
      });

      expect(
        FinanceAccountCreateWrite(
          code: 'CASH',
          name: 'Cash',
          type: FinanceAccountType.cash,
          currency: 'SYP',
          openingDate: BusinessDate(2026, 5, 1),
        ).toJson()['openingBalance'],
        '0',
      );
    });

    test('the account create route survives the login redirect', () {
      expect(AppRoutes.intendedTarget(AppRoutes.accountNew), AppRoutes.accountNew);
      expect(AppRoutes.intendedTarget('/more/finance/../login'), isNull);
    });
  });

  group('AccountsScreen (S8.1)', () {
    testWidgets('lists accounts with formatted balances and per-currency totals', (tester) async {
      final FakeFinanceAccounts accounts = FakeFinanceAccounts();
      await pumpFinance(tester, accounts: accounts);

      expect(find.text('Accounts'), findsOneWidget);
      expect(find.byKey(const Key('finance_account_acc-1')), findsOneWidget);
      expect(find.byKey(const Key('finance_account_acc-2')), findsOneWidget);
      expect(find.textContaining('1,500,000.00'), findsWidgets);
      expect(find.textContaining('250.00'), findsWidgets);
      expect(find.byKey(const Key('finance_totals')), findsOneWidget);
      expect(find.text('Total (SYP)'), findsOneWidget);
      expect(find.text('Total (USD)'), findsOneWidget);
      expect(find.byKey(const Key('finance_account_new')), findsOneWidget);
    });

    testWidgets('read-only hides the create action; no finance:read is forbidden', (tester) async {
      final FakeFinanceAccounts accounts = FakeFinanceAccounts();
      await pumpFinance(tester, accounts: accounts, permissions: const <String>['finance:read']);

      expect(find.byKey(const Key('finance_account_acc-1')), findsOneWidget);
      expect(find.byKey(const Key('finance_account_new')), findsNothing);

      await pumpFinance(tester, accounts: accounts, permissions: const <String>['finance:write']);
      expect(find.text('You do not have permission for this action'), findsOneWidget);
      expect(find.byKey(const Key('finance_account_new')), findsNothing);
    });

    testWidgets('a 403 refusal shows the forbidden state', (tester) async {
      final FakeFinanceAccounts accounts = FakeFinanceAccounts()
        ..listFailure = const ForbiddenFailure();
      await pumpFinance(tester, accounts: accounts);

      expect(find.text('You do not have permission for this action'), findsOneWidget);
      expect(find.byKey(const Key('finance_account_acc-1')), findsNothing);
    });

    testWidgets('the create action opens the form', (tester) async {
      await pumpFinance(tester);
      await tester.tap(find.byKey(const Key('finance_account_new')));
      await tester.pumpAndSettle();

      expect(find.text('Open account'), findsOneWidget);
      expect(find.byKey(const Key('finance_account_save')), findsOneWidget);
    });
  });

  group('AccountFormScreen (S8.1)', () {
    testWidgets('stops an empty form before the network', (tester) async {
      final FakeFinanceAccounts accounts = FakeFinanceAccounts();
      await pumpFinance(tester, accounts: accounts, location: '/more/finance/new');

      await tester.ensureVisible(find.byKey(const Key('finance_account_save')));
      await tester.tap(find.byKey(const Key('finance_account_save')));
      await tester.pumpAndSettle();

      expect(accounts.lastCreate, isNull);
      expect(find.text('This field is required.'), findsNWidgets(2));
    });

    testWidgets('tapping the opening date row opens the calendar', (tester) async {
      await pumpFinance(tester, location: '/more/finance/new');

      await tester.ensureVisible(find.text('Opening date'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Opening date'));
      await tester.pumpAndSettle();

      expect(find.byType(DatePickerDialog), findsOneWidget);
    });

    testWidgets('creates an account once and records the contract body', (tester) async {
      final FakeFinanceAccounts accounts = FakeFinanceAccounts();
      await pumpFinance(tester, accounts: accounts, location: '/more/finance/new');

      await tester.enterText(find.byKey(const Key('finance_code')), 'BANK-SYP');
      await tester.enterText(find.byKey(const Key('finance_name')), 'Main bank');
      await tester.tap(find.text('Bank account'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('finance_currency')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('USD').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('finance_opening_balance')), '500.25');
      await tester.ensureVisible(find.byKey(const Key('finance_is_default')));
      await tester.tap(find.byKey(const Key('finance_is_default')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('finance_account_save')));
      await tester.tap(find.byKey(const Key('finance_account_save')));
      await tester.tap(find.byKey(const Key('finance_account_save')), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(accounts.keys, hasLength(1));
      expect(accounts.keys.single, isNotEmpty);
      final FinanceAccountCreateWrite write = accounts.lastCreate!;
      expect(write.code, 'BANK-SYP');
      expect(write.name, 'Main bank');
      expect(write.type, FinanceAccountType.bank);
      expect(write.currency, 'USD');
      expect(write.openingBalance, '500.25');
      expect(write.openingDate.iso8601, '2026-05-10');
      expect(write.isDefault, isTrue);
      expect(find.text('The account was opened.'), findsOneWidget);
      expect(find.text('Accounts'), findsOneWidget);
      expect(find.byKey(const Key('finance_account_acc-new')), findsOneWidget);
    });

    testWidgets('maps a duplicate code refusal to the catalogue sentence', (tester) async {
      final FakeFinanceAccounts accounts = FakeFinanceAccounts()
        ..createFailure = const BusinessFailure('duplicate_code');
      await pumpFinance(tester, accounts: accounts, location: '/more/finance/new');

      await tester.enterText(find.byKey(const Key('finance_code')), 'CASH-SYP');
      await tester.enterText(find.byKey(const Key('finance_name')), 'Second cashbox');
      await tester.ensureVisible(find.byKey(const Key('finance_account_save')));
      await tester.tap(find.byKey(const Key('finance_account_save')));
      await tester.pumpAndSettle();

      expect(find.text('The code is already used'), findsOneWidget);
      expect(accounts.keys, hasLength(1));
      expect(find.text('Open account'), findsOneWidget);
    });

    testWidgets('without finance:write the save action never writes', (tester) async {
      final FakeFinanceAccounts accounts = FakeFinanceAccounts();
      await pumpFinance(
        tester,
        accounts: accounts,
        permissions: const <String>['finance:read'],
        location: '/more/finance/new',
      );

      await tester.enterText(find.byKey(const Key('finance_code')), 'BANK-SYP');
      await tester.enterText(find.byKey(const Key('finance_name')), 'Main bank');
      await tester.ensureVisible(find.byKey(const Key('finance_account_save')));
      await tester.tap(find.byKey(const Key('finance_account_save')));
      await tester.pumpAndSettle();

      expect(accounts.lastCreate, isNull);
      expect(accounts.keys, isEmpty);
    });
  });
}
