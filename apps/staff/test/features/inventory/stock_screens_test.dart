import 'package:bkdash_money/bkdash_money.dart';
import 'package:bkdash_staff/features/inventory/domain/stock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/inventory_fakes.dart';
import '../../support/inventory_harness.dart';

void main() {
  group('BalancesScreen', () {
    testWidgets('renders the three quantities, the low-stock mark and the cost', (tester) async {
      await pumpInventory(
        tester,
        location: '/inventory/balances',
        stock: FakeStock(
          balances: <Map<String, Object?>>[
            balanceRow(lowStock: true, onHand: '10', reserved: '2', available: '8'),
          ],
        ),
      );

      expect(find.text('Stock balances'), findsOneWidget);
      expect(find.text('Tank 1000 L'), findsOneWidget);
      expect(find.text('10 PCS'), findsOneWidget, reason: 'on hand');
      expect(find.text('2 PCS'), findsOneWidget, reason: 'reserved');
      expect(find.text('8 PCS'), findsOneWidget, reason: 'available');
      expect(find.text('Low stock'), findsOneWidget);
      expect(find.text('Stock value'), findsOneWidget);
    });

    testWidgets('a balance row renders the item picture when the link is present', (tester) async {
      await pumpInventory(
        tester,
        location: '/inventory/balances',
        stock: FakeStock(
          balances: <Map<String, Object?>>[
            balanceRow(
              imageKey: 'items/tank.png',
              imageUrl: 'https://media.example/items/tank.png',
            ),
          ],
        ),
      );

      expect(find.byKey(const Key('balance_image_i-1')), findsOneWidget);
    });

    testWidgets('a response without costs never invents a money column', (tester) async {
      await pumpInventory(
        tester,
        location: '/inventory/balances',
        stock: FakeStock(costsVisible: false),
      );

      expect(find.text('Stock value'), findsNothing);
      expect(find.text('Tank 1000 L'), findsOneWidget);
    });

    testWidgets('the low-stock chip becomes the server filter', (tester) async {
      final stock = FakeStock(
        balances: <Map<String, Object?>>[
          balanceRow(id: 'i-1'),
          balanceRow(id: 'i-2', name: 'Valve', lowStock: true),
        ],
      );
      await pumpInventory(tester, location: '/inventory/balances', stock: stock);

      await tester.tap(find.text('Low stock only'));
      await tester.pumpAndSettle();

      expect(stock.lastLowStockOnly, isTrue);
      expect(find.text('Valve'), findsOneWidget);
      expect(find.text('Tank 1000 L'), findsNothing);
    });

    testWidgets('a row opens the item detail with its balance snapshot', (tester) async {
      await pumpInventory(tester, location: '/inventory/balances');

      await tester.tap(find.text('Tank 1000 L'));
      await tester.pumpAndSettle();

      expect(find.text('On hand'), findsOneWidget);
      expect(find.text('Reserved'), findsOneWidget);
      expect(find.text('Available'), findsOneWidget);
      expect(find.text('10 PCS'), findsWidgets);
      expect(find.text('Average cost'), findsOneWidget);
    });

    testWidgets('without inventory:read the list is the forbidden state', (tester) async {
      await pumpInventory(
        tester,
        location: '/inventory/balances',
        permissions: const <String>['sales:read'],
      );

      expect(find.text('Tank 1000 L'), findsNothing);
      expect(find.text('You do not have permission for this action'), findsOneWidget);
    });
  });

  group('LedgerScreen', () {
    testWidgets('renders a signed movement, its balance and the movement kind', (tester) async {
      await pumpInventory(
        tester,
        location: '/inventory/ledger',
        stock: FakeStock(
          movements: <Map<String, Object?>>[
            movementRow(quantity: '-3', balanceAfter: '7', valueBase: '450000', note: 'invoice 12'),
          ],
        ),
      );

      expect(find.text('Stock ledger'), findsOneWidget);
      expect(find.text('Tank 1000 L'), findsOneWidget);
      expect(find.text('-3'), findsOneWidget);
      expect(find.text('Balance after'), findsOneWidget);
      expect(find.text('7'), findsOneWidget);
      expect(find.text('Value'), findsOneWidget);
      expect(find.text('invoice 12'), findsOneWidget);
    });

    testWidgets('a movement kind chip filters the request', (tester) async {
      final stock = FakeStock();
      await pumpInventory(tester, location: '/inventory/ledger', stock: stock);

      final Finder chip = find.byKey(const Key('ledger_type_SALE'));
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await tester.pumpAndSettle();

      expect(stock.lastMovementType, MovementType.sale);
    });

    testWidgets('an item deep link scopes the ledger and can be cleared', (tester) async {
      final stock = FakeStock();
      await pumpInventory(tester, location: '/inventory/ledger?itemId=i-1', stock: stock);

      expect(stock.lastItemId, 'i-1');
      expect(find.text('One item'), findsOneWidget);

      final Finder clear = find.byIcon(Icons.close);
      await tester.ensureVisible(clear);
      await tester.tap(clear);
      await tester.pumpAndSettle();

      expect(stock.lastItemId, isNull);
      expect(find.text('One item'), findsNothing);
    });

    testWidgets('the empty ledger offers the empty state', (tester) async {
      await pumpInventory(
        tester,
        location: '/inventory/ledger',
        stock: FakeStock(movements: <Map<String, Object?>>[]),
      );

      expect(find.text('No movements'), findsOneWidget);
    });

    testWidgets('without inventory:read the ledger is forbidden', (tester) async {
      await pumpInventory(
        tester,
        location: '/inventory/ledger',
        permissions: const <String>['sales:read'],
      );

      expect(find.text('You do not have permission for this action'), findsOneWidget);
    });
  });

  group('ItemDetail actions', () {
    testWidgets('edit opens the form with the balance row the caller had', (tester) async {
      await pumpInventory(tester, location: '/inventory/balances');

      await tester.tap(find.text('Tank 1000 L'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('item_actions')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('item_edit')));
      await tester.pumpAndSettle();

      expect(find.text('edit item'), findsOneWidget);
    });

    testWidgets('archive asks once, sends one key and returns to the list', (tester) async {
      final items = FakeItems();
      await pumpInventory(tester, location: '/inventory/balances', items: items);

      await tester.tap(find.text('Tank 1000 L'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('item_actions')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('item_archive')));
      await tester.pumpAndSettle();

      expect(find.text('Archive Tank 1000 L?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('item_archive_confirm')));
      await tester.pumpAndSettle();

      expect(items.archivedId, 'i-1');
      expect(items.keys, hasLength(1));
      expect(find.text('Inventory'), findsOneWidget);
    });
  });

  group('AvailabilityScreen', () {
    testWidgets('one search match becomes a line and the check sends its quantity', (tester) async {
      final stock = FakeStock();
      await pumpInventory(tester, location: '/inventory/availability', stock: stock);

      await tester.enterText(find.byKey(const Key('availability_scan')), 'TANK');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(find.text('Tank 1000 L'), findsOneWidget);
      expect(find.byKey(const Key('availability_qty_i-1')), findsOneWidget);

      await tester.enterText(find.byKey(const Key('availability_qty_i-1')), '3');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('availability_check')));
      await tester.pumpAndSettle();

      expect(stock.lastAvailability.single.quantity, Quantity.parse('3'));
      expect(find.text('All available'), findsOneWidget);
      expect(find.text('Requested'), findsOneWidget);
    });

    testWidgets('an ambiguous term offers the matches before adding one', (tester) async {
      final items = FakeItems(
        rows: <Map<String, Object?>>[
          itemRow(id: 'i-1', name: 'Tank 1000 L'),
          itemRow(id: 'i-2', name: 'Tank 2000 L'),
        ],
      );
      await pumpInventory(tester, location: '/inventory/availability', items: items);

      await tester.enterText(find.byKey(const Key('availability_scan')), 'Tank');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('availability_match_i-1')), findsOneWidget);
      expect(find.byKey(const Key('availability_match_i-2')), findsOneWidget);

      await tester.tap(find.byKey(const Key('availability_match_i-2')));
      await tester.pumpAndSettle();

      expect(find.text('Tank 2000 L'), findsOneWidget);
      expect(find.byKey(const Key('availability_qty_i-2')), findsOneWidget);
    });

    testWidgets('a term that matches nothing is named, not guessed', (tester) async {
      await pumpInventory(
        tester,
        location: '/inventory/availability',
        items: FakeItems(rows: <Map<String, Object?>>[]),
      );

      await tester.enterText(find.byKey(const Key('availability_scan')), '999');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(find.text('Nothing matches "999".'), findsOneWidget);
    });

    testWidgets('a short answer renders the shortage per line', (tester) async {
      final stock = FakeStock(
        balances: <Map<String, Object?>>[balanceRow(onHand: '10', available: '10')],
      )..allSufficient = false;
      await pumpInventory(tester, location: '/inventory/availability', stock: stock);

      await tester.enterText(find.byKey(const Key('availability_scan')), 'TANK');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('availability_qty_i-1')), '12');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('availability_check')));
      await tester.pumpAndSettle();

      expect(find.text('Some items are short'), findsOneWidget);
      expect(find.text('Short by'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('removing the only line returns the empty state', (tester) async {
      await pumpInventory(tester, location: '/inventory/availability');

      await tester.enterText(find.byKey(const Key('availability_scan')), 'TANK');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('availability_remove_i-1')));
      await tester.pumpAndSettle();

      expect(find.text('No items yet'), findsOneWidget);
    });

    testWidgets('without inventory:read the tool is forbidden', (tester) async {
      await pumpInventory(
        tester,
        location: '/inventory/availability',
        permissions: const <String>['sales:read'],
      );

      expect(find.text('You do not have permission for this action'), findsOneWidget);
    });
  });
}
