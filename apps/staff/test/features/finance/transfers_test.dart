import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_staff/app/routes.dart';
import 'package:bkdash_staff/features/finance/application/transfers_controller.dart';
import 'package:bkdash_staff/features/finance/domain/transfer.dart';
import 'package:bkdash_staff/features/sales/data/exchange_rates_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/finance_harness.dart';

const String _deviationSentence =
    'The rate differs from the official rate. Check the amount before confirming.';

Future<void> _selectAccount(WidgetTester tester, String key, String label) async {
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

Future<void> _fillTransferForm(
  WidgetTester tester, {
  String from = 'CASH-SYP · Main cashbox (SYP)',
  String to = 'BANK-USD · Bank in USD (USD)',
  String amount = '125000',
  String? rate,
  String? note,
}) async {
  await _selectAccount(tester, 'finance_transfer_from_account', from);
  await _selectAccount(tester, 'finance_transfer_to_account', to);
  if (rate != null) {
    await tester.enterText(find.byKey(const Key('finance_transfer_rate')), rate);
  }
  await tester.enterText(find.byKey(const Key('finance_transfer_amount')), amount);
  if (note != null) {
    await tester.enterText(find.byKey(const Key('finance_transfer_note')), note);
  }
  await tester.pump();
  await tester.ensureVisible(find.byKey(const Key('finance_transfer_save')));
  await tester.pumpAndSettle();
}

Future<void> _openConfirmDialog(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const Key('finance_transfer_save')));
  await tester.tap(find.byKey(const Key('finance_transfer_save')));
  // The button shows a spinner while the confirmation is open, so settle by
  // time rather than waiting for animations to stop.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _submitAndConfirm(WidgetTester tester) async {
  await _openConfirmDialog(tester);
  await tester.tap(find.byKey(const Key('finance_transfer_confirm')));
  await tester.pumpAndSettle();
}

TransferQuote _quote({
  required String fromCurrency,
  required String toCurrency,
  required String fromAmount,
  String? fxRate,
  String baseCurrency = 'SYP',
}) {
  final TransferQuoteResult result = quoteTransfer(
    fromCurrency: fromCurrency,
    toCurrency: toCurrency,
    fromAmount: fromAmount,
    baseCurrency: baseCurrency,
    fxRate: fxRate,
  );
  expect(result.isOk, isTrue, reason: 'expected a quote for $fromCurrency -> $toCurrency');
  return result.quote!;
}

void main() {
  group('S8.3 transfer domain', () {
    test('parses the transfer snapshot and fails loudly on contract breaks', () {
      final AccountTransfer transfer = AccountTransfer.fromJson(
        transferBody(
          id: 'trf-7',
          docNo: 'TRF-2026-0007',
          fromAccountId: 'acc-1',
          toAccountId: 'acc-2',
          fromCurrency: 'SYP',
          toCurrency: 'USD',
          fromAmount: '125000.00',
          toAmount: '10.00',
          fxRate: '12500.000000',
          transferDate: '2026-05-09',
          note: 'Monthly transfer',
        ),
      );
      expect(transfer.transferId, 'trf-7');
      expect(transfer.docNo, 'TRF-2026-0007');
      expect(transfer.fromAccountId, 'acc-1');
      expect(transfer.toAccountId, 'acc-2');
      expect(transfer.fromCurrency, 'SYP');
      expect(transfer.toCurrency, 'USD');
      expect(transfer.fromAmount, '125000.00');
      expect(transfer.toAmount, '10.00');
      expect(transfer.fxRate, '12500.000000');
      expect(transfer.transferDate.iso8601, '2026-05-09');
      expect(transfer.status, TransferStatus.confirmed);
      expect(transfer.note, 'Monthly transfer');
      expect(transfer.voidedAt, isNull);
      expect(transfer.isCrossCurrency, isTrue);
      expect(transfer.isVoided, isFalse);

      final AccountTransfer voided = AccountTransfer.fromJson(
        transferBody(
          id: 'trf-8',
          fromCurrency: 'SYP',
          toCurrency: 'SYP',
          fromAmount: '500000.00',
          toAmount: '500000.00',
          fxRate: '1.000000',
          status: 'VOIDED',
          note: null,
          voidedAt: '2026-05-10T10:00:00.000Z',
        ),
      );
      expect(voided.isVoided, isTrue);
      expect(voided.isCrossCurrency, isFalse);
      expect(voided.note, isNull);
      expect(voided.voidedAt, '2026-05-10T10:00:00.000Z');

      final Map<String, Object?> missingNote = Map<String, Object?>.of(transferBody())
        ..remove('note');
      expect(() => AccountTransfer.fromJson(missingNote), throwsFormatException);
      final Map<String, Object?> missingVoidedAt = Map<String, Object?>.of(transferBody())
        ..remove('voidedAt');
      expect(() => AccountTransfer.fromJson(missingVoidedAt), throwsFormatException);
      expect(() => AccountTransfer.fromJson(transferBody(status: 'DRAFT')), throwsFormatException);
      expect(() => AccountTransfer.fromJson(transferBody(fromAmount: '')), throwsFormatException);
      expect(
        () => AccountTransfer.fromJson(transferBody(transferDate: '2026-02-30')),
        throwsA(anyOf(isA<FormatException>(), isA<ArgumentError>())),
      );
      expect(
        () => TransferPage.fromJson(<String, Object?>{
          'transfers': 'not a list',
          'total': 1,
          'limit': 20,
          'offset': 0,
        }),
        throwsFormatException,
      );

      final TransferPage page = TransferPage.fromJson(<String, Object?>{
        'transfers': <Map<String, Object?>>[
          transferBody(),
          transferBody(id: 'trf-2', docNo: 'TRF-2026-0002'),
        ],
        'total': 2,
        'limit': 20,
        'offset': 0,
      });
      expect(page.transfers, hasLength(2));
      expect(page.total, 2);
      expect(page.limit, 20);
      expect(page.offset, 0);
    });

    test('a create write matches the contract patterns and trims optional text', () {
      final TransferCreateWrite minimal = TransferCreateWrite(
        fromAccountId: 'acc-1',
        toAccountId: 'acc-2',
        fromAmount: ' 125000.00 ',
        transferDate: BusinessDate(2026, 5, 10),
      );
      expect(minimal.toJson(), <String, Object?>{
        'fromAccountId': 'acc-1',
        'toAccountId': 'acc-2',
        'fromAmount': '125000.00',
        'transferDate': '2026-05-10',
      });

      final TransferCreateWrite full = TransferCreateWrite(
        fromAccountId: 'acc-1',
        toAccountId: 'acc-2',
        fromAmount: '125000.00',
        fxRate: ' 13125 ',
        transferDate: BusinessDate(2026, 5, 10),
        note: '  Monthly transfer  ',
      );
      expect(full.toJson(), <String, Object?>{
        'fromAccountId': 'acc-1',
        'toAccountId': 'acc-2',
        'fromAmount': '125000.00',
        'fxRate': '13125',
        'transferDate': '2026-05-10',
        'note': 'Monthly transfer',
      });
      final TransferCreateWrite blankNote = TransferCreateWrite(
        fromAccountId: 'acc-1',
        toAccountId: 'acc-2',
        fromAmount: '10.00',
        transferDate: BusinessDate(2026, 5, 10),
        fxRate: ' ',
        note: '   ',
      );
      expect(blankNote.toJson(), <String, Object?>{
        'fromAccountId': 'acc-1',
        'toAccountId': 'acc-2',
        'fromAmount': '10.00',
        'transferDate': '2026-05-10',
      });

      expect(TransferCreateWrite.amountPattern.hasMatch('125000.50'), isTrue);
      expect(TransferCreateWrite.amountPattern.hasMatch('1234567890123456.12'), isTrue);
      expect(TransferCreateWrite.amountPattern.hasMatch('12.345'), isFalse);
      expect(TransferCreateWrite.amountPattern.hasMatch('.50'), isFalse);
      expect(TransferCreateWrite.amountPattern.hasMatch('-10'), isFalse);
      expect(TransferCreateWrite.ratePattern.hasMatch('12500.123456'), isTrue);
      expect(TransferCreateWrite.ratePattern.hasMatch('12500.1234567'), isFalse);
      expect(TransferCreateWrite.ratePattern.hasMatch('0'), isTrue);
    });

    test('the transfer routes survive the login redirect', () {
      expect(AppRoutes.intendedTarget(AppRoutes.transfers), AppRoutes.transfers);
      expect(AppRoutes.intendedTarget(AppRoutes.transferNew), AppRoutes.transferNew);
      expect(
        AppRoutes.intendedTarget(AppRoutes.transfer('trf-1')),
        '/more/finance/transfers/trf-1',
      );
      expect(AppRoutes.isIntendedPath('/more/finance/transfers/..'), isFalse);
    });
  });

  group('S8.3 conversion and rounding vectors', () {
    test('same currency is one for one with two decimals', () {
      final TransferQuote quote = _quote(
        fromCurrency: 'SYP',
        toCurrency: 'SYP',
        fromAmount: '500000',
      );
      expect(quote.rate, '1.000000');
      expect(quote.toAmount, '500000.00');
      expect(quote.impliedRate, '1.000000');
    });

    test('from the non-base side multiplies by the rate', () {
      final TransferQuote quote = _quote(
        fromCurrency: 'USD',
        toCurrency: 'SYP',
        fromAmount: '100',
        fxRate: '15000',
      );
      expect(quote.rate, '15000.000000');
      expect(quote.toAmount, '1500000.00');
      expect(quote.impliedRate, '15000.000000');
    });

    test('from the base side divides by the rate and rounds half-up to two decimals', () {
      final TransferQuote plain = _quote(
        fromCurrency: 'SYP',
        toCurrency: 'USD',
        fromAmount: '1500000',
        fxRate: '15000',
      );
      expect(plain.rate, '15000.000000');
      expect(plain.toAmount, '100.00');
      expect(plain.impliedRate, '0.000067');

      final TransferQuote halfUp = _quote(
        fromCurrency: 'SYP',
        toCurrency: 'USD',
        fromAmount: '1',
        fxRate: '8',
      );
      expect(halfUp.rate, '8.000000');
      expect(halfUp.toAmount, '0.13');
      expect(halfUp.impliedRate, '0.130000');
    });

    test('multiplying rounds half-up to two decimals and the implied rate to six', () {
      final TransferQuote quote = _quote(
        fromCurrency: 'USD',
        toCurrency: 'SYP',
        fromAmount: '3.33',
        fxRate: '12000.5',
      );
      expect(quote.rate, '12000.500000');
      expect(quote.toAmount, '39961.67');
      expect(quote.impliedRate, '12000.501502');
    });

    test('a zero amount has a zero implied rate', () {
      final TransferQuote quote = _quote(
        fromCurrency: 'USD',
        toCurrency: 'SYP',
        fromAmount: '0',
        fxRate: '15000',
      );
      expect(quote.toAmount, '0.00');
      expect(quote.impliedRate, '0.000000');
    });

    test('missing and non-positive rates are refused', () {
      for (final String? rate in <String?>[null, '', '0', '0.000000']) {
        final TransferQuoteResult result = quoteTransfer(
          fromCurrency: 'USD',
          toCurrency: 'SYP',
          fromAmount: '100',
          baseCurrency: 'SYP',
          fxRate: rate,
        );
        expect(result.isOk, isFalse);
        expect(result.error, TransferQuoteError.missingRate);
      }
    });

    test('a pair with no base side is unsupported', () {
      final TransferQuoteResult result = quoteTransfer(
        fromCurrency: 'EUR',
        toCurrency: 'GBP',
        fromAmount: '100',
        baseCurrency: 'SYP',
        fxRate: '15000',
      );
      expect(result.isOk, isFalse);
      expect(result.error, TransferQuoteError.unsupportedCurrency);
    });

    test('malformed amounts and rates throw instead of guessing', () {
      expect(
        () => quoteTransfer(
          fromCurrency: 'SYP',
          toCurrency: 'USD',
          fromAmount: '12.345',
          baseCurrency: 'SYP',
          fxRate: '12500',
        ),
        throwsFormatException,
      );
      expect(
        () => quoteTransfer(
          fromCurrency: 'SYP',
          toCurrency: 'USD',
          fromAmount: '100',
          baseCurrency: 'SYP',
          fxRate: '12.1234567',
        ),
        throwsFormatException,
      );
    });
  });

  group('TransfersController filters (S8.3)', () {
    test('forwards each filter and clears back to the unfiltered list', () async {
      final FakeTransfers transfers = FakeTransfers();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[transfersRepositoryProvider.overrideWithValue(transfers)],
      );
      addTearDown(container.dispose);
      container.listen(transfersControllerProvider, (_, _) {});
      final TransfersController controller = container.read(transfersControllerProvider.notifier);
      await Future<void>.delayed(Duration.zero);

      expect(transfers.lastLimit, 20);
      expect(transfers.lastOffset, 0);
      expect(container.read(transfersControllerProvider).items, hasLength(2));

      controller.setFromAccount('acc-1');
      await Future<void>.delayed(Duration.zero);
      expect(transfers.lastListFromAccountId, 'acc-1');
      expect(transfers.lastListToAccountId, isNull);
      expect(
        container.read(transfersControllerProvider).items.map((item) => item.transferId),
        <String>['trf-1'],
      );

      controller.setToAccount('acc-2');
      await Future<void>.delayed(Duration.zero);
      expect(transfers.lastListFromAccountId, 'acc-1');
      expect(transfers.lastListToAccountId, 'acc-2');

      controller.setStatus(TransferStatus.voided);
      await Future<void>.delayed(Duration.zero);
      expect(transfers.lastListStatus, TransferStatus.voided);
      expect(container.read(transfersControllerProvider).items, isEmpty);

      controller.setPeriod(BusinessDate(2026, 5, 1), BusinessDate(2026, 5, 9));
      await Future<void>.delayed(Duration.zero);
      expect(transfers.lastFrom?.iso8601, '2026-05-01');
      expect(transfers.lastTo?.iso8601, '2026-05-09');
      expect(transfers.lastListStatus, TransferStatus.voided);

      controller.clearFilters();
      await Future<void>.delayed(Duration.zero);
      expect(transfers.lastListFromAccountId, isNull);
      expect(transfers.lastListToAccountId, isNull);
      expect(transfers.lastListStatus, isNull);
      expect(transfers.lastFrom, isNull);
      expect(transfers.lastTo, isNull);
      expect(container.read(transfersControllerProvider).items, hasLength(2));

      final int calls = transfers.listCalls;
      controller.setFromAccount(null);
      await Future<void>.delayed(Duration.zero);
      expect(transfers.listCalls, calls);
    });
  });

  group('TransfersScreen (S8.3)', () {
    testWidgets('lists transfers with both accounts, both amounts and status', (tester) async {
      final FakeTransfers transfers = FakeTransfers();
      await pumpFinance(tester, transfers: transfers, location: '/more/finance/transfers');

      expect(find.text('Transfers'), findsOneWidget);
      final Finder row1 = find.byKey(const Key('transfer_row_trf-1'));
      final Finder row2 = find.byKey(const Key('transfer_row_trf-2'));
      expect(row1, findsOneWidget);
      expect(row2, findsOneWidget);
      expect(find.descendant(of: row1, matching: find.text('TRF-2026-0001')), findsOneWidget);
      expect(
        find.descendant(
          of: row1,
          matching: find.textContaining(
            'CASH-SYP · Main cashbox → BANK-USD · Bank in USD · 2026-05-09',
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: row1, matching: find.textContaining('125,000.00')),
        findsOneWidget,
      );
      expect(find.descendant(of: row1, matching: find.text('Confirmed')), findsOneWidget);
      expect(find.descendant(of: row2, matching: find.text('TRF-2026-0002')), findsOneWidget);
      expect(
        find.descendant(
          of: row2,
          matching: find.textContaining(
            'BANK-USD · Bank in USD → CASH-SYP · Main cashbox · 2026-05-08',
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: row2, matching: find.textContaining('943,750.00')),
        findsOneWidget,
      );
      expect(find.descendant(of: row2, matching: find.text('Voided')), findsOneWidget);
      expect(tester.getTopLeft(row1).dy, lessThan(tester.getTopLeft(row2).dy));
      expect(find.byKey(const Key('finance_transfer_new')), findsOneWidget);
      expect(transfers.lastListFromAccountId, isNull);
      expect(transfers.lastListToAccountId, isNull);
      expect(transfers.lastListStatus, isNull);
      expect(transfers.lastFrom, isNull);
      expect(transfers.lastTo, isNull);
    });

    testWidgets('filters by account and status, and clears them', (tester) async {
      final FakeTransfers transfers = FakeTransfers();
      await pumpFinance(tester, transfers: transfers, location: '/more/finance/transfers');

      await tester.tap(find.byKey(const Key('finance_transfer_filter_from_account')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CASH-SYP · Main cashbox').last);
      await tester.pumpAndSettle();
      expect(transfers.lastListFromAccountId, 'acc-1');
      expect(find.byKey(const Key('transfer_row_trf-1')), findsOneWidget);
      expect(find.byKey(const Key('transfer_row_trf-2')), findsNothing);
      expect(find.byKey(const Key('finance_transfer_filter_clear')), findsOneWidget);

      await tester.tap(find.byKey(const Key('finance_transfer_filter_clear')));
      await tester.pumpAndSettle();
      expect(transfers.lastListFromAccountId, isNull);
      expect(find.byKey(const Key('transfer_row_trf-2')), findsOneWidget);
      expect(find.byKey(const Key('finance_transfer_filter_clear')), findsNothing);

      await tester.tap(find.byKey(const Key('finance_transfer_filter_VOIDED')));
      await tester.pumpAndSettle();
      expect(transfers.lastListStatus, TransferStatus.voided);
      expect(find.byKey(const Key('transfer_row_trf-2')), findsOneWidget);
      expect(find.byKey(const Key('transfer_row_trf-1')), findsNothing);

      await tester.tap(find.byKey(const Key('finance_transfer_filter_clear')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('finance_transfer_filter_to_account')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('BANK-USD · Bank in USD').last);
      await tester.pumpAndSettle();
      expect(transfers.lastListToAccountId, 'acc-2');
      expect(find.byKey(const Key('transfer_row_trf-1')), findsOneWidget);
      expect(find.byKey(const Key('transfer_row_trf-2')), findsNothing);

      await tester.tap(find.byKey(const Key('finance_transfer_filter_clear')));
      await tester.pumpAndSettle();
      expect(transfers.lastListToAccountId, isNull);
      expect(find.byKey(const Key('transfer_row_trf-1')), findsOneWidget);
    });

    testWidgets('shows the empty state when there are no transfers', (tester) async {
      await pumpFinance(
        tester,
        transfers: FakeTransfers(rows: <Map<String, Object?>>[]),
        location: '/more/finance/transfers',
      );

      expect(find.text('No transfers yet'), findsOneWidget);
      expect(find.text('Record the first transfer to see it here.'), findsOneWidget);
      expect(find.byKey(const Key('finance_transfer_new')), findsOneWidget);
    });

    testWidgets('read-only hides the create action; no finance:read is forbidden', (tester) async {
      final FakeTransfers transfers = FakeTransfers();
      await pumpFinance(
        tester,
        transfers: transfers,
        permissions: const <String>['finance:read'],
        location: '/more/finance/transfers',
      );

      expect(find.byKey(const Key('transfer_row_trf-1')), findsOneWidget);
      expect(find.byKey(const Key('finance_transfer_new')), findsNothing);

      await pumpFinance(
        tester,
        transfers: transfers,
        permissions: const <String>['finance:write'],
        location: '/more/finance/transfers',
      );
      expect(find.text('You do not have permission for this action'), findsOneWidget);
      expect(find.byKey(const Key('transfer_row_trf-1')), findsNothing);
      expect(find.byKey(const Key('finance_transfer_new')), findsNothing);
      expect(find.byKey(const Key('finance_transfer_filter_from_account')), findsNothing);
    });

    testWidgets('a 403 refusal shows the forbidden state', (tester) async {
      final FakeTransfers transfers = FakeTransfers()..listFailure = const ForbiddenFailure();
      await pumpFinance(tester, transfers: transfers, location: '/more/finance/transfers');

      expect(find.text('You do not have permission for this action'), findsOneWidget);
      expect(find.byKey(const Key('transfer_row_trf-1')), findsNothing);
    });

    testWidgets('the accounts screen opens transfers and hides the action without read', (
      tester,
    ) async {
      await pumpFinance(tester, location: '/more/finance');
      expect(find.byKey(const Key('finance_transfers_open')), findsOneWidget);

      await tester.tap(find.byKey(const Key('finance_transfers_open')));
      await tester.pumpAndSettle();
      expect(find.text('Transfers'), findsOneWidget);
      expect(find.byKey(const Key('transfer_row_trf-1')), findsOneWidget);

      await pumpFinance(
        tester,
        permissions: const <String>['finance:write'],
        location: '/more/finance',
      );
      expect(find.byKey(const Key('finance_transfers_open')), findsNothing);
    });

    testWidgets('renders Arabic labels and statuses', (tester) async {
      await pumpFinance(tester, location: '/more/finance/transfers', locale: const Locale('ar'));

      expect(find.text('التحويلات'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('transfer_row_trf-1')),
          matching: find.text('مؤكد'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('transfer_row_trf-2')),
          matching: find.text('ملغى'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('transfer_row_trf-1')), findsOneWidget);
    });
  });

  group('TransferDetailScreen (S8.3)', () {
    testWidgets('shows the full snapshot including note and rate', (tester) async {
      final FakeTransfers transfers = FakeTransfers(
        rows: <Map<String, Object?>>[
          transferBody(
            id: 'trf-full',
            docNo: 'TRF-2026-0777',
            fromAccountId: 'acc-1',
            toAccountId: 'acc-2',
            fromCurrency: 'SYP',
            toCurrency: 'USD',
            fromAmount: '125000.00',
            toAmount: '10.00',
            fxRate: '12500.000000',
            transferDate: '2026-05-09',
            note: 'Diesel top-up',
          ),
        ],
      );
      await pumpFinance(tester, transfers: transfers, location: '/more/finance/transfers');

      await tester.tap(find.byKey(const Key('transfer_row_trf-full')));
      await tester.pumpAndSettle();

      expect(find.text('Transfer details'), findsOneWidget);
      expect(find.byKey(const Key('transfer_detail_trf-full')), findsOneWidget);
      expect(transfers.lastGetId, 'trf-full');
      expect(find.text('TRF-2026-0777'), findsOneWidget);
      expect(find.text('Confirmed'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('transfer_detail_from_account')),
          matching: find.text('CASH-SYP · Main cashbox'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('transfer_detail_to_account')),
          matching: find.text('BANK-USD · Bank in USD'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('transfer_detail_from_amount')),
          matching: find.textContaining('125,000.00'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('transfer_detail_to_amount')),
          matching: find.textContaining('10.00'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('transfer_detail_rate')),
          matching: find.text('12500.000000'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('transfer_detail_date')),
          matching: find.text('2026-05-09'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('transfer_detail_note')),
          matching: find.text('Diesel top-up'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('transfer_detail_voided_at')), findsNothing);
      expect(find.byKey(const Key('transfer_detail_warning')), findsNothing);
    });

    testWidgets('shows voided state and omits null optional fields', (tester) async {
      final FakeTransfers transfers = FakeTransfers(
        rows: <Map<String, Object?>>[
          transferBody(
            id: 'trf-v',
            docNo: 'TRF-2026-0888',
            status: 'VOIDED',
            note: null,
            voidedAt: '2026-05-10T10:00:00.000Z',
          ),
        ],
      );
      await pumpFinance(tester, transfers: transfers, location: '/more/finance/transfers/trf-v');

      expect(find.text('Voided'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('transfer_detail_voided_at')),
          matching: find.text('2026-05-10T10:00:00.000Z'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('transfer_detail_note')), findsNothing);
    });

    testWidgets('a 403 refusal shows the forbidden state', (tester) async {
      final FakeTransfers transfers = FakeTransfers()..getFailure = const ForbiddenFailure();
      await pumpFinance(tester, transfers: transfers, location: '/more/finance/transfers/trf-1');

      expect(find.text('You do not have permission for this action'), findsOneWidget);
      expect(find.byKey(const Key('transfer_detail_trf-1')), findsNothing);
    });

    testWidgets('shows the server deviation warning passed on the route', (tester) async {
      final GoRouter router = await pumpFinance(tester, location: '/more/finance/transfers');

      router.go(
        '/more/finance/transfers/trf-1',
        extra: 'Rate differs from the official rate by 4.2%',
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('transfer_detail_warning')), findsOneWidget);
      expect(find.text('Rate differs from the official rate by 4.2%'), findsOneWidget);
    });
  });

  group('TransferFormScreen (S8.3)', () {
    testWidgets('stops an empty form before the network', (tester) async {
      final FakeTransfers transfers = FakeTransfers();
      await pumpFinance(tester, transfers: transfers, location: '/more/finance/transfers/new');

      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text('Record transfer')),
        findsOneWidget,
      );
      await tester.ensureVisible(find.byKey(const Key('finance_transfer_save')));
      await tester.tap(find.byKey(const Key('finance_transfer_save')));
      await tester.pumpAndSettle();

      expect(transfers.lastCreate, isNull);
      expect(transfers.keys, isEmpty);
      expect(find.text('This field is required.'), findsNWidgets(3));
    });

    testWidgets('cross-currency shows rate, both amounts and implied rate before confirming', (
      tester,
    ) async {
      final FakeTransfers transfers = FakeTransfers();
      await pumpFinance(tester, transfers: transfers, location: '/more/finance/transfers/new');

      await _selectAccount(
        tester,
        'finance_transfer_from_account',
        'CASH-SYP · Main cashbox (SYP)',
      );
      await _selectAccount(tester, 'finance_transfer_to_account', 'BANK-USD · Bank in USD (USD)');

      expect(find.byKey(const Key('finance_transfer_rate')), findsOneWidget);
      expect(find.text('12500'), findsOneWidget);
      expect(find.text('Official rate: 12500'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('finance_transfer_amount')), '1250000');
      await tester.pumpAndSettle();

      final Finder preview = find.byKey(const Key('finance_transfer_preview'));
      expect(preview, findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('finance_transfer_preview_from')),
          matching: find.textContaining('1,250,000.00'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('finance_transfer_preview_to')),
          matching: find.textContaining('100.00'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('finance_transfer_preview_rate')),
          matching: find.text('1 USD = 12500.000000 SYP'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('finance_transfer_preview_implied_rate')),
          matching: find.text('1 SYP = 0.000080 USD'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('finance_transfer_rate_warning')), findsNothing);
    });

    testWidgets('a typed rate that differs from the official rate shows the warning', (
      tester,
    ) async {
      final FakeTransfers transfers = FakeTransfers();
      await pumpFinance(tester, transfers: transfers, location: '/more/finance/transfers/new');

      await _selectAccount(
        tester,
        'finance_transfer_from_account',
        'CASH-SYP · Main cashbox (SYP)',
      );
      await _selectAccount(tester, 'finance_transfer_to_account', 'BANK-USD · Bank in USD (USD)');
      await tester.enterText(find.byKey(const Key('finance_transfer_amount')), '125000');
      await tester.enterText(find.byKey(const Key('finance_transfer_rate')), '13125');
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('finance_transfer_rate_warning')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('finance_transfer_rate_warning')),
          matching: find.text(_deviationSentence),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('finance_transfer_preview_to')),
          matching: find.textContaining('9.52'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('same currency hides the rate and omits fxRate from the body', (tester) async {
      final FakeFinanceAccounts accounts = FakeFinanceAccounts(
        rows: <Map<String, Object?>>[
          financeAccountBody(),
          financeAccountBody(
            id: 'acc-3',
            code: 'BANK-SYP',
            name: 'Bank in SYP',
            type: 'BANK',
            openingBalance: '250000.00',
            isDefault: false,
            balance: '400000.00',
          ),
        ],
      );
      final FakeTransfers transfers = FakeTransfers(
        accountCurrencies: <String, String>{'acc-1': 'SYP', 'acc-3': 'SYP'},
      );
      await pumpFinance(
        tester,
        accounts: accounts,
        transfers: transfers,
        location: '/more/finance/transfers/new',
      );

      await _selectAccount(
        tester,
        'finance_transfer_from_account',
        'CASH-SYP · Main cashbox (SYP)',
      );
      await _selectAccount(tester, 'finance_transfer_to_account', 'BANK-SYP · Bank in SYP (SYP)');

      expect(find.byKey(const Key('finance_transfer_rate')), findsNothing);
      await tester.enterText(find.byKey(const Key('finance_transfer_amount')), '500000');
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const Key('finance_transfer_preview_to')),
          matching: find.textContaining('500,000.00'),
        ),
        findsOneWidget,
      );

      await _submitAndConfirm(tester);

      expect(transfers.keys, hasLength(1));
      final TransferCreateWrite write = transfers.lastCreate!;
      expect(write.fromAccountId, 'acc-1');
      expect(write.toAccountId, 'acc-3');
      expect(write.fromAmount, '500000');
      expect(write.fxRate, isNull);
      expect(write.note, isNull);
      expect(write.toJson().containsKey('fxRate'), isFalse);
      expect(write.toJson().containsKey('note'), isFalse);
      expect(find.text('The transfer was recorded.'), findsOneWidget);
    });

    testWidgets('validates the rate and stops invalid input before the network', (tester) async {
      final FakeTransfers transfers = FakeTransfers();
      await pumpFinance(tester, transfers: transfers, location: '/more/finance/transfers/new');

      await _selectAccount(
        tester,
        'finance_transfer_from_account',
        'CASH-SYP · Main cashbox (SYP)',
      );
      await _selectAccount(tester, 'finance_transfer_to_account', 'BANK-USD · Bank in USD (USD)');
      await tester.enterText(find.byKey(const Key('finance_transfer_amount')), '125000');
      await tester.enterText(find.byKey(const Key('finance_transfer_rate')), '0');
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('finance_transfer_save')));
      await tester.tap(find.byKey(const Key('finance_transfer_save')));
      await tester.pumpAndSettle();

      expect(transfers.lastCreate, isNull);
      expect(find.text('Enter a positive rate of at most six decimals.'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('finance_transfer_rate')), '12.1234567');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('finance_transfer_save')));
      await tester.pumpAndSettle();
      expect(transfers.lastCreate, isNull);
      expect(find.text('Enter a positive rate of at most six decimals.'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('finance_transfer_rate')), '');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('finance_transfer_save')));
      await tester.pumpAndSettle();
      expect(transfers.lastCreate, isNull);
      expect(find.text('Enter an exchange rate for this transfer.'), findsOneWidget);
    });

    testWidgets('double tap and confirm sends once with one key and the exact body', (
      tester,
    ) async {
      final DateTime instant = DateTime.utc(2026, 5, 10, 22, 30);
      final DateTime local = instant.toLocal();
      final String expectedDate = BusinessDate(local.year, local.month, local.day).iso8601;
      final FakeTransfers transfers = FakeTransfers();
      await pumpFinance(
        tester,
        transfers: transfers,
        location: '/more/finance/transfers/new',
        now: instant,
      );

      expect(find.text(expectedDate), findsOneWidget);
      await _fillTransferForm(tester, amount: '125000', note: ' Monthly transfer ');

      await tester.tap(find.byKey(const Key('finance_transfer_save')));
      await tester.tap(find.byKey(const Key('finance_transfer_save')), warnIfMissed: false);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Record this transfer?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('finance_transfer_confirm')));
      await tester.pumpAndSettle();

      expect(transfers.keys, hasLength(1));
      expect(transfers.keys.single, isNotEmpty);
      final TransferCreateWrite write = transfers.lastCreate!;
      expect(write.fromAccountId, 'acc-1');
      expect(write.toAccountId, 'acc-2');
      expect(write.fromAmount, '125000');
      expect(write.fxRate, '12500');
      expect(write.transferDate.iso8601, expectedDate);
      expect(write.note, 'Monthly transfer');
      expect(write.toJson(), <String, Object?>{
        'fromAccountId': 'acc-1',
        'toAccountId': 'acc-2',
        'fromAmount': '125000',
        'fxRate': '12500',
        'transferDate': expectedDate,
        'note': 'Monthly transfer',
      });
      expect(find.text('The transfer was recorded.'), findsOneWidget);
      expect(find.text('Transfer details'), findsOneWidget);
      expect(find.byKey(const Key('transfer_detail_trf-new')), findsOneWidget);
    });

    testWidgets('cancel sends nothing and keeps the form', (tester) async {
      final FakeTransfers transfers = FakeTransfers();
      await pumpFinance(tester, transfers: transfers, location: '/more/finance/transfers/new');

      await _fillTransferForm(tester);
      await _openConfirmDialog(tester);
      expect(find.text('Record this transfer?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(transfers.lastCreate, isNull);
      expect(transfers.keys, isEmpty);
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text('Record transfer')),
        findsOneWidget,
      );
    });

    testWidgets('shows the server warning header on the detail after recording', (tester) async {
      final FakeTransfers transfers = FakeTransfers()
        ..createWarning = 'Rate differs from the official rate by 4.2%';
      await pumpFinance(tester, transfers: transfers, location: '/more/finance/transfers/new');

      await _fillTransferForm(tester);
      await _submitAndConfirm(tester);

      expect(transfers.keys, hasLength(1));
      expect(find.text('Transfer details'), findsOneWidget);
      expect(find.byKey(const Key('transfer_detail_trf-new')), findsOneWidget);
      expect(find.byKey(const Key('transfer_detail_warning')), findsOneWidget);
      expect(find.text('Rate differs from the official rate by 4.2%'), findsOneWidget);
    });

    testWidgets('maps business refusals to catalogue sentences and keeps the form', (tester) async {
      final FakeTransfers vetoed = FakeTransfers()
        ..createFailure = const BusinessFailure('same_account');
      await pumpFinance(tester, transfers: vetoed, location: '/more/finance/transfers/new');

      await _fillTransferForm(tester);
      await _submitAndConfirm(tester);

      expect(find.text('The source and destination accounts are the same'), findsOneWidget);
      expect(vetoed.keys, hasLength(1));
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text('Record transfer')),
        findsOneWidget,
      );

      final FakeTransfers missingRate = FakeTransfers()
        ..createFailure = const BusinessFailure('missing_rate');
      await pumpFinance(tester, transfers: missingRate, location: '/more/finance/transfers/new');

      await _fillTransferForm(tester);
      await _submitAndConfirm(tester);

      expect(find.text('Enter an exchange rate for this transfer.'), findsOneWidget);
      expect(missingRate.keys, hasLength(1));
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text('Record transfer')),
        findsOneWidget,
      );
    });

    testWidgets('without finance:write the save action never writes', (tester) async {
      final FakeTransfers transfers = FakeTransfers();
      await pumpFinance(
        tester,
        transfers: transfers,
        permissions: const <String>['finance:read'],
        location: '/more/finance/transfers/new',
      );

      await _fillTransferForm(tester);
      await tester.tap(find.byKey(const Key('finance_transfer_save')));
      await tester.pumpAndSettle();

      expect(transfers.lastCreate, isNull);
      expect(transfers.keys, isEmpty);
    });

    testWidgets('shows no active accounts and an unsupported currency pair without writing', (
      tester,
    ) async {
      final FakeFinanceAccounts idleAccounts = FakeFinanceAccounts(
        rows: <Map<String, Object?>>[
          financeAccountBody(isActive: false),
          financeAccountBody(id: 'acc-2', code: 'BANK-USD', name: 'Bank in USD', isActive: false),
        ],
      );
      await pumpFinance(tester, accounts: idleAccounts, location: '/more/finance/transfers/new');
      expect(find.text('No active account is available.'), findsOneWidget);
      expect(find.byKey(const Key('finance_transfer_from_account')), findsNothing);
      await tester.ensureVisible(find.byKey(const Key('finance_transfer_save')));
      await tester.tap(find.byKey(const Key('finance_transfer_save')));
      await tester.pumpAndSettle();

      final FakeFinanceAccounts otherCurrencies = FakeFinanceAccounts(
        rows: <Map<String, Object?>>[
          financeAccountBody(
            id: 'acc-eur',
            code: 'CASH-EUR',
            name: 'Euro cashbox',
            currency: 'EUR',
            isDefault: false,
          ),
          financeAccountBody(
            id: 'acc-gbp',
            code: 'CASH-GBP',
            name: 'Pound cashbox',
            currency: 'GBP',
            isDefault: false,
          ),
        ],
      );
      final FakeTransfers transfers = FakeTransfers(
        rows: <Map<String, Object?>>[],
        accountCurrencies: <String, String>{'acc-eur': 'EUR', 'acc-gbp': 'GBP'},
      );
      await pumpFinance(
        tester,
        accounts: otherCurrencies,
        transfers: transfers,
        location: '/more/finance/transfers/new',
      );
      await _selectAccount(
        tester,
        'finance_transfer_from_account',
        'CASH-EUR · Euro cashbox (EUR)',
      );
      await _selectAccount(tester, 'finance_transfer_to_account', 'CASH-GBP · Pound cashbox (GBP)');
      await tester.enterText(find.byKey(const Key('finance_transfer_amount')), '100');
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('finance_transfer_rate')), findsOneWidget);
      expect(find.byKey(const Key('finance_transfer_unsupported_warning')), findsOneWidget);
      expect(find.text('One side of a currency exchange must be the base currency.'), findsWidgets);
      await tester.ensureVisible(find.byKey(const Key('finance_transfer_save')));
      await tester.tap(find.byKey(const Key('finance_transfer_save')));
      await tester.pumpAndSettle();
      expect(transfers.lastCreate, isNull);
      expect(transfers.keys, isEmpty);
    });

    testWidgets('prefills nothing without an official rate and asks for the rate', (tester) async {
      final FakeTransfers transfers = FakeTransfers();
      await pumpFinance(
        tester,
        transfers: transfers,
        rates: const OfficialRates(baseCurrency: 'SYP', rates: <String, String>{}),
        location: '/more/finance/transfers/new',
      );

      await _selectAccount(
        tester,
        'finance_transfer_from_account',
        'CASH-SYP · Main cashbox (SYP)',
      );
      await _selectAccount(tester, 'finance_transfer_to_account', 'BANK-USD · Bank in USD (USD)');

      expect(find.text('No official rate is available; enter one.'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('finance_transfer_amount')), '125000');
      await tester.ensureVisible(find.byKey(const Key('finance_transfer_save')));
      await tester.tap(find.byKey(const Key('finance_transfer_save')));
      await tester.pumpAndSettle();
      expect(transfers.lastCreate, isNull);
      expect(find.text('Enter an exchange rate for this transfer.'), findsOneWidget);
    });
  });
}
