import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:bkdash_staff/app/bootstrap.dart';
import 'package:bkdash_staff/features/inventory/application/inventory_providers.dart';
import 'package:bkdash_staff/features/inventory/application/stocktake_controller.dart';
import 'package:bkdash_staff/features/inventory/data/stocktake_draft_store.dart';
import 'package:bkdash_staff/features/inventory/domain/stock_adjustment.dart';
import 'package:bkdash_staff/features/inventory/presentation/stocktake_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/inventory_fakes.dart';
import '../../support/staff_harness.dart';

StocktakeLine _line({String itemId = 'i-1', String systemQty = '10'}) => StocktakeLine(
  itemId: itemId,
  sku: 'TANK-1000',
  name: 'Tank 1000 L',
  unitCode: 'PCS',
  systemQty: Quantity.parse(systemQty),
);

ProviderContainer _container({
  FakeItems? items,
  FakeStock? stock,
  FakeAdjustments? adjustments,
  MemoryStocktakeDraftStore? store,
}) {
  final container = ProviderContainer(
    overrides: <Override>[
      itemsRepositoryProvider.overrideWithValue(items ?? FakeItems()),
      stockRepositoryProvider.overrideWithValue(stock ?? FakeStock()),
      adjustmentsRepositoryProvider.overrideWithValue(adjustments ?? FakeAdjustments()),
      stocktakeDraftStoreProvider.overrideWithValue(store ?? MemoryStocktakeDraftStore()),
      inventoryUserIdProvider.overrideWithValue('staff-1'),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  group('the local draft', () {
    test('every change reaches the device, so a kill loses nothing', () async {
      final store = MemoryStocktakeDraftStore();
      final container = _container(store: store);
      container.listen(stocktakeControllerProvider, (_, _) {});
      await _settle();

      container
          .read(stocktakeControllerProvider.notifier)
          .addLine(_line(), counted: Quantity.parse('8'));
      await _settle();

      expect(store.records['staff-1']?.lines, hasLength(1));
      expect(store.records['staff-1']?.lines.single.countedQty, Quantity.parse('8'));
    });

    test('a new launch resumes the stored count', () async {
      final store = MemoryStocktakeDraftStore()
        ..records['staff-1'] = StocktakeDraftRecord(
          lines: <StocktakeLine>[_line()],
          reason: 'monthly',
        );
      final container = _container(store: store);
      container.listen(stocktakeControllerProvider, (_, _) {});
      await _settle();

      final StocktakeState state = container.read(stocktakeControllerProvider);
      expect(state.lines, hasLength(1));
      expect(state.restored, isTrue);
      expect(state.reason, 'monthly');
    });

    test('discarding the local count clears the device record', () async {
      final store = MemoryStocktakeDraftStore();
      final container = _container(store: store);
      container.listen(stocktakeControllerProvider, (_, _) {});
      await _settle();

      container.read(stocktakeControllerProvider.notifier).addLine(_line());
      await _settle();
      await container.read(stocktakeControllerProvider.notifier).discard();

      expect(store.records, isEmpty);
      expect(container.read(stocktakeControllerProvider).lines, isEmpty);
    });
  });

  group('the count', () {
    test('a scan adds the item with the system quantity and the count', () async {
      final container = _container();
      container.listen(stocktakeControllerProvider, (_, _) {});
      await _settle();

      final ScanResult result = await container
          .read(stocktakeControllerProvider.notifier)
          .scan('TANK-1000', quantity: Quantity.parse('2'));

      expect(result, isA<ScanMatched>());
      final StocktakeState state = container.read(stocktakeControllerProvider);
      expect(state.lines.single.itemId, 'i-1');
      expect(state.lines.single.systemQty, Quantity.parse('10'));
      expect(state.lines.single.countedQty, Quantity.parse('2'));
      expect(state.lines.single.difference, Quantity.parse('-8'));
    });

    test('a term that matches nothing is reported, not guessed', () async {
      final container = _container(items: FakeItems(rows: <Map<String, Object?>>[]));
      container.listen(stocktakeControllerProvider, (_, _) {});
      await _settle();

      final ScanResult result = await container
          .read(stocktakeControllerProvider.notifier)
          .scan('999999');

      expect(result, isA<ScanUnknown>());
      expect(container.read(stocktakeControllerProvider).lines, isEmpty);
    });

    test('the summary counts the increases and the decreases', () async {
      final container = _container();
      container.listen(stocktakeControllerProvider, (_, _) {});
      await _settle();
      final controller = container.read(stocktakeControllerProvider.notifier);

      controller.addLine(_line(itemId: 'i-1'), counted: Quantity.parse('12'));
      controller.addLine(_line(itemId: 'i-2'), counted: Quantity.parse('7'));

      final StocktakeState state = container.read(stocktakeControllerProvider);
      expect(state.increaseCount, 1);
      expect(state.decreaseCount, 1);
      expect(state.totalIncrease, Quantity.parse('2'));
      expect(state.totalDecrease, Quantity.parse('-3'));
    });
  });

  group('the server draft', () {
    test('a save creates the draft with the counted quantities as strings', () async {
      final adjustments = FakeAdjustments();
      final container = _container(adjustments: adjustments);
      container.listen(stocktakeControllerProvider, (_, _) {});
      await _settle();
      final controller = container.read(stocktakeControllerProvider.notifier);
      controller.addLine(_line(), counted: Quantity.parse('8'));

      final StockAdjustment saved = await controller.saveDraft(idempotencyKey: 'key-1');

      expect(saved.docNo, 'ADJ-NEW');
      expect(adjustments.lastCreate?.type, AdjustmentType.stocktake);
      expect(adjustments.lastCreate?.lines.single.toJson()['countedQty'], '8');
      expect(adjustments.keys, <String>['key-1']);
      expect(container.read(stocktakeControllerProvider).adjustmentId, 'a-new');
    });

    test('a confirmation needs a saved draft', () async {
      final container = _container();
      container.listen(stocktakeControllerProvider, (_, _) {});
      await _settle();
      container.read(stocktakeControllerProvider.notifier).addLine(_line());

      expect(
        () => container.read(stocktakeControllerProvider.notifier).confirm(idempotencyKey: 'k'),
        throwsA(isA<BusinessFailure>()),
      );
    });

    test('a second save patches with the version the draft was read at', () async {
      final adjustments = FakeAdjustments();
      final container = _container(adjustments: adjustments);
      container.listen(stocktakeControllerProvider, (_, _) {});
      await _settle();
      final controller = container.read(stocktakeControllerProvider.notifier);
      controller.addLine(_line(), counted: Quantity.parse('8'));
      await controller.saveDraft(idempotencyKey: 'key-1');

      await controller.saveDraft(idempotencyKey: 'key-2');

      expect(adjustments.lastUpdate?.expectedVersion, 1);
      expect(adjustments.keys, <String>['key-1', 'key-2']);
    });

    test('a lost race stays in the state as a conflict', () async {
      final adjustments = FakeAdjustments()
        ..rows = <Map<String, Object?>>[adjustmentRow()]
        ..conflict = true;
      final container = _container(adjustments: adjustments);
      container.listen(stocktakeControllerProvider, (_, _) {});
      await _settle();
      final controller = container.read(stocktakeControllerProvider.notifier);
      controller.addLine(_line(), counted: Quantity.parse('8'));
      await controller.saveDraft(idempotencyKey: 'key-1');

      await expectLater(
        controller.saveDraft(idempotencyKey: 'key-2'),
        throwsA(isA<ConflictFailure>()),
      );

      expect(container.read(stocktakeControllerProvider).failure, isA<ConflictFailure>());
    });

    test('a cancel sends its reason and one key', () async {
      final adjustments = FakeAdjustments();
      final container = _container(adjustments: adjustments);
      container.listen(stocktakeControllerProvider, (_, _) {});
      await _settle();
      final controller = container.read(stocktakeControllerProvider.notifier);
      controller.addLine(_line(), counted: Quantity.parse('8'));
      await controller.saveDraft(idempotencyKey: 'key-1');

      await controller.cancel(reason: 'wrong date', idempotencyKey: 'key-2');

      expect(adjustments.cancelReason, 'wrong date');
      expect(adjustments.keys.last, 'key-2');
    });
  });

  group('StocktakeScreen', () {
    Future<void> pump(WidgetTester tester, FakeAdjustments adjustments) async {
      tester.view.physicalSize = const Size(900, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final AuthModule module = staffAuthModule(
        session: staffSession(permissions: const <String>['inventory:read', 'inventory:adjust']),
      );
      addTearDown(module.dispose);
      await module.controller.restore();

      final GoRouter router = GoRouter(
        initialLocation: '/inventory/stocktakes/new',
        routes: <RouteBase>[
          GoRoute(
            path: '/inventory',
            builder: (context, state) => const Scaffold(body: Text('items')),
            routes: <RouteBase>[
              GoRoute(path: 'stocktakes/new', builder: (context, state) => const StocktakeScreen()),
              GoRoute(
                path: 'stocktakes/:adjustmentId',
                builder: (context, state) => const Scaffold(body: Text('detail')),
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            authModuleProvider.overrideWithValue(module),
            itemsRepositoryProvider.overrideWithValue(FakeItems()),
            stockRepositoryProvider.overrideWithValue(FakeStock()),
            adjustmentsRepositoryProvider.overrideWithValue(adjustments),
            stocktakeDraftStoreProvider.overrideWithValue(MemoryStocktakeDraftStore()),
            systemConfigProvider.overrideWith((ref) async => staffTestConfig()),
          ],
          child: MaterialApp.router(
            theme: BkdTheme.light(brand: BkdBrand.staff),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('confirming shows the summary, then one final confirmation', (tester) async {
      final adjustments = FakeAdjustments();
      await pump(tester, adjustments);

      await tester.enterText(find.byKey(const Key('stocktake_scan')), 'TANK-1000');
      await tester.tap(find.byKey(const Key('stocktake_scan_add')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('stocktake_count_i-1')), '8');
      await tester.pumpAndSettle();

      expect(find.textContaining('Difference'), findsOneWidget);
      expect(find.text('-2'), findsWidgets);

      await tester.tap(find.byKey(const Key('stocktake_confirm')));
      await tester.pumpAndSettle();

      // The summary first: nothing is applied yet.
      expect(find.text('Review the count'), findsOneWidget);
      expect(adjustments.confirmedId, isNull);

      await tester.tap(find.byKey(const Key('stocktake_summary_continue')));
      await tester.pumpAndSettle();

      // Then the final confirmation.
      expect(find.text('Apply this count?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('stocktake_confirm_final')));
      await tester.pumpAndSettle();

      expect(adjustments.confirmedId, isNotNull);
      expect(find.text('detail'), findsOneWidget);
    });
  });
}
