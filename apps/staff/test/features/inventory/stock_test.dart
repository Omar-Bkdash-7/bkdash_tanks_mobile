import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:bkdash_staff/features/inventory/application/inventory_providers.dart';
import 'package:bkdash_staff/features/inventory/application/stock_controllers.dart';
import 'package:bkdash_staff/features/inventory/domain/stock.dart';
import 'package:bkdash_staff/features/inventory/presentation/quantity_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/inventory_fakes.dart';

ProviderContainer _container(FakeStock stock) {
  final container = ProviderContainer(
    overrides: <Override>[stockRepositoryProvider.overrideWithValue(stock)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  group('StockBalance', () {
    test('reads the three quantities as exact decimals', () {
      final StockBalance balance = StockBalance.fromJson(
        balanceRow(onHand: '10.5', reserved: '0.5', available: '10'),
      );

      expect(balance.onHand, Quantity.parse('10.5'));
      expect(balance.available, Quantity.parse('10'));
      expect(balance.lowStock, isFalse);
    });

    test('a missing cost stays null, so no money row is invented', () {
      final StockBalance balance = StockBalance.fromJson(balanceRow(valueBase: null));
      expect(balance.valueBase, isNull);
      expect(balance.avgCostBase, isNull);
    });
  });

  group('StockMovement', () {
    test('keeps the sign of a sale and an adjustment', () {
      expect(StockMovement.fromJson(movementRow()).quantity, Quantity.parse('-3'));
      expect(
        StockMovement.fromJson(movementRow(quantity: '4', type: 'ADJUSTMENT')).isInbound,
        isTrue,
      );
    });
  });

  group('signed display', () {
    test('formats an exact quantity without trailing zeros', () {
      expect(formatQuantity(Quantity.parse('10.000')), '10');
      expect(formatQuantity(Quantity.parse('1.250')), '1.25');
      expect(formatQuantity(Quantity.parse('0.125')), '0.125');
    });

    test('the sign is part of the text', () {
      expect(signedQuantity(Quantity.parse('3')), '+3');
      expect(signedQuantity(Quantity.parse('-2.5')), '-2.5');
      expect(signedQuantity(Quantity.parse('0')), '0');
    });

    testWidgets('an RTL paragraph still puts the minus on the left', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: BkdTheme.light(brand: BkdBrand.staff),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('ar'),
          home: const Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(body: SignedQuantityTextPlaceholder()),
          ),
        ),
      );

      final Text text = tester.widget<Text>(find.text('-3'));
      expect(text.textDirection, TextDirection.ltr);
      expect(text.textAlign, TextAlign.end);
    });
  });

  group('BalancesController', () {
    test('the low-stock chip reaches the request', () async {
      final stock = FakeStock(
        balances: <Map<String, Object?>>[
          balanceRow(id: 'i-1'),
          balanceRow(id: 'i-2', lowStock: true),
        ],
      );
      final container = _container(stock);
      container.listen(balancesControllerProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);

      container.read(balancesControllerProvider.notifier).setLowStockOnly(true);
      await Future<void>.delayed(Duration.zero);

      expect(stock.lastLowStockOnly, isTrue);
      expect(container.read(balancesControllerProvider).items, hasLength(1));
    });

    test('the answer says whether costs are visible', () async {
      final container = _container(FakeStock(costsVisible: false));
      container.listen(balancesControllerProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);

      expect(container.read(balancesControllerProvider).costsVisible, isFalse);
    });
  });

  group('LedgerController', () {
    test('pages the ledger and drops a movement that repeats across pages', () async {
      final stock = FakeStock(
        movements: <Map<String, Object?>>[
          for (var index = 0; index < 21; index++) movementRow(id: 'm-$index'),
        ],
      );
      final container = _container(stock);
      container.listen(ledgerControllerProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);

      expect(container.read(ledgerControllerProvider).items, hasLength(20));

      // Page two repeats the last row of page one, like a new movement would.
      stock.movementRows
        ..clear()
        ..addAll(<Map<String, Object?>>[
          for (var index = 0; index < 21; index++) movementRow(id: 'm-$index'),
          movementRow(id: 'm-19'),
        ]);
      await container.read(ledgerControllerProvider.notifier).loadMore();

      final List<StockMovement> rows = container.read(ledgerControllerProvider).items;
      expect(rows.map((row) => row.movementId).toSet(), hasLength(rows.length));
      expect(stock.lastOffset, 20);
    });

    test('a movement kind filter reaches the request', () async {
      final stock = FakeStock();
      final container = _container(stock);
      container.listen(ledgerControllerProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);

      container.read(ledgerControllerProvider.notifier).setType(MovementType.sale);
      await Future<void>.delayed(Duration.zero);

      expect(stock.lastMovementType, MovementType.sale);
    });
  });
}

/// The widget under test, so the RTL vector has a real paragraph around it.
class SignedQuantityTextPlaceholder extends StatelessWidget {
  const SignedQuantityTextPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return SignedQuantityText(Quantity.parse('-3'));
  }
}
