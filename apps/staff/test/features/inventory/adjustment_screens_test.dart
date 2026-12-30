import 'dart:typed_data';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_staff/features/inventory/application/item_image_picker.dart';
import 'package:bkdash_staff/features/inventory/domain/item.dart';
import 'package:bkdash_staff/features/inventory/domain/item_write.dart';
import 'package:bkdash_staff/features/inventory/domain/stock_adjustment.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/inventory_fakes.dart';
import '../../support/inventory_harness.dart';

final Uint8List _categoryPngBytes = Uint8List.fromList(<int>[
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

PickedItemImage _pickedCategoryPng() =>
    PickedItemImage(bytes: _categoryPngBytes, contentType: 'image/png');

void main() {
  group('AdjustmentsScreen', () {
    testWidgets('renders a document per row and pages by status', (tester) async {
      final adjustments = FakeAdjustments(
        rows: <Map<String, Object?>>[
          adjustmentRow(id: 'a-1', docNo: 'ADJ-1'),
          adjustmentRow(id: 'a-2', docNo: 'ADJ-2', status: 'CONFIRMED'),
        ],
      );
      await pumpInventory(tester, location: '/inventory/stocktakes', adjustments: adjustments);

      expect(find.text('Stock adjustments'), findsOneWidget);
      expect(find.text('ADJ-1'), findsOneWidget);
      expect(find.text('ADJ-2'), findsOneWidget);
      expect(find.text('Draft'), findsWidgets);
      expect(find.text('Confirmed'), findsWidgets);

      await tester.tap(find.widgetWithText(FilterChip, 'Confirmed'));
      await tester.pumpAndSettle();

      expect(adjustments.lastStatus, AdjustmentStatus.confirmed);

      await tester.tap(find.widgetWithText(FilterChip, 'Cancelled'));
      await tester.pumpAndSettle();

      expect(adjustments.lastStatus, AdjustmentStatus.cancelled);
      expect(
        tester.widget<FilterChip>(find.widgetWithText(FilterChip, 'Cancelled')).selected,
        isTrue,
      );
      expect(
        tester.widget<FilterChip>(find.widgetWithText(FilterChip, 'Confirmed')).selected,
        isFalse,
      );
    });

    testWidgets('the new-stocktake action opens the counting loop', (tester) async {
      await pumpInventory(tester, location: '/inventory/stocktakes');

      expect(find.byKey(const Key('stocktake_new')), findsOneWidget);
      await tester.tap(find.byKey(const Key('stocktake_new')));
      await tester.pumpAndSettle();

      expect(find.text('new stocktake'), findsOneWidget);
    });

    testWidgets('a row opens its document', (tester) async {
      await pumpInventory(tester, location: '/inventory/stocktakes');

      await tester.tap(find.byKey(const Key('adjustment_a-1')));
      await tester.pumpAndSettle();

      expect(find.text('monthly count'), findsOneWidget);
      expect(find.text('Tank 1000 L · TANK-1000'), findsOneWidget);
    });

    testWidgets('without inventory:adjust the list is forbidden and has no new action', (
      tester,
    ) async {
      await pumpInventory(
        tester,
        location: '/inventory/stocktakes',
        permissions: const <String>['inventory:read'],
      );

      expect(find.text('You do not have permission for this action'), findsOneWidget);
      expect(find.byKey(const Key('stocktake_new')), findsNothing);
    });
  });

  group('AdjustmentDetailScreen', () {
    testWidgets('renders the document, its line labels and both totals', (tester) async {
      await pumpInventory(tester, location: '/inventory/stocktakes/a-1');

      expect(find.text('monthly count'), findsOneWidget);
      expect(find.text('Tank 1000 L · TANK-1000'), findsOneWidget);
      expect(find.text('System quantity'), findsOneWidget);
      expect(find.text('Counted'), findsOneWidget);
      expect(find.text('0 increases'), findsOneWidget);
      expect(find.text('1 decreases'), findsOneWidget);
    });

    testWidgets('confirm asks a final question, then applies once and leaves', (tester) async {
      final adjustments = FakeAdjustments();
      await pumpInventory(tester, location: '/inventory/stocktakes/a-1', adjustments: adjustments);

      await tester.tap(find.byKey(const Key('adjustment_confirm')));
      await tester.pumpAndSettle();

      expect(find.text('Apply this count?'), findsOneWidget);
      expect(adjustments.confirmedId, isNull, reason: 'nothing applies before the final tap');

      await tester.tap(find.byKey(const Key('adjustment_confirm_final')));
      await tester.pumpAndSettle();

      expect(adjustments.confirmedId, 'a-1');
      expect(adjustments.keys, hasLength(1));
      expect(find.text('Stock adjustments'), findsOneWidget);
    });

    testWidgets('cancel takes a reason and sends it with one key', (tester) async {
      final adjustments = FakeAdjustments();
      await pumpInventory(tester, location: '/inventory/stocktakes/a-1', adjustments: adjustments);

      await tester.tap(find.byKey(const Key('adjustment_cancel')));
      await tester.pumpAndSettle();

      expect(find.text('Cancel the draft'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'wrong date');
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(FilledButton, 'Cancel'),
        ),
      );
      await tester.pumpAndSettle();

      expect(adjustments.cancelledId, 'a-1');
      expect(adjustments.cancelReason, 'wrong date');
      expect(adjustments.keys, hasLength(1));
    });

    testWidgets('a confirmed document offers no action', (tester) async {
      await pumpInventory(
        tester,
        location: '/inventory/stocktakes/a-1',
        adjustments: FakeAdjustments(
          rows: <Map<String, Object?>>[adjustmentRow(status: 'CONFIRMED')],
        ),
      );

      expect(find.byKey(const Key('adjustment_confirm')), findsNothing);
      expect(find.byKey(const Key('adjustment_cancel')), findsNothing);
      expect(find.text('Confirmed'), findsWidgets);
    });

    testWidgets('without inventory:adjust a draft is read only', (tester) async {
      await pumpInventory(
        tester,
        location: '/inventory/stocktakes/a-1',
        permissions: const <String>['inventory:read'],
      );

      expect(find.byKey(const Key('adjustment_confirm')), findsNothing);
      expect(find.byKey(const Key('adjustment_cancel')), findsNothing);
      expect(find.text('Tank 1000 L · TANK-1000'), findsOneWidget);
    });
  });

  group('CategoriesScreen', () {
    testWidgets('renders the active categories with sizes and admin actions', (tester) async {
      await pumpInventory(tester, location: '/inventory/categories');

      expect(find.text('Categories'), findsOneWidget);
      expect(find.text('Tanks'), findsOneWidget);
      expect(find.byKey(const Key('category_cat-1')), findsOneWidget);
      expect(find.byKey(const Key('category_cat-2')), findsNothing);
      expect(find.text('500 liters (2.5 barrels) · 1000 liters (5 barrels)'), findsOneWidget);
      expect(find.byKey(const Key('category_edit_cat-1')), findsOneWidget);
      expect(find.byKey(const Key('category_delete_cat-1')), findsOneWidget);
    });

    testWidgets('an edit sends the new name, sizes and sort order', (tester) async {
      final reference = FakeReference();
      await pumpInventory(tester, location: '/inventory/categories', reference: reference);

      await tester.tap(find.byKey(const Key('category_edit_cat-1')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('category_name')), 'Tanks updated');
      await tester.enterText(find.byKey(const Key('category_sizes')), '750, 200, 750');
      await tester.tap(find.byKey(const Key('category_save')));
      await tester.pumpAndSettle();

      expect(reference.lastUpdateId, 'cat-1');
      expect(reference.lastUpdate?.name, 'Tanks updated');
      expect(reference.lastUpdate?.sizes, <int>[200, 750]);
      expect(reference.lastUpdate?.sortOrder, 1);
      expect(find.text('Category updated'), findsOneWidget);
    });

    testWidgets('a delete asks first, then removes the category', (tester) async {
      final reference = FakeReference();
      await pumpInventory(tester, location: '/inventory/categories', reference: reference);

      await tester.tap(find.byKey(const Key('category_delete_cat-1')));
      await tester.pumpAndSettle();
      expect(find.text('Delete Tanks? Items that still use it refuse the delete.'), findsOneWidget);
      await tester.tap(find.byKey(const Key('category_delete_confirm')));
      await tester.pumpAndSettle();

      expect(reference.lastDeleteId, 'cat-1');
      expect(find.text('Category deleted'), findsOneWidget);
    });

    testWidgets('a delete refused because items use the category shows the reason', (tester) async {
      final reference = FakeReference()
        ..deleteFailure = const BusinessFailure('category_in_use', message: 'used');
      await pumpInventory(tester, location: '/inventory/categories', reference: reference);

      await tester.tap(find.byKey(const Key('category_delete_cat-1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('category_delete_confirm')));
      await tester.pumpAndSettle();

      expect(find.text('The category is still used by items'), findsOneWidget);
    });

    testWidgets('a new category with a picture uploads it first and attaches its key', (
      tester,
    ) async {
      final reference = FakeReference();
      await pumpInventory(
        tester,
        location: '/inventory/categories',
        reference: reference,
        pickImage: () async => _pickedCategoryPng(),
      );

      await tester.tap(find.byKey(const Key('inventory_category_new')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('category_name')), 'Hoses');
      await tester.ensureVisible(find.byKey(const Key('category_image_pick')));
      await tester.tap(find.byKey(const Key('category_image_pick')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('category_save')));
      await tester.tap(find.byKey(const Key('category_save')));
      await tester.pumpAndSettle();

      expect(reference.lastUploadBytes, _categoryPngBytes);
      expect(reference.lastUploadContentType, 'image/png');
      expect(reference.lastCategory?.imageKey, 'categories/test-image.png');
      expect(find.text('Category created'), findsOneWidget);
    });

    testWidgets('a new category saves the chosen item type', (tester) async {
      final reference = FakeReference();
      await pumpInventory(tester, location: '/inventory/categories', reference: reference);

      await tester.tap(find.byKey(const Key('inventory_category_new')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('category_name')), 'Red material');
      await tester.ensureVisible(find.byKey(const Key('category_type_RAW_MATERIAL')));
      await tester.tap(find.byKey(const Key('category_type_RAW_MATERIAL')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('category_save')));
      await tester.tap(find.byKey(const Key('category_save')));
      await tester.pumpAndSettle();

      expect(reference.lastCategory?.itemType, ItemType.rawMaterial);
      expect(find.text('Category created'), findsOneWidget);
    });

    testWidgets('a create asks for a name and sends it once', (tester) async {
      final reference = FakeReference();
      await pumpInventory(tester, location: '/inventory/categories', reference: reference);

      await tester.tap(find.byKey(const Key('inventory_category_new')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('category_name')), 'Hoses');
      await tester.tap(find.byKey(const Key('category_save')));
      await tester.pumpAndSettle();

      expect(reference.lastCategory?.name, 'Hoses');
      expect(find.text('Category created'), findsOneWidget);
    });

    testWidgets('an empty name is refused before the write', (tester) async {
      final reference = FakeReference();
      await pumpInventory(tester, location: '/inventory/categories', reference: reference);

      await tester.tap(find.byKey(const Key('inventory_category_new')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('category_save')));
      await tester.pumpAndSettle();

      expect(find.text('The name is required.'), findsOneWidget);
      expect(reference.lastCategory, isNull);
    });

    testWidgets('without inventory:adjust the screen has no create action', (tester) async {
      await pumpInventory(
        tester,
        location: '/inventory/categories',
        permissions: const <String>['inventory:read'],
      );

      expect(find.byKey(const Key('inventory_category_new')), findsNothing);
      expect(find.byKey(const Key('category_edit_cat-1')), findsNothing);
      expect(find.byKey(const Key('category_delete_cat-1')), findsNothing);
      expect(find.text('Tanks'), findsOneWidget);
    });

    testWidgets('an unreadable list shows the error and retries', (tester) async {
      await pumpInventory(
        tester,
        location: '/inventory/categories',
        reference: FakeReference(categoriesUnreadable: true),
      );

      expect(find.text('no inventory:read'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('no inventory:read'), findsOneWidget);
    });
  });

  group('UnitsScreen', () {
    testWidgets('renders units with kind, item types and admin actions', (tester) async {
      await pumpInventory(tester, location: '/inventory/units');

      expect(find.byKey(const Key('unit_PCS')), findsOneWidget);
      expect(find.text('Piece / Piece (PCS)'), findsOneWidget);
      expect(find.byKey(const Key('unit_kind_PCS')), findsOneWidget);
      expect(find.byKey(const Key('unit_types_PCS')), findsOneWidget);
      expect(find.byKey(const Key('unit_edit_PCS')), findsOneWidget);
      expect(find.byKey(const Key('inventory_unit_new')), findsOneWidget);
    });

    testWidgets('a new unit saves its kind and item types', (tester) async {
      final reference = FakeReference();
      await pumpInventory(tester, location: '/inventory/units', reference: reference);

      await tester.tap(find.byKey(const Key('inventory_unit_new')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('unit_code')), 'bag');
      await tester.enterText(find.byKey(const Key('unit_name')), 'Bag');
      await tester.tap(find.byKey(const Key('unit_kind_COUNT')));
      await tester.tap(find.byKey(const Key('unit_type_RAW_MATERIAL')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('unit_save')));
      await tester.tap(find.byKey(const Key('unit_save')));
      await tester.pumpAndSettle();

      expect(reference.lastUnit?.code, 'BAG');
      expect(reference.lastUnit?.kind, UnitKind.count);
      expect(reference.lastUnit?.itemTypes, <ItemType>[ItemType.rawMaterial]);
      expect(find.text('Unit created'), findsOneWidget);
    });

    testWidgets('an edit changes item-type availability and keeps the code', (tester) async {
      final reference = FakeReference();
      await pumpInventory(tester, location: '/inventory/units', reference: reference);

      await tester.tap(find.byKey(const Key('unit_edit_KG')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('unit_type_FINISHED_GOOD')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('unit_save')));
      await tester.tap(find.byKey(const Key('unit_save')));
      await tester.pumpAndSettle();

      expect(reference.lastUnitUpdateCode, 'KG');
      expect(reference.lastUnitUpdate?.kind, UnitKind.weight);
      expect(
        reference.lastUnitUpdate?.itemTypes,
        containsAll(<ItemType>[ItemType.rawMaterial, ItemType.finishedGood]),
      );
      expect(find.text('Unit updated'), findsOneWidget);
    });

    testWidgets('without inventory:adjust the screen has no write actions', (tester) async {
      await pumpInventory(
        tester,
        location: '/inventory/units',
        permissions: const <String>['inventory:read'],
      );

      expect(find.byKey(const Key('unit_PCS')), findsOneWidget);
      expect(find.byKey(const Key('inventory_unit_new')), findsNothing);
      expect(find.byKey(const Key('unit_edit_PCS')), findsNothing);
    });
  });
}
