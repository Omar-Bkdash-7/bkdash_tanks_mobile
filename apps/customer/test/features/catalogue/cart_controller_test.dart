import 'package:bkdash_customer/features/cart/application/cart_controller.dart';
import 'package:bkdash_customer/features/cart/domain/cart_line.dart';
import 'package:bkdash_customer/features/catalogue/domain/catalog_item.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'catalogue_fixture.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
    addTearDown(container.dispose);
  });

  CartController cart() => container.read(cartControllerProvider.notifier);
  List<CartLine> lines() => container.read(cartControllerProvider);

  test('merging the same item recalculates the tier for the new quantity', () {
    final CatalogItem item = catalogItem();

    expect(cart().add(item, Quantity.parse('4')), isTrue);
    expect(cart().add(item, Quantity.parse('6')), isTrue);

    expect(lines(), hasLength(1));
    expect(lines().single.quantity.toApiString(), '10');
    expect(lines().single.unitPrice.toApiString(), '90.000000');
    expect(
      lines().single.estimatedTotal(testMoneyScale()),
      Money.parse('900.00', 'SYP', testMoneyScale()),
    );
  });

  test('the same item id in two currencies is two lines', () {
    final CatalogItem syp = catalogItem(currency: 'SYP');
    final CatalogItem usd = catalogItem(
      currency: 'USD',
      unitPrice: '1.00',
      tiers: <CatalogTier>[
        CatalogTier(minQty: Quantity.parse('1'), unitPrice: UnitPrice.parse('1.00', 'USD')),
      ],
    );

    cart().add(syp, Quantity.parse('1'));
    cart().add(usd, Quantity.parse('2'));

    expect(lines(), hasLength(2));
    expect(cart().linesIn('USD'), hasLength(1));
    expect(
      cart().estimatedTotal('USD', testMoneyScale()),
      Money.parse('2.00', 'USD', testMoneyScale()),
    );
  });

  test('the 100-line cap refuses a new line but still merges an existing one', () {
    for (var index = 0; index < CartController.maxLines; index++) {
      expect(
        cart().add(catalogItem(id: 'item-$index', sku: 'SKU-$index'), Quantity.parse('1')),
        isTrue,
      );
    }

    expect(cart().add(catalogItem(id: 'one-too-many', sku: 'SKU-X'), Quantity.parse('1')), isFalse);
    expect(lines(), hasLength(CartController.maxLines));

    expect(cart().add(catalogItem(id: 'item-0', sku: 'SKU-0'), Quantity.parse('1')), isTrue);
    expect(lines().first.quantity.toApiString(), '2');
    expect(lines(), hasLength(CartController.maxLines));
  });

  test('remove and clear drop only what they name', () {
    cart().add(catalogItem(id: 'a', sku: 'A'), Quantity.parse('1'));
    cart().add(catalogItem(id: 'b', sku: 'B'), Quantity.parse('1'));

    cart().remove('a');
    expect(lines().map((line) => line.itemId), <String>['b']);

    cart().clear();
    expect(lines(), isEmpty);
  });
}
