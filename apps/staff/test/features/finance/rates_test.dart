import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_staff/app/routes.dart';
import 'package:bkdash_staff/features/finance/application/rates_controller.dart';
import 'package:bkdash_staff/features/finance/domain/exchange_rate.dart';
import 'package:bkdash_staff/features/sales/application/official_rates.dart';
import 'package:bkdash_staff/features/sales/data/exchange_rates_repository.dart';
import 'package:bkdash_staff/features/sales/domain/official_rates.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/finance_harness.dart';

Future<void> _wait() async {
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
}

String _fieldText(WidgetTester tester, Key key) {
  final EditableText editable = tester.widget<EditableText>(
    find.descendant(of: find.byKey(key), matching: find.byType(EditableText)),
  );
  return editable.controller.text;
}

Future<void> _openConfirm(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const Key('finance_rate_save')));
  await tester.tap(find.byKey(const Key('finance_rate_save')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _select(WidgetTester tester, String key, String label) async {
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

void main() {
  group('S8.4 exchange-rate domain', () {
    test('parses the current, snapshot and history rows strictly', () {
      final ExchangeRateSnapshot snapshot = ExchangeRateSnapshot.fromJson(rateSnapshotBody());
      expect(snapshot.currency, 'USD');
      expect(snapshot.rate, '12500');
      expect(snapshot.effectiveAt.toUtc(), DateTime.utc(2026, 1, 1));

      final ExchangeRateRecord record = ExchangeRateRecord.fromJson(
        rateHistoryBody(id: 'rate-7', rate: '13000'),
      );
      expect(record.id, 'rate-7');
      expect(record.currency, 'USD');
      expect(record.rate, '13000');
      expect(record.effectiveAt.toUtc(), DateTime.utc(2026, 1, 1));

      final CurrentRates current = CurrentRates.fromJson(<String, Object?>{
        'baseCurrency': 'SYP',
        'rates': <Map<String, Object?>>[rateSnapshotBody()],
      });
      expect(current.baseCurrency, 'SYP');
      expect(current.rateOf('USD'), '12500');
      expect(current.rateOf('SYP'), isNull);
      expect(current.rateOf('EUR'), isNull);
      expect(current.snapshotOf('USD')?.rate, '12500');

      final RateHistoryPage page = RateHistoryPage.fromJson(<String, Object?>{
        'baseCurrency': 'SYP',
        'rates': <Map<String, Object?>>[rateHistoryBody()],
        'nextCursor': null,
      });
      expect(page.rates.single.id, 'rate-1');
      expect(page.nextCursor, isNull);
    });

    test('fails loudly on contract breaks', () {
      expect(
        () => ExchangeRateSnapshot.fromJson(<String, Object?>{'currency': 'USD', 'rate': '1'}),
        throwsFormatException,
      );
      expect(
        () => ExchangeRateSnapshot.fromJson(rateSnapshotBody(currency: 'usd')),
        throwsFormatException,
      );
      expect(
        () => ExchangeRateSnapshot.fromJson(rateSnapshotBody(rate: '')),
        throwsFormatException,
      );
      expect(
        () => ExchangeRateSnapshot.fromJson(rateSnapshotBody(effectiveAt: 'not a date')),
        throwsFormatException,
      );
      expect(
        () => ExchangeRateRecord.fromJson(Map<String, Object?>.of(rateHistoryBody())..remove('id')),
        throwsFormatException,
      );
      expect(
        () => CurrentRates.fromJson(<String, Object?>{'baseCurrency': 'SYP', 'rates': 'x'}),
        throwsFormatException,
      );
      expect(
        () => RateHistoryPage.fromJson(<String, Object?>{
          'baseCurrency': 'SYP',
          'rates': <Map<String, Object?>>[rateHistoryBody()],
        }),
        throwsFormatException,
      );
      expect(
        () => RateHistoryPage.fromJson(<String, Object?>{
          'baseCurrency': 'SYP',
          'rates': <Map<String, Object?>>[rateHistoryBody()],
          'nextCursor': '',
        }),
        throwsFormatException,
      );
    });

    test('the write body mirrors the contract and sends no note', () {
      final RateWrite blank = RateWrite(currency: ' usd ', rate: ' 12500 ');
      expect(blank.toJson(), <String, Object?>{'currency': 'USD', 'rate': '12500'});
      expect(blank.toJson().containsKey('note'), isFalse);
      expect(blank.toJson().containsKey('effectiveAt'), isFalse);

      final RateWrite dated = RateWrite(
        currency: 'USD',
        rate: '13000.50',
        effectiveAt: DateTime.parse('2026-05-10T12:00:00+03:00'),
      );
      expect(dated.toJson(), <String, Object?>{
        'currency': 'USD',
        'rate': '13000.50',
        'effectiveAt': '2026-05-10T09:00:00.000Z',
      });

      expect(RateWrite.currencyPattern.hasMatch('USD'), isTrue);
      expect(RateWrite.currencyPattern.hasMatch('usd'), isFalse);
      expect(RateWrite.currencyPattern.hasMatch('US'), isFalse);
      expect(RateWrite.ratePattern.hasMatch('12500.123456'), isTrue);
      expect(RateWrite.ratePattern.hasMatch('123456789012.123456'), isTrue);
      expect(RateWrite.ratePattern.hasMatch('12500.1234567'), isFalse);
      expect(RateWrite.ratePattern.hasMatch('-5'), isFalse);
      expect(RateWrite.ratePattern.hasMatch('0'), isTrue);
      expect(() => RateWrite(currency: 'US', rate: '12500').toJson(), throwsFormatException);
      expect(() => RateWrite(currency: 'USD', rate: '12.1.2').toJson(), throwsFormatException);
    });

    test('the rate routes are signed-in and safe deep-link targets', () {
      expect(AppRoutes.signedInOnly, containsAll(<String>[AppRoutes.rates, AppRoutes.rateNew]));
      expect(AppRoutes.intendedOnly, containsAll(<String>[AppRoutes.rates, AppRoutes.rateNew]));
      expect(AppRoutes.intendedTarget(AppRoutes.rates), AppRoutes.rates);
      expect(AppRoutes.intendedTarget(AppRoutes.rateNew), AppRoutes.rateNew);
    });
  });

  group('RatesController', () {
    test('the first load reads current rates and the first history page', () async {
      final FakeRates source = FakeRates();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[ratesRepositoryProvider.overrideWithValue(source)],
      );
      addTearDown(container.dispose);
      container.listen(ratesControllerProvider, (_, _) {});
      await _wait();

      final RatesState state = container.read(ratesControllerProvider);
      expect(state.loaded, isTrue);
      expect(state.loading, isFalse);
      expect(state.current.baseCurrency, 'SYP');
      expect(state.current.rateOf('USD'), '12500');
      expect(state.history.single.id, 'rate-1');
      expect(state.failure, isNull);
      expect(source.currentCalls, 1);
      expect(source.historyCalls, 1);
      expect(source.lastLimit, 50);
      expect(source.lastCursor, isNull);
    });

    test('load more follows the cursor, de-duplicates ids and keeps the page', () async {
      final FakeRates source = FakeRates(
        pageSize: 1,
        historyRows: <Map<String, Object?>>[
          rateHistoryBody(id: 'r-1', rate: '12500'),
          rateHistoryBody(id: 'r-2', rate: '13000', effectiveAt: '2026-02-01T00:00:00.000Z'),
        ],
      );
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[ratesRepositoryProvider.overrideWithValue(source)],
      );
      addTearDown(container.dispose);
      container.listen(ratesControllerProvider, (_, _) {});
      await _wait();

      expect(container.read(ratesControllerProvider).history.map((row) => row.id), <String>['r-1']);
      expect(container.read(ratesControllerProvider).hasMore, isTrue);

      await container.read(ratesControllerProvider.notifier).loadMore();
      final RatesState state = container.read(ratesControllerProvider);
      expect(state.history.map((row) => row.id), <String>['r-1', 'r-2']);
      expect(state.hasMore, isFalse);
      expect(state.loadingMore, isFalse);
      expect(source.lastCursor, 'cursor-1');
      expect(source.lastLimit, 50);

      // A duplicate id from a later page never shows twice.
      final FakeRates duplicate = FakeRates(
        pageSize: 2,
        historyRows: <Map<String, Object?>>[
          rateHistoryBody(id: 'r-1'),
          rateHistoryBody(id: 'r-1'),
          rateHistoryBody(id: 'r-2'),
        ],
      );
      final ProviderContainer second = ProviderContainer(
        overrides: <Override>[ratesRepositoryProvider.overrideWithValue(duplicate)],
      );
      addTearDown(second.dispose);
      second.listen(ratesControllerProvider, (_, _) {});
      await _wait();
      await second.read(ratesControllerProvider.notifier).loadMore();
      expect(second.read(ratesControllerProvider).history.map((row) => row.id), <String>[
        'r-1',
        'r-2',
      ]);
      expect(second.read(ratesControllerProvider).hasMore, isFalse);
    });

    test('a load-more failure keeps the rows and cursor for a retry', () async {
      final FakeRates source = FakeRates(
        pageSize: 1,
        historyRows: <Map<String, Object?>>[
          rateHistoryBody(id: 'r-1'),
          rateHistoryBody(id: 'r-2', effectiveAt: '2026-02-01T00:00:00.000Z'),
        ],
        moreFailure: const BusinessFailure('boom'),
      );
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[ratesRepositoryProvider.overrideWithValue(source)],
      );
      addTearDown(container.dispose);
      container.listen(ratesControllerProvider, (_, _) {});
      await _wait();

      await container.read(ratesControllerProvider.notifier).loadMore();
      RatesState state = container.read(ratesControllerProvider);
      expect(state.history, hasLength(1));
      expect(state.hasMore, isTrue);
      expect(state.moreFailure, isA<BusinessFailure>());
      expect(state.loadingMore, isFalse);

      source.moreFailure = null;
      await container.read(ratesControllerProvider.notifier).loadMore();
      state = container.read(ratesControllerProvider);
      expect(state.history.map((row) => row.id), <String>['r-1', 'r-2']);
      expect(state.moreFailure, isNull);
    });

    test('a forbidden answer is a forbidden state, not a generic failure', () async {
      final FakeRates source = FakeRates(currentFailure: const ForbiddenFailure());
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[ratesRepositoryProvider.overrideWithValue(source)],
      );
      addTearDown(container.dispose);
      container.listen(ratesControllerProvider, (_, _) {});
      await _wait();

      final RatesState state = container.read(ratesControllerProvider);
      expect(state.forbidden, isTrue);
      expect(state.loaded, isFalse);
      expect(state.failure, isA<ForbiddenFailure>());
    });

    test('a new rate invalidates the official rates and refreshes the screen', () async {
      final FakeRates source = FakeRates();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          ratesRepositoryProvider.overrideWithValue(source),
          exchangeRatesRepositoryProvider.overrideWithValue(source.official),
        ],
      );
      addTearDown(container.dispose);
      container.listen(ratesControllerProvider, (_, _) {});
      container.listen(officialRatesProvider, (_, _) {});
      await _wait();

      expect((await container.read(officialRatesProvider.future)).rateOf('USD'), '12500');

      final ExchangeRateSnapshot created = await container
          .read(rateWritesProvider)
          .create(
            const RateWrite(currency: 'USD', rate: '13500'),
            idempotencyKey: 'rate-key',
          );
      await _wait();

      expect(created.currency, 'USD');
      expect(created.rate, '13500');
      expect(source.setCalls, 1);
      expect(source.keys, <String>['rate-key']);
      expect((await container.read(officialRatesProvider.future)).rateOf('USD'), '13500');
      final RatesState state = container.read(ratesControllerProvider);
      expect(state.current.rateOf('USD'), '13500');
      expect(state.history.first.id, 'rate-new-1');
      expect(state.history.first.rate, '13500');
    });
  });

  group('Official rates', () {
    test('officialRatesValue reads loaded data and treats loading or error as empty', () {
      const OfficialRates rates = OfficialRates(
        baseCurrency: 'SYP',
        rates: <String, String>{'USD': '12500'},
      );

      expect(officialRatesValue(const AsyncData<OfficialRates>(rates)), same(rates));
      expect(officialRatesValue(const AsyncLoading<OfficialRates>()), same(OfficialRates.empty));
      expect(
        officialRatesValue(AsyncError<OfficialRates>(const NetworkFailure(), StackTrace.empty)),
        same(OfficialRates.empty),
      );
    });

    for (final AppFailure failure in <AppFailure>[
      const ForbiddenFailure(),
      const NetworkFailure(),
    ]) {
      test('officialRatesProvider treats ${failure.code} as no official rates', () async {
        final ProviderContainer container = ProviderContainer(
          overrides: <Override>[
            exchangeRatesRepositoryProvider.overrideWithValue(_FailingRates(failure)),
          ],
        );
        addTearDown(container.dispose);
        container.listen(officialRatesProvider, (_, _) {});

        expect(await container.read(officialRatesProvider.future), same(OfficialRates.empty));
      });
    }
  });

  group('RatesScreen', () {
    testWidgets('shows the current rate, the history and the add action', (tester) async {
      final FakeRates source = FakeRates(
        historyRows: <Map<String, Object?>>[
          rateHistoryBody(
            id: 'rate-future',
            rate: '13000',
            effectiveAt: '2026-06-01T00:00:00.000Z',
          ),
          rateHistoryBody(id: 'rate-1', rate: '12500'),
        ],
      );
      await pumpFinance(
        tester,
        location: '/more/finance/rates',
        rateSource: source,
        permissions: const <String>['finance:read', 'rates:write'],
      );

      expect(find.text('Current rates'), findsOneWidget);
      expect(find.text('Base currency'), findsOneWidget);
      expect(find.text('1 USD = 12500 SYP'), findsNWidgets(2));
      expect(find.text('1 USD = 13000 SYP'), findsOneWidget);
      expect(find.text('Scheduled'), findsOneWidget);
      expect(find.textContaining('Effective from'), findsNWidgets(3));
      expect(find.byKey(const Key('finance_rate_current_USD')), findsOneWidget);
      expect(find.byKey(const Key('finance_rate_row_rate-future')), findsOneWidget);
      expect(find.byKey(const Key('finance_rate_new')), findsOneWidget);
    });

    testWidgets('without rates:write the screen stays read-only', (tester) async {
      await pumpFinance(
        tester,
        location: '/more/finance/rates',
        permissions: const <String>['finance:read'],
      );

      expect(find.byKey(const Key('finance_rate_new')), findsNothing);
      expect(find.text('1 USD = 12500 SYP'), findsWidgets);
      expect(find.byKey(const Key('finance_rate_history_empty')), findsNothing);
    });

    testWidgets('the accounts screen opens exchange rates', (tester) async {
      await pumpFinance(
        tester,
        location: '/more/finance',
        permissions: const <String>['finance:read', 'rates:write'],
      );

      expect(find.byKey(const Key('finance_rates_open')), findsOneWidget);
      await tester.tap(find.byKey(const Key('finance_rates_open')));
      await tester.pumpAndSettle();

      expect(find.text('Current rates'), findsOneWidget);
      expect(find.byKey(const Key('finance_current_rates')), findsOneWidget);
    });

    testWidgets('a forbidden answer shows the forbidden state', (tester) async {
      final FakeRates source = FakeRates(currentFailure: const ForbiddenFailure());
      await pumpFinance(
        tester,
        location: '/more/finance/rates',
        rateSource: source,
        permissions: const <String>['finance:read', 'rates:write'],
      );

      expect(find.byType(BkdForbiddenState), findsOneWidget);
      expect(find.byKey(const Key('finance_rate_new')), findsNothing);
    });

    testWidgets('load more asks for the next cursor page', (tester) async {
      final FakeRates source = FakeRates(
        pageSize: 1,
        historyRows: <Map<String, Object?>>[
          rateHistoryBody(id: 'rate-1'),
          rateHistoryBody(id: 'rate-2', rate: '13000', effectiveAt: '2026-02-01T00:00:00.000Z'),
        ],
      );
      await pumpFinance(
        tester,
        location: '/more/finance/rates',
        rateSource: source,
        permissions: const <String>['finance:read'],
      );

      expect(find.byKey(const Key('finance_rate_row_rate-1')), findsOneWidget);
      expect(find.byKey(const Key('finance_rate_row_rate-2')), findsNothing);
      await tester.ensureVisible(find.byKey(const Key('finance_rate_load_more')));
      await tester.tap(find.byKey(const Key('finance_rate_load_more')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('finance_rate_row_rate-2')), findsOneWidget);
      expect(find.byKey(const Key('finance_rate_load_more')), findsNothing);
      expect(source.lastCursor, 'cursor-1');
    });

    testWidgets('an empty history shows its empty state', (tester) async {
      final FakeRates source = FakeRates(historyRows: <Map<String, Object?>>[]);
      await pumpFinance(
        tester,
        location: '/more/finance/rates',
        rateSource: source,
        permissions: const <String>['finance:read'],
      );

      expect(find.text('No rates recorded yet.'), findsOneWidget);
      expect(find.byKey(const Key('finance_rate_load_more')), findsNothing);
    });

    testWidgets('Arabic labels render the localized title', (tester) async {
      await pumpFinance(
        tester,
        location: '/more/finance/rates',
        permissions: const <String>['finance:read'],
        locale: const Locale('ar'),
      );

      expect(find.text('أسعار الصرف'), findsOneWidget);
      expect(find.text('1 USD = 12500 SYP'), findsWidgets);
    });
  });

  group('RateFormScreen', () {
    testWidgets('prefills the official rate, confirms once and sends one keyed body', (
      tester,
    ) async {
      final FakeRates source = FakeRates();
      await pumpFinance(
        tester,
        location: '/more/finance/rates/new',
        rateSource: source,
        permissions: const <String>['finance:read', 'rates:write'],
      );

      expect(_fieldText(tester, const Key('finance_rate_value')), '12500');
      expect(find.text('Current official rate: 12500'), findsOneWidget);
      expect(find.text('Effective date: 2026-05-10'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('finance_rate_value')), '13000.50');
      await tester.pump();
      await tester.ensureVisible(find.byKey(const Key('finance_rate_save')));
      await tester.tap(find.byKey(const Key('finance_rate_save')));
      await tester.tap(find.byKey(const Key('finance_rate_save')), warnIfMissed: false);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Record this exchange rate?'), findsOneWidget);
      expect(
        find.text('This rate will be used for new documents from its effective date.'),
        findsOneWidget,
      );
      expect(source.setCalls, 0);

      await tester.tap(find.byKey(const Key('finance_rate_confirm')));
      await tester.pumpAndSettle();

      expect(source.setCalls, 1);
      expect(source.keys, hasLength(1));
      expect(source.keys.single, isNotEmpty);
      final RateWrite write = source.lastWrite!;
      expect(write.currency, 'USD');
      expect(write.rate, '13000.50');
      expect(write.effectiveAt, isNull);
      expect(write.toJson(), <String, Object?>{'currency': 'USD', 'rate': '13000.50'});
      expect(find.text('The exchange rate was recorded.'), findsOneWidget);
      expect(find.text('1 USD = 13000.50 SYP'), findsWidgets);
      expect(find.byKey(const Key('finance_current_rates')), findsOneWidget);
    });

    testWidgets('cancel sends nothing and keeps the form', (tester) async {
      final FakeRates source = FakeRates();
      await pumpFinance(
        tester,
        location: '/more/finance/rates/new',
        rateSource: source,
        permissions: const <String>['finance:read', 'rates:write'],
      );

      await tester.enterText(find.byKey(const Key('finance_rate_value')), '13000');
      await tester.pump();
      await _openConfirm(tester);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(source.setCalls, 0);
      expect(find.byKey(const Key('finance_rate_save')), findsOneWidget);
      expect(find.text('Record exchange rate'), findsWidgets);
    });

    testWidgets('validates empty, zero and over-precise rates before the network', (tester) async {
      final FakeRates source = FakeRates();
      await pumpFinance(
        tester,
        location: '/more/finance/rates/new',
        rateSource: source,
        permissions: const <String>['finance:read', 'rates:write'],
      );

      await tester.enterText(find.byKey(const Key('finance_rate_value')), '');
      await tester.tap(find.byKey(const Key('finance_rate_save')));
      await tester.pumpAndSettle();
      expect(find.text('Enter a rate.'), findsOneWidget);
      expect(source.setCalls, 0);

      await tester.enterText(find.byKey(const Key('finance_rate_value')), '0');
      await tester.tap(find.byKey(const Key('finance_rate_save')));
      await tester.pumpAndSettle();
      expect(find.text('Enter a positive rate of at most six decimals.'), findsOneWidget);
      expect(source.setCalls, 0);

      await tester.enterText(find.byKey(const Key('finance_rate_value')), '1.1234567');
      await tester.tap(find.byKey(const Key('finance_rate_save')));
      await tester.pumpAndSettle();
      expect(find.text('Enter a positive rate of at most six decimals.'), findsOneWidget);
      expect(source.setCalls, 0);
      expect(find.text('Record this exchange rate?'), findsNothing);
    });

    testWidgets('a chosen future date travels as an effectiveAt instant', (tester) async {
      final FakeRates source = FakeRates();
      await pumpFinance(
        tester,
        location: '/more/finance/rates/new',
        rateSource: source,
        permissions: const <String>['finance:read', 'rates:write'],
      );

      await tester.enterText(find.byKey(const Key('finance_rate_value')), '13000');
      await tester.tap(find.byKey(const Key('finance_rate_effective_date')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('15').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('Effective date: 2026-05-15'), findsOneWidget);

      await _openConfirm(tester);
      await tester.tap(find.byKey(const Key('finance_rate_confirm')));
      await tester.pumpAndSettle();

      expect(source.setCalls, 1);
      expect(source.lastWrite!.effectiveAt, DateTime(2026, 5, 15).toUtc());
    });

    testWidgets('a user without rates:write gets no form on the create route', (tester) async {
      final FakeRates source = FakeRates();
      await pumpFinance(
        tester,
        location: '/more/finance/rates/new',
        rateSource: source,
        permissions: const <String>['finance:read'],
      );

      expect(find.byType(BkdForbiddenState), findsOneWidget);
      expect(find.byKey(const Key('finance_rate_value')), findsNothing);
      expect(find.byKey(const Key('finance_rate_save')), findsNothing);
      expect(source.setCalls, 0);
    });

    testWidgets('a base_currency refusal keeps the form and shows the catalogue sentence', (
      tester,
    ) async {
      final FakeRates source = FakeRates(setFailure: const BusinessFailure('base_currency'));
      await pumpFinance(
        tester,
        location: '/more/finance/rates/new',
        rateSource: source,
        permissions: const <String>['finance:read', 'rates:write'],
      );

      await tester.enterText(find.byKey(const Key('finance_rate_value')), '13000');
      await tester.pump();
      await _openConfirm(tester);
      await tester.tap(find.byKey(const Key('finance_rate_confirm')));
      await tester.pumpAndSettle();

      expect(source.setCalls, 1);
      expect(find.text('The base currency has no exchange rate'), findsOneWidget);
      expect(find.byKey(const Key('finance_rate_save')), findsOneWidget);
      expect(find.text('Record exchange rate'), findsWidgets);
    });

    testWidgets('a new rate propagates to a new transfer document', (tester) async {
      final FakeRates source = FakeRates();
      final GoRouter router = await pumpFinance(
        tester,
        location: '/more/finance/rates/new',
        rateSource: source,
        permissions: const <String>['finance:read', 'rates:write'],
      );

      await tester.enterText(find.byKey(const Key('finance_rate_value')), '13000');
      await tester.pump();
      await _openConfirm(tester);
      await tester.tap(find.byKey(const Key('finance_rate_confirm')));
      await tester.pumpAndSettle();
      expect(source.setCalls, 1);

      router.go('/more/finance/transfers/new');
      await tester.pumpAndSettle();
      await _select(tester, 'finance_transfer_from_account', 'CASH-SYP · Main cashbox (SYP)');
      await _select(tester, 'finance_transfer_to_account', 'BANK-USD · Bank in USD (USD)');

      expect(_fieldText(tester, const Key('finance_transfer_rate')), '13000');
      expect(find.text('Official rate: 13000'), findsOneWidget);
    });
  });
}

final class _FailingRates implements ExchangeRatesSource {
  const _FailingRates(this.failure);

  final AppFailure failure;

  @override
  Future<OfficialRates> current() async => throw failure;
}
