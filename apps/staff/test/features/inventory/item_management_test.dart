import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_staff/app/bootstrap.dart';
import 'package:bkdash_staff/features/inventory/application/inventory_providers.dart';
import 'package:bkdash_staff/features/inventory/application/item_writes.dart';
import 'package:bkdash_staff/features/inventory/domain/item.dart';
import 'package:bkdash_staff/features/inventory/domain/item_write.dart';
import 'package:bkdash_staff/features/inventory/domain/stock.dart';
import 'package:bkdash_staff/features/inventory/presentation/item_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/inventory_fakes.dart';
import '../../support/staff_harness.dart';

Future<GoRouter> _pumpForm(
  WidgetTester tester, {
  required FakeItems items,
  FakeStock? stock,
  FakeReference? reference,
  String location = '/inventory/items/new',
  List<String> permissions = const <String>['inventory:read', 'inventory:adjust'],
}) async {
  tester.view.physicalSize = const Size(900, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final AuthModule module = staffAuthModule(session: staffSession(permissions: permissions));
  addTearDown(module.dispose);
  await module.controller.restore();

  final GoRouter router = GoRouter(
    initialLocation: location,
    routes: <RouteBase>[
      GoRoute(
        path: '/inventory',
        builder: (context, state) => const Scaffold(body: Text('items')),
        routes: <RouteBase>[
          GoRoute(path: 'items/new', builder: (context, state) => const ItemFormScreen()),
          GoRoute(
            path: 'items/:itemId/edit',
            // The form needs the balance row the caller opened: the contract
            // cannot read one item by id.
            builder: (context, state) => ItemFormScreen(
              itemId: state.pathParameters['itemId']!,
              initialRow: StockBalance.fromJson(balanceRow()),
            ),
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
        itemsRepositoryProvider.overrideWithValue(items),
        stockRepositoryProvider.overrideWithValue(stock ?? FakeStock()),
        referenceRepositoryProvider.overrideWithValue(reference ?? FakeReference()),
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
  return router;
}

/// Fills the fields a create needs.
Future<void> _fillCreate(WidgetTester tester, {String barcode = 'TANK-1'}) async {
  await tester.enterText(find.byKey(const Key('inventory_sku')), 'TANK-2000');
  await tester.enterText(find.byKey(const Key('inventory_name')), 'Tank 2000 L');
  await tester.enterText(find.byKey(const Key('inventory_barcode')), barcode);
  await tester.tap(find.byKey(const Key('inventory_unit')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('inventory_unit_PCS')));
  await tester.pumpAndSettle();
}

void main() {
  group('ItemWrite', () {
    test('a create sends the set fields and omits the empty ones', () {
      const ItemWrite write = ItemWrite(
        sku: 'TANK-2000',
        type: ItemType.finishedGood,
        name: 'Tank 2000 L',
        unitCode: 'PCS',
        barcode: ' ',
      );

      final Map<String, Object?> body = write.toCreateJson();
      expect(body['sku'], 'TANK-2000');
      expect(body['type'], 'FINISHED_GOOD');
      expect(body.containsKey('barcode'), isFalse);
      expect(body.containsKey('description'), isFalse);
      expect(body.containsKey('tankSpec'), isFalse);
    });

    test('a finished-good create carries the required tank spec', () {
      const ItemWrite write = ItemWrite(
        sku: 'TANK-2000',
        type: ItemType.finishedGood,
        name: 'Tank 2000 L',
        unitCode: 'PCS',
        tankSpec: TankSpecWrite(
          capacityLiters: 2000,
          shape: TankShape.verticalCylinder,
          color: 'blue',
          layers: 2,
          weightKg: '120.50',
        ),
      );

      final Map<String, Object?> body = write.toCreateJson();
      expect(body['tankSpec'], <String, Object?>{
        'capacityLiters': 2000,
        'shape': 'VERTICAL_CYLINDER',
        'color': 'blue',
        'layers': 2,
        'weightKg': '120.50',
      });
    });

    test('an edit sends only what differs, never an empty field', () {
      const ItemWrite write = ItemWrite(
        sku: 'TANK-2000',
        type: ItemType.finishedGood,
        name: 'Tank 2000 L',
        unitCode: 'PCS',
        minStockLevel: '',
      );
      const ItemIdentity baseline = ItemIdentity(
        sku: 'TANK-2000',
        type: ItemType.finishedGood,
        name: 'Tank 1000 L',
        unitCode: 'PCS',
      );

      expect(write.toPatchJson(baseline), <String, Object?>{'name': 'Tank 2000 L'});
    });
  });

  group('ItemFormScreen', () {
    testWidgets('a create posts the barcode once and keeps one key', (tester) async {
      final items = FakeItems();
      await _pumpForm(tester, items: items);
      await _fillCreate(tester);

      await tester.ensureVisible(find.byKey(const Key('inventory_save')));
      await tester.tap(find.byKey(const Key('inventory_save')));
      await tester.pumpAndSettle();

      expect(items.lastCreate?.sku, 'TANK-2000');
      expect(items.lastCreate?.barcode, 'TANK-1');
      expect(items.lastCreate?.unitCode, 'PCS');
      expect(items.keys, hasLength(1));
      expect(find.text('items'), findsOneWidget, reason: 'it returns to the list');
    });

    testWidgets('a duplicate barcode lands under the barcode field', (tester) async {
      final items = FakeItems()
        ..writeFailure = const BusinessFailure('duplicate_barcode', message: 'taken');
      await _pumpForm(tester, items: items);
      await _fillCreate(tester);

      await tester.ensureVisible(find.byKey(const Key('inventory_save')));
      await tester.tap(find.byKey(const Key('inventory_save')));
      await tester.pumpAndSettle();

      expect(find.text('This barcode is already used by another item.'), findsOneWidget);
      expect(find.text('items'), findsNothing, reason: 'the form stays open');
    });

    testWidgets('an archived category is not offered', (tester) async {
      await _pumpForm(tester, items: FakeItems());

      await tester.tap(find.byKey(const Key('inventory_category')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('inventory_category_cat-1')), findsOneWidget);
      expect(find.byKey(const Key('inventory_category_cat-2')), findsNothing);
    });

    testWidgets('an invalid SKU stops the write before the request', (tester) async {
      final items = FakeItems();
      await _pumpForm(tester, items: items);

      await tester.enterText(find.byKey(const Key('inventory_sku')), 'bad sku!');
      await tester.enterText(find.byKey(const Key('inventory_name')), 'Tank');
      await tester.ensureVisible(find.byKey(const Key('inventory_save')));
      await tester.tap(find.byKey(const Key('inventory_save')));
      await tester.pumpAndSettle();

      expect(items.lastCreate, isNull);
      expect(find.text('1 to 40 letters, digits, dot, dash or underscore'), findsOneWidget);
    });

    testWidgets('the form without inventory:adjust is the forbidden state', (tester) async {
      await _pumpForm(tester, items: FakeItems(), permissions: const <String>['inventory:read']);

      expect(find.byKey(const Key('inventory_sku')), findsNothing);
      expect(find.text('You do not have permission for this action'), findsOneWidget);
    });

    testWidgets('a lost race offers the conflict sheet, then reloads', (tester) async {
      final items = FakeItems()
        ..writeFailure = const ConflictFailure(ConflictReason.versionConflict, message: 'changed');
      await _pumpForm(tester, items: items, location: '/inventory/items/i-1/edit');

      await tester.enterText(find.byKey(const Key('inventory_name')), 'Tank renamed');
      await tester.ensureVisible(find.byKey(const Key('inventory_save')));
      await tester.tap(find.byKey(const Key('inventory_save')));
      // The save stays in flight behind the sheet, so its spinner never settles.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('The document changed'), findsOneWidget);
      await tester.tap(find.text('Reload'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('items'), findsOneWidget);
    });
  });

  group('categories', () {
    test('a create carries the name and one key', () async {
      final reference = FakeReference();
      final container = ProviderContainer(
        overrides: <Override>[referenceRepositoryProvider.overrideWithValue(reference)],
      );
      addTearDown(container.dispose);

      final ItemCategory created = await container
          .read(categoryWritesProvider)
          .create(const CategoryWrite(name: 'Hoses'), idempotencyKey: 'key-1');

      expect(created.name, 'Hoses');
      expect(reference.lastCategory?.name, 'Hoses');
    });
  });
}
