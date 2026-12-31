import 'package:bkdash_customer/features/cart/application/cart_controller.dart';
import 'package:bkdash_customer/features/cart/domain/cart_line.dart';
import 'package:bkdash_customer/features/catalogue/domain/catalog_item.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/memory_cart_store.dart';
import 'catalogue_fixture.dart';

void main() {
  late ProviderContainer container;
  late MemoryCartStore store;

  setUp(() {
    store = MemoryCartStore();
    container = ProviderContainer(
      overrides: <Override>[
        // The cart reads the owner from the session; a cart test pins one.
        cartOwnerProvider.overrideWithValue('user-1'),
        cartStoreProvider.overrideWithValue(store),
      ],
    );
    addTearDown(container.dispose);
  });

  CartController cart() => container.read(cartControllerProvider.notifier);
  List<CartLine> lines() => container.read(cartControllerProvider).lines;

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

  test('the same item added in two currencies merges into one line', () {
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

    expect(lines(), hasLength(1));
    expect(lines().single.currency, 'USD');
    expect(lines().single.quantity.toApiString(), '3');
    expect(cart().linesIn('SYP'), isEmpty);
    expect(cart().linesIn('USD'), hasLength(1));
    expect(
      cart().estimatedTotal('USD', testMoneyScale()),
      Money.parse('3.00', 'USD', testMoneyScale()),
    );
  });

  test('a revalidation in the other currency replaces the line snapshot', () {
    final CatalogItem converted = catalogItem(
      currency: 'USD',
      unitPrice: '1.00',
      tiers: <CatalogTier>[
        CatalogTier(minQty: Quantity.parse('1'), unitPrice: UnitPrice.parse('1.00', 'USD')),
      ],
    );
    cart().add(catalogItem(currency: 'SYP'), Quantity.parse('2'));

    cart().applyRevalidation('USD', <CartLine>[CartLine.of(converted, Quantity.parse('2'))]);

    final CartLine line = lines().single;
    expect(line.currency, 'USD');
    expect(line.unitPrice.toApiString(), '1.000000');
    expect(line.quantity.toApiString(), '2');
    expect(cart().linesIn('SYP'), isEmpty);
    expect(cart().linesIn('USD'), hasLength(1));
    expect(
      cart().estimatedTotal('USD', testMoneyScale()),
      Money.parse('2.00', 'USD', testMoneyScale()),
    );
  });

  test('a quantity edited while a currency switch is checked is kept', () {
    final CatalogItem converted = catalogItem(
      currency: 'USD',
      unitPrice: '1.00',
      tiers: <CatalogTier>[
        CatalogTier(minQty: Quantity.parse('1'), unitPrice: UnitPrice.parse('1.00', 'USD')),
      ],
    );
    cart().add(catalogItem(currency: 'SYP'), Quantity.parse('2'));
    expect(cart().setQuantity('item-1', 'SYP', Quantity.parse('5')), isTrue);

    // The answer was prepared for the quantity at the start of the check.
    cart().applyRevalidation('USD', <CartLine>[CartLine.of(converted, Quantity.parse('2'))]);

    final CartLine line = lines().single;
    expect(line.currency, 'USD');
    expect(line.quantity.toApiString(), '5');
    expect(line.notice, isNull);
    expect(
      cart().estimatedTotal('USD', testMoneyScale()),
      Money.parse('5.00', 'USD', testMoneyScale()),
    );
  });

  test('a fallback row in the old currency keeps the line visible as unavailable', () {
    cart().add(catalogItem(currency: 'SYP'), Quantity.parse('2'));
    final CartLine unavailable = lines().single.copyWith(
      item: catalogItem(currency: 'SYP'),
      notice: CartLineNotice.unavailable,
    );

    cart().applyRevalidation('USD', <CartLine>[unavailable]);

    final CartLine line = lines().single;
    expect(line.currency, 'SYP');
    expect(line.notice, CartLineNotice.unavailable);
    expect(line.isOrderable, isFalse);
    expect(cart().estimatedTotal('USD', testMoneyScale()), Money.zero('USD', testMoneyScale()));
  });

  test('the estimate leaves out a line the revalidation marked unavailable', () {
    cart().add(catalogItem(id: 'kept', sku: 'KEEP'), Quantity.parse('1'));
    cart().add(catalogItem(id: 'gone', sku: 'GONE'), Quantity.parse('2'));
    final CartLine kept = lines().firstWhere((line) => line.itemId == 'kept');
    final CartLine gone = lines().firstWhere((line) => line.itemId == 'gone');

    cart().applyRevalidation('SYP', <CartLine>[
      kept,
      gone.copyWith(notice: CartLineNotice.unavailable),
    ]);

    expect(
      cart().estimatedTotal('SYP', testMoneyScale()),
      Money.parse('100.00', 'SYP', testMoneyScale()),
      reason: 'an item that left the list cannot be ordered, so it is not in the estimate',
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

  test('the cart is written to the store and read back after a restart', () async {
    cart().add(catalogItem(), Quantity.parse('12'));

    // The in-memory write is behind the state, like the real one.
    await Future<void>.delayed(Duration.zero);
    expect(store.stored('user-1'), hasLength(1));

    final ProviderContainer restarted = ProviderContainer(
      overrides: <Override>[
        cartOwnerProvider.overrideWithValue('user-1'),
        cartStoreProvider.overrideWithValue(store),
      ],
    );
    addTearDown(restarted.dispose);

    // The first read of the new scope is asynchronous.
    restarted.read(cartControllerProvider);
    await Future<void>.delayed(Duration.zero);
    final CartState restored = restarted.read(cartControllerProvider);
    expect(restored.lines, hasLength(1));
    expect(restored.lines.single.quantity.toApiString(), '12');
    expect(restored.loading, isFalse);
  });

  test('a converted snapshot is written and read back after a restart', () async {
    final CatalogItem usd = catalogItem(
      currency: 'USD',
      unitPrice: '1.00',
      tiers: <CatalogTier>[
        CatalogTier(minQty: Quantity.parse('1'), unitPrice: UnitPrice.parse('1.00', 'USD')),
      ],
    );
    cart().add(catalogItem(currency: 'SYP'), Quantity.parse('2'));
    cart().applyRevalidation('USD', <CartLine>[CartLine.of(usd, Quantity.parse('2'))]);

    await Future<void>.delayed(Duration.zero);
    expect(store.stored('user-1').single.currency, 'USD');

    final ProviderContainer restarted = ProviderContainer(
      overrides: <Override>[
        cartOwnerProvider.overrideWithValue('user-1'),
        cartStoreProvider.overrideWithValue(store),
      ],
    );
    addTearDown(restarted.dispose);

    restarted.read(cartControllerProvider);
    await Future<void>.delayed(Duration.zero);
    final CartLine restored = restarted.read(cartControllerProvider).lines.single;
    expect(restored.currency, 'USD');
    expect(restored.quantity.toApiString(), '2');
    expect(restored.unitPrice.toApiString(), '1.000000');
  });

  test('a stored per-currency duplicate is merged into one line on load', () async {
    final MemoryCartStore legacy = MemoryCartStore(<String, List<CartLine>>{
      'user-1': <CartLine>[
        CartLine.of(catalogItem(currency: 'SYP'), Quantity.parse('1')),
        CartLine.of(
          catalogItem(
            currency: 'USD',
            unitPrice: '1.00',
            tiers: <CatalogTier>[
              CatalogTier(minQty: Quantity.parse('1'), unitPrice: UnitPrice.parse('1.00', 'USD')),
            ],
          ),
          Quantity.parse('2'),
        ),
      ],
    });
    final ProviderContainer restarted = ProviderContainer(
      overrides: <Override>[
        cartOwnerProvider.overrideWithValue('user-1'),
        cartStoreProvider.overrideWithValue(legacy),
      ],
    );
    addTearDown(restarted.dispose);

    restarted.read(cartControllerProvider);
    await Future<void>.delayed(Duration.zero);
    final List<CartLine> restored = restarted.read(cartControllerProvider).lines;
    expect(restored, hasLength(1));
    expect(restored.single.quantity.toApiString(), '3');
  });

  test('an empty cart removes the stored record', () async {
    cart().add(catalogItem(), Quantity.parse('1'));
    await Future<void>.delayed(Duration.zero);
    expect(store.stored('user-1'), isNotEmpty);

    cart().clear();
    await Future<void>.delayed(Duration.zero);
    expect(store.stored('user-1'), isEmpty);
  });

  test('a cleared currency keeps another item in the other one', () {
    cart().add(catalogItem(id: 'syp-item', sku: 'SYP', currency: 'SYP'), Quantity.parse('1'));
    cart().add(
      catalogItem(
        id: 'usd-item',
        sku: 'USD',
        currency: 'USD',
        unitPrice: '1.00',
        tiers: <CatalogTier>[
          CatalogTier(minQty: Quantity.parse('1'), unitPrice: UnitPrice.parse('1.00', 'USD')),
        ],
      ),
      Quantity.parse('1'),
    );

    cart().clearCurrency('SYP');
    expect(lines().map((line) => line.currency), <String>['USD']);
  });

  test('setQuantity refuses an over-stock quantity and keeps the line', () {
    final CatalogItem item = catalogItem(
      availability: CatalogAvailability(
        onHand: Quantity.parse('5'),
        reserved: Quantity.parse('0'),
        available: Quantity.parse('5'),
      ),
    );
    cart().add(item, Quantity.parse('2'));

    expect(cart().setQuantity(item.id, 'SYP', Quantity.parse('9')), isFalse);
    expect(lines().single.quantity.toApiString(), '2');

    expect(cart().setQuantity(item.id, 'SYP', Quantity.parse('5')), isTrue);
    expect(lines().single.quantity.toApiString(), '5');
  });

  test('setQuantity cannot revive an unavailable line from its stale snapshot', () {
    final CatalogItem item = catalogItem();
    cart().add(item, Quantity.parse('2'));
    cart().applyRevalidation('SYP', <CartLine>[
      lines().single.copyWith(notice: CartLineNotice.unavailable),
    ]);

    expect(cart().setQuantity(item.id, 'SYP', Quantity.parse('1')), isFalse);
    final CartLine line = lines().single;
    expect(line.quantity.toApiString(), '2');
    expect(line.notice, CartLineNotice.unavailable);
  });
}
