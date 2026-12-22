import 'package:bkdash_customer/features/catalogue/domain/catalog_item.dart';
import 'package:bkdash_money/bkdash_money.dart';

/// One priced item with the three-tier shape the task's vectors use.
CatalogItem catalogItem({
  String id = 'item-1',
  String sku = 'CEM-50',
  String name = 'Cement 50 kg',
  String currency = 'SYP',
  String unitPrice = '100.00',
  List<CatalogTier>? tiers,
  CatalogAvailability? availability,
  String? imageKey,
  String? imageUrl,
}) {
  return CatalogItem(
    id: id,
    sku: sku,
    name: name,
    currency: currency,
    unitPrice: UnitPrice.parse(unitPrice, currency),
    tiers:
        tiers ??
        <CatalogTier>[
          CatalogTier(minQty: Quantity.parse('1'), unitPrice: UnitPrice.parse(unitPrice, currency)),
          CatalogTier(minQty: Quantity.parse('10'), unitPrice: UnitPrice.parse('90.00', currency)),
          CatalogTier(minQty: Quantity.parse('100'), unitPrice: UnitPrice.parse('80.50', currency)),
        ],
    availability: availability,
    imageKey: imageKey,
    imageUrl: imageUrl,
  );
}

/// One page of [items], with the offset the paging test expects.
CatalogPage catalogPage({
  required List<CatalogItem> items,
  int total = 3,
  int offset = 0,
  String? priceListCode = 'WHOLESALE-1',
}) {
  return CatalogPage(
    customerId: 'customer-1',
    priceListId: 'price-list-1',
    priceListCode: priceListCode,
    items: items,
    total: total,
    limit: 100,
    offset: offset,
  );
}

/// The wire shape of [page], for a response body or a cache write.
Map<String, Object?> catalogPageJson(CatalogPage page) => page.toJson();

MoneyScale testMoneyScale() => MoneyScale(
  baseCurrency: 'SYP',
  baseDecimals: 2,
  secondaryCurrency: 'USD',
  secondaryDecimals: 2,
);
