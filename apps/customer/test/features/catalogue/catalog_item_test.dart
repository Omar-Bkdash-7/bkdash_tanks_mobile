import 'package:bkdash_customer/features/catalogue/domain/catalog_item.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter_test/flutter_test.dart';

import 'catalogue_fixture.dart';

void main() {
  group('CatalogItem.priceFor', () {
    final CatalogItem item = catalogItem();

    test('uses the first tier below the first break', () {
      expect(item.priceFor(Quantity.parse('0.001')).toApiString(), '100.000000');
      expect(item.priceFor(Quantity.parse('1')).toApiString(), '100.000000');
      expect(item.priceFor(Quantity.parse('9.999')).toApiString(), '100.000000');
    });

    test('switches exactly at each break', () {
      expect(item.priceFor(Quantity.parse('10')).toApiString(), '90.000000');
      expect(item.priceFor(Quantity.parse('99.999')).toApiString(), '90.000000');
      expect(item.priceFor(Quantity.parse('100')).toApiString(), '80.500000');
      expect(item.priceFor(Quantity.parse('1000')).toApiString(), '80.500000');
    });

    test('sorts tiers whatever order the server sends', () {
      final CatalogItem unsorted = catalogItem(
        tiers: <CatalogTier>[
          CatalogTier(minQty: Quantity.parse('100'), unitPrice: UnitPrice.parse('80', 'SYP')),
          CatalogTier(minQty: Quantity.parse('1'), unitPrice: UnitPrice.parse('100', 'SYP')),
          CatalogTier(minQty: Quantity.parse('10'), unitPrice: UnitPrice.parse('90', 'SYP')),
        ],
      );

      expect(unsorted.tiers.map((tier) => tier.minQty.toApiString()), <String>['1', '10', '100']);
      expect(unsorted.priceFor(Quantity.parse('10')).toApiString(), '90.000000');
    });

    test('an item without tiers is a contract failure, not a free item', () {
      expect(() => catalogItem(tiers: const <CatalogTier>[]), throwsA(isA<FormatException>()));
    });
  });

  group('lineTotal vectors', () {
    final MoneyScale scale = testMoneyScale();

    test('rounds the unit price to the currency before multiplying', () {
      // 3 x 1.005: the order price is 1.01, so the line is 3.03. Multiplying
      // the exact price first would answer 3.02 and disagree with the backend.
      final UnitPrice price = UnitPrice.parse('1.005', 'USD');
      expect(lineTotal(Quantity.parse('3'), price, scale), Money.parse('3.03', 'USD', scale));
    });

    test('keeps a fractional quantity exact and rounds once at the end', () {
      final UnitPrice price = UnitPrice.parse('2.50', 'USD');
      expect(lineTotal(Quantity.parse('1.333'), price, scale), Money.parse('3.33', 'USD', scale));
    });

    test('a tier switch changes the line without a double in the path', () {
      final Money total = lineTotal(
        Quantity.parse('12'),
        catalogItem().priceFor(Quantity.parse('12')),
        scale,
      );

      expect(total, Money.parse('1080.00', 'SYP', scale));
      expect(total.amount, isA<Decimal>());
    });
  });

  group('CatalogItem JSON', () {
    test('round-trips the decimal strings the cache stores', () {
      final CatalogItem item = catalogItem(
        availability: CatalogAvailability(
          onHand: Quantity.parse('50'),
          reserved: Quantity.parse('5.5'),
          available: Quantity.parse('44.5'),
        ),
      );

      final CatalogItem read = CatalogItem.fromJson(item.toJson());

      expect(read.id, item.id);
      expect(read.sku, item.sku);
      expect(read.currency, 'SYP');
      expect(read.unitPrice.toApiString(), '100.000000');
      expect(read.tiers, hasLength(3));
      expect(read.availability?.available.toApiString(), '44.5');
      expect(read.priceFor(Quantity.parse('10')).toApiString(), '90.000000');
    });

    test('keeps the image key and signed link, and old cache rows read as none', () {
      final CatalogItem item = catalogItem(
        imageKey: 'items/item-1.png',
        imageUrl: 'https://media.example/items/item-1.png?signature=x',
      );
      final CatalogItem read = CatalogItem.fromJson(item.toJson());
      expect(read.imageKey, 'items/item-1.png');
      expect(read.imageUrl, 'https://media.example/items/item-1.png?signature=x');

      final Map<String, Object?> oldRow = item.toJson()
        ..remove('imageKey')
        ..remove('imageUrl');
      final CatalogItem cached = CatalogItem.fromJson(oldRow);
      expect(cached.imageKey, isNull);
      expect(cached.imageUrl, isNull);
    });

    test('a page keeps its paging metadata', () {
      final CatalogPage page = catalogPage(items: <CatalogItem>[catalogItem()], total: 101);

      final CatalogPage read = CatalogPage.fromJson(page.toJson());

      expect(read.total, 101);
      expect(read.offset, 0);
      expect(read.limit, 100);
      expect(read.priceListCode, 'WHOLESALE-1');
      expect(read.hasMore, isTrue);
    });
  });

  group('CatalogAvailability', () {
    test('zero is unavailable, and null is unknown rather than zero', () {
      final CatalogAvailability empty = CatalogAvailability(
        onHand: Quantity.parse('10'),
        reserved: Quantity.parse('10'),
        available: Quantity.parse('0'),
      );

      expect(empty.isAvailable, isFalse);
      expect(catalogItem().availability, isNull);
    });
  });
}
