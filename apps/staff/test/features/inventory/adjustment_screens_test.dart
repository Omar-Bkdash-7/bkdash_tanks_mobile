import 'package:bkdash_staff/features/inventory/domain/stock_adjustment.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/inventory_fakes.dart';
import '../../support/inventory_harness.dart';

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

      await tester.tap(find.text('Confirmed').first);
      await tester.pumpAndSettle();

      expect(adjustments.lastStatus, AdjustmentStatus.confirmed);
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
    testWidgets('renders the active categories only and says what the contract allows', (
      tester,
    ) async {
      await pumpInventory(tester, location: '/inventory/categories');

      expect(find.text('Categories'), findsOneWidget);
      expect(find.text('Tanks'), findsOneWidget);
      expect(find.byKey(const Key('category_cat-1')), findsOneWidget);
      expect(find.byKey(const Key('category_cat-2')), findsNothing);
      expect(
        find.text(
          'The contract allows creating a category only. Editing and archiving need a server change.',
        ),
        findsOneWidget,
      );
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
}
