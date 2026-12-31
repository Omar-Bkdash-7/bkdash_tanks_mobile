import 'dart:typed_data';

import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_staff/app/bootstrap.dart';
import 'package:bkdash_staff/features/inventory/application/inventory_providers.dart';
import 'package:bkdash_staff/features/inventory/application/item_image_picker.dart';
import 'package:bkdash_staff/features/inventory/application/item_writes.dart';
import 'package:bkdash_staff/features/inventory/domain/item.dart';
import 'package:bkdash_staff/features/inventory/domain/item_image.dart';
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
  Map<String, Object?>? balance,
  ItemImagePick? pickImage,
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
              initialRow: StockBalance.fromJson(balance ?? balanceRow()),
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
        if (pickImage != null) itemImagePickerProvider.overrideWithValue(pickImage),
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

final Uint8List _pngBytes = Uint8List.fromList(<int>[
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
  0x00,
  0x00,
  0x00,
  0x00,
]);

PickedItemImage _pickedPng() => PickedItemImage(bytes: _pngBytes, contentType: 'image/png');

/// Fills the fields a create needs.
Future<void> _fillCreate(WidgetTester tester, {String barcode = 'TANK-1'}) async {
  await tester.enterText(find.byKey(const Key('inventory_sku')), 'TANK-2000');
  await tester.enterText(find.byKey(const Key('inventory_name')), 'Tank 2000 L');
  await tester.enterText(find.byKey(const Key('inventory_barcode')), barcode);
  await tester.tap(find.byKey(const Key('inventory_unit')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('inventory_unit_PCS')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('inventory_category')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('inventory_category_cat-1')));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.byKey(const Key('inventory_capacity')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('inventory_capacity')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('inventory_capacity_1000')));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.byKey(const Key('inventory_color_Red')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('inventory_color_Red')));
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

    test('an edit never sends a changed item type', () {
      const ItemWrite write = ItemWrite(
        sku: 'TANK-2000',
        type: ItemType.rawMaterial,
        name: 'Tank 2000 L',
        unitCode: 'PCS',
      );
      const ItemIdentity baseline = ItemIdentity(
        sku: 'TANK-2000',
        type: ItemType.finishedGood,
        name: 'Tank 2000 L',
        unitCode: 'PCS',
      );

      expect(write.toPatchJson(baseline), isEmpty);
    });

    test('an image key travels on create, on change and as null when cleared', () {
      const ItemWrite created = ItemWrite(
        sku: 'TANK-2000',
        type: ItemType.finishedGood,
        name: 'Tank 2000 L',
        unitCode: 'PCS',
        imageKey: 'items/new.png',
      );
      expect(created.toCreateJson()['imageKey'], 'items/new.png');

      const ItemIdentity baseline = ItemIdentity(
        sku: 'TANK-1000',
        type: ItemType.finishedGood,
        name: 'Tank 1000 L',
        unitCode: 'PCS',
        imageKey: 'items/old.png',
      );
      const ItemWrite unchanged = ItemWrite(
        sku: 'TANK-1000',
        type: ItemType.finishedGood,
        name: 'Tank 1000 L',
        unitCode: 'PCS',
        imageKey: 'items/old.png',
      );
      expect(unchanged.toPatchJson(baseline), isEmpty);

      const ItemWrite cleared = ItemWrite(
        sku: 'TANK-1000',
        type: ItemType.finishedGood,
        name: 'Tank 1000 L',
        unitCode: 'PCS',
        imageKey: null,
      );
      expect(cleared.toPatchJson(baseline), <String, Object?>{'imageKey': null});
    });

    test('the content type is read from the file signature', () {
      expect(detectItemImageContentType(_pngBytes), 'image/png');
      expect(
        detectItemImageContentType(Uint8List.fromList(<int>[0xFF, 0xD8, 0xFF, 0xE0])),
        'image/jpeg',
      );
      expect(
        detectItemImageContentType(
          Uint8List.fromList(<int>[0x52, 0x49, 0x46, 0x46, 0, 0, 0, 0, 0x57, 0x45, 0x42, 0x50]),
        ),
        'image/webp',
      );
      expect(detectItemImageContentType(Uint8List.fromList(<int>[1, 2, 3, 4])), isNull);
    });
  });

  group('ItemFormScreen', () {
    testWidgets('a create uploads the image, posts the barcode once and keeps one key per write', (
      tester,
    ) async {
      final items = FakeItems();
      await _pumpForm(tester, items: items, pickImage: () async => _pickedPng());
      await _fillCreate(tester);
      await tester.ensureVisible(find.byKey(const Key('inventory_image_pick')));
      await tester.tap(find.byKey(const Key('inventory_image_pick')));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('inventory_save')));
      await tester.tap(find.byKey(const Key('inventory_save')));
      await tester.pumpAndSettle();

      expect(items.lastUploadBytes, _pngBytes);
      expect(items.lastCreate?.sku, 'TANK-2000');
      expect(items.lastCreate?.barcode, 'TANK-1');
      expect(items.lastCreate?.unitCode, 'PCS');
      expect(items.lastCreate?.categoryId, 'cat-1');
      expect(items.lastCreate?.tankSpec?.capacityLiters, 1000);
      expect(items.lastCreate?.tankSpec?.color, 'Red');
      expect(items.lastCreate?.imageKey, 'items/test-image.png');
      expect(items.keys, hasLength(2));
      expect(find.text('items'), findsOneWidget, reason: 'it returns to the list');
    });

    testWidgets('a create without an image is refused locally', (tester) async {
      final items = FakeItems();
      await _pumpForm(tester, items: items);
      await _fillCreate(tester);

      await tester.ensureVisible(find.byKey(const Key('inventory_save')));
      await tester.tap(find.byKey(const Key('inventory_save')));
      await tester.pumpAndSettle();

      expect(items.lastCreate, isNull);
      expect(items.keys, isEmpty);
      expect(find.text('Choose an image for the item.'), findsOneWidget);
      expect(find.text('items'), findsNothing, reason: 'the form stays open');
    });

    testWidgets('a category size shows its barrel count and fills the capacity', (tester) async {
      final items = FakeItems();
      await _pumpForm(tester, items: items);

      await tester.enterText(find.byKey(const Key('inventory_sku')), 'TANK-2000');
      await tester.enterText(find.byKey(const Key('inventory_name')), 'Tank 2000 L');
      await tester.tap(find.byKey(const Key('inventory_unit')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('inventory_unit_PCS')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('inventory_category')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('inventory_category_cat-1')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('inventory_capacity_500')), findsNothing);
      await tester.ensureVisible(find.byKey(const Key('inventory_capacity')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('inventory_capacity')));
      await tester.pumpAndSettle();
      expect(find.text('500 liters (2.5 barrels)'), findsOneWidget);
      expect(find.text('1000 liters (5 barrels)'), findsOneWidget);
      await tester.tap(find.byKey(const Key('inventory_capacity_500')));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const Key('inventory_capacity')),
          matching: find.text('500 liters (2.5 barrels)'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('the tank color offers the four fixed options', (tester) async {
      final items = FakeItems();
      await _pumpForm(tester, items: items);

      await tester.ensureVisible(find.byKey(const Key('inventory_color_Red')));
      await tester.pumpAndSettle();
      for (final label in <String>['Red', 'White', 'Black', 'Gray']) {
        expect(find.text(label), findsOneWidget);
      }
    });

    testWidgets('a create uploads the picked image first and attaches its key', (tester) async {
      final items = FakeItems();
      await _pumpForm(tester, items: items, pickImage: () async => _pickedPng());
      await _fillCreate(tester);

      await tester.ensureVisible(find.byKey(const Key('inventory_image_pick')));
      await tester.tap(find.byKey(const Key('inventory_image_pick')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('inventory_image_remove')), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('inventory_save')));
      await tester.tap(find.byKey(const Key('inventory_save')));
      await tester.pumpAndSettle();

      expect(items.lastUploadBytes, _pngBytes);
      expect(items.lastUploadContentType, 'image/png');
      expect(items.uploadIdempotencyKey, isNotNull);
      expect(items.lastCreate?.imageKey, 'items/test-image.png');
      expect(items.keys, hasLength(2));
    });

    testWidgets('a picked file that is not a supported image is refused locally', (tester) async {
      final items = FakeItems();
      await _pumpForm(
        tester,
        items: items,
        pickImage: () async =>
            PickedItemImage(bytes: Uint8List.fromList(<int>[1, 2, 3, 4]), contentType: null),
      );
      await _fillCreate(tester);

      await tester.ensureVisible(find.byKey(const Key('inventory_image_pick')));
      await tester.tap(find.byKey(const Key('inventory_image_pick')));
      await tester.pumpAndSettle();

      expect(find.text('Choose a JPEG, PNG or WebP image.'), findsOneWidget);
      expect(find.byKey(const Key('inventory_image_remove')), findsNothing);
    });

    testWidgets('a failed upload stops the item write', (tester) async {
      final items = FakeItems()
        ..uploadFailure = const BusinessFailure('service_unavailable', message: 'storage down');
      await _pumpForm(tester, items: items, pickImage: () async => _pickedPng());
      await _fillCreate(tester);

      await tester.ensureVisible(find.byKey(const Key('inventory_image_pick')));
      await tester.tap(find.byKey(const Key('inventory_image_pick')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('inventory_save')));
      await tester.tap(find.byKey(const Key('inventory_save')));
      await tester.pumpAndSettle();

      expect(items.lastUploadBytes, _pngBytes);
      expect(items.lastCreate, isNull);
      expect(items.keys, hasLength(1));
      expect(find.text('items'), findsNothing);
    });

    testWidgets('removing the current image without a replacement is refused', (tester) async {
      final items = FakeItems();
      await _pumpForm(
        tester,
        items: items,
        location: '/inventory/items/i-1/edit',
        balance: balanceRow(
          imageKey: 'items/old.png',
          imageUrl: 'https://media.example/items/old.png',
        ),
      );

      await tester.ensureVisible(find.byKey(const Key('inventory_image_remove')));
      await tester.tap(find.byKey(const Key('inventory_image_remove')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('inventory_save')));
      await tester.tap(find.byKey(const Key('inventory_save')));
      await tester.pumpAndSettle();

      expect(items.lastUpdate, isNull);
      expect(items.keys, isEmpty);
      expect(find.text('Choose an image for the item.'), findsOneWidget);
      expect(find.text('items'), findsNothing, reason: 'the form stays open');
    });

    testWidgets('replacing the current image uploads it and patches the new key', (tester) async {
      final items = FakeItems();
      await _pumpForm(
        tester,
        items: items,
        pickImage: () async => _pickedPng(),
        location: '/inventory/items/i-1/edit',
        balance: balanceRow(
          imageKey: 'items/old.png',
          imageUrl: 'https://media.example/items/old.png',
        ),
      );

      await tester.ensureVisible(find.byKey(const Key('inventory_image_pick')));
      await tester.tap(find.byKey(const Key('inventory_image_pick')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('inventory_save')));
      await tester.tap(find.byKey(const Key('inventory_save')));
      await tester.pumpAndSettle();

      expect(items.lastUploadBytes, _pngBytes);
      expect(items.lastUpdate?.imageKey, 'items/test-image.png');
      final Map<String, Object?> patch = items.lastUpdate!.toPatchJson(items.lastBaseline!);
      expect(patch['imageKey'], 'items/test-image.png');
      expect(items.keys, hasLength(2));
    });

    testWidgets('editing disables the item type chips and never patches the type', (tester) async {
      final items = FakeItems();
      await _pumpForm(
        tester,
        items: items,
        location: '/inventory/items/i-1/edit',
        balance: balanceRow(
          imageKey: 'items/old.png',
          imageUrl: 'https://media.example/items/old.png',
        ),
      );

      final ChoiceChip rawChip = tester.widget<ChoiceChip>(
        find.byKey(const Key('inventory_type_RAW_MATERIAL')),
      );
      expect(rawChip.onSelected, isNull);
      final ChoiceChip finishedChip = tester.widget<ChoiceChip>(
        find.byKey(const Key('inventory_type_FINISHED_GOOD')),
      );
      expect(finishedChip.selected, isTrue);
      expect(finishedChip.onSelected, isNull);

      await tester.enterText(find.byKey(const Key('inventory_name')), 'Tank renamed');
      await tester.ensureVisible(find.byKey(const Key('inventory_save')));
      await tester.tap(find.byKey(const Key('inventory_save')));
      await tester.pumpAndSettle();

      final Map<String, Object?> patch = items.lastUpdate!.toPatchJson(items.lastBaseline!);
      expect(patch['name'], 'Tank renamed');
      expect(patch.containsKey('type'), isFalse);
    });

    testWidgets('a retry after a failed write reuses the uploaded image and its key', (
      tester,
    ) async {
      final items = FakeItems()
        ..writeFailure = const BusinessFailure('duplicate_barcode', message: 'taken');
      await _pumpForm(tester, items: items, pickImage: () async => _pickedPng());
      await _fillCreate(tester);
      await tester.ensureVisible(find.byKey(const Key('inventory_image_pick')));
      await tester.tap(find.byKey(const Key('inventory_image_pick')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('inventory_save')));
      await tester.tap(find.byKey(const Key('inventory_save')));
      await tester.pumpAndSettle();

      expect(find.text('This barcode is already used by another item.'), findsOneWidget);
      expect(items.uploadCalls, 1);
      final String uploadKey = items.uploadIdempotencyKey!;
      expect(items.keys, <String>[uploadKey]);

      items.writeFailure = null;
      await tester.enterText(find.byKey(const Key('inventory_barcode')), 'TANK-2');
      await tester.ensureVisible(find.byKey(const Key('inventory_save')));
      await tester.tap(find.byKey(const Key('inventory_save')));
      await tester.pumpAndSettle();

      expect(items.uploadCalls, 1, reason: 'the failed write must not upload a second image');
      expect(items.lastCreate?.imageKey, 'items/test-image.png');
      expect(items.keys, hasLength(2));
      expect(items.keys.first, uploadKey);
      expect(items.keys.last, isNot(uploadKey));
      expect(find.text('items'), findsOneWidget);
    });

    testWidgets('a duplicate barcode lands under the barcode field', (tester) async {
      final items = FakeItems()
        ..writeFailure = const BusinessFailure('duplicate_barcode', message: 'taken');
      await _pumpForm(tester, items: items, pickImage: () async => _pickedPng());
      await _fillCreate(tester);
      await tester.ensureVisible(find.byKey(const Key('inventory_image_pick')));
      await tester.tap(find.byKey(const Key('inventory_image_pick')));
      await tester.pumpAndSettle();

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

    testWidgets('unit and category options follow the item type and reset incompatible choices', (
      tester,
    ) async {
      await _pumpForm(tester, items: FakeItems());

      // Finished goods offer PCS and tank categories.
      await tester.tap(find.byKey(const Key('inventory_unit')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('inventory_unit_PCS')), findsOneWidget);
      expect(find.byKey(const Key('inventory_unit_KG')), findsNothing);
      await tester.tap(find.byKey(const Key('inventory_unit_PCS')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('inventory_category')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('inventory_category_cat-1')), findsOneWidget);
      expect(find.byKey(const Key('inventory_category_cat-3')), findsNothing);
      await tester.tap(find.byKey(const Key('inventory_category_cat-1')));
      await tester.pumpAndSettle();

      // Raw materials offer KG and raw-material categories.
      await tester.tap(find.byKey(const Key('inventory_type_RAW_MATERIAL')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('inventory_unit')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('inventory_unit_KG')), findsOneWidget);
      expect(find.byKey(const Key('inventory_unit_PCS')), findsNothing);
      await tester.tap(find.byKey(const Key('inventory_unit_KG')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('inventory_category')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('inventory_category_cat-3')), findsOneWidget);
      expect(find.byKey(const Key('inventory_category_cat-1')), findsNothing);
      await tester.tap(find.byKey(const Key('inventory_category_cat-3')));
      await tester.pumpAndSettle();

      // A type change clears the incompatible unit and category.
      await tester.tap(find.byKey(const Key('inventory_type_FINISHED_GOOD')));
      await tester.pumpAndSettle();
      expect(find.text('No category'), findsOneWidget);
      expect(find.textContaining('Kilogram'), findsNothing);
      await tester.tap(find.byKey(const Key('inventory_category')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('inventory_category_cat-1')), findsOneWidget);
      expect(find.byKey(const Key('inventory_category_cat-3')), findsNothing);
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
      await _pumpForm(
        tester,
        items: items,
        location: '/inventory/items/i-1/edit',
        balance: balanceRow(
          imageKey: 'items/old.png',
          imageUrl: 'https://media.example/items/old.png',
        ),
      );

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
