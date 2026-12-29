import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_money/bkdash_money.dart';

/// One quantity break of an item: from [minQty] upwards, one unit costs
/// [unitPrice].
final class CatalogTier {
  const CatalogTier({required this.minQty, required this.unitPrice});

  factory CatalogTier.fromJson(Map<String, Object?> json, String currency) {
    return CatalogTier(
      minQty: Quantity.fromJson(json['minQty']),
      unitPrice: UnitPrice.fromJson(json['unitPrice'], currency),
    );
  }

  final Quantity minQty;
  final UnitPrice unitPrice;

  Map<String, Object?> toJson() => <String, Object?>{
    'minQty': minQty.toApiString(),
    'unitPrice': unitPrice.toApiString(),
  };

  @override
  String toString() => 'CatalogTier(from $minQty at $unitPrice)';
}

/// What the factory currently holds, at one unit.
///
/// The contract sends decimal strings, so the badge formats them through
/// [Quantity] like every other quantity; a null availability is an item
/// inventory does not know, not an item with zero stock.
final class CatalogAvailability {
  const CatalogAvailability({
    required this.onHand,
    required this.reserved,
    required this.available,
  });

  factory CatalogAvailability.fromJson(Map<String, Object?> json) {
    return CatalogAvailability(
      onHand: Quantity.fromJson(json['onHand']),
      reserved: Quantity.fromJson(json['reserved']),
      available: Quantity.fromJson(json['available']),
    );
  }

  final Quantity onHand;
  final Quantity reserved;
  final Quantity available;

  bool get isAvailable => available.value > Decimal.zero;

  Map<String, Object?> toJson() => <String, Object?>{
    'onHand': onHand.toApiString(),
    'reserved': reserved.toApiString(),
    'available': available.toApiString(),
  };
}

/// One row of the customer's own price list, with the tiers that price it.
final class CatalogItem {
  CatalogItem({
    required this.id,
    required this.sku,
    required this.name,
    required this.currency,
    required this.unitPrice,
    required List<CatalogTier> tiers,
    required this.availability,
    this.imageKey,
    this.imageUrl,
  }) : tiers = List<CatalogTier>.unmodifiable(
         // The server sends the smallest minQty first; sorting here keeps the
         // selection correct even if a future gateway changes the order.
         <CatalogTier>[...tiers]..sort((a, b) => a.minQty.compareTo(b.minQty)),
       ) {
    if (this.tiers.isEmpty) {
      throw FormatException('catalog item $id has no price tiers');
    }
  }

  factory CatalogItem.fromJson(Map<String, Object?> json) {
    final String currency = MoneyScale.canonicalCode(json['currency'] as String);
    return CatalogItem(
      id: json['itemId'] as String,
      sku: json['itemSku'] as String,
      name: json['itemName'] as String,
      currency: currency,
      unitPrice: UnitPrice.fromJson(json['unitPrice'], currency),
      tiers: <CatalogTier>[
        for (final tier in json['tiers'] as List<Object?>)
          CatalogTier.fromJson(tier as Map<String, Object?>, currency),
      ],
      availability: json['availability'] == null
          ? null
          : CatalogAvailability.fromJson(json['availability'] as Map<String, Object?>),
      imageKey: json['imageKey'] as String?,
      imageUrl: json['imageUrl'] as String?,
    );
  }

  factory CatalogItem.fromDto(MeControllerCatalogResponseItemsItem item) {
    final String currency = MoneyScale.canonicalCode(item.currency);
    final availability = item.availability;
    return CatalogItem(
      id: item.itemId,
      sku: item.itemSku,
      name: item.itemName,
      currency: currency,
      unitPrice: UnitPrice.fromJson(item.unitPrice, currency),
      tiers: <CatalogTier>[
        for (final tier in item.tiers)
          CatalogTier(
            minQty: Quantity.fromJson(tier.minQty),
            unitPrice: UnitPrice.fromJson(tier.unitPrice, currency),
          ),
      ],
      availability: availability == null
          ? null
          : CatalogAvailability(
              onHand: Quantity.fromJson(availability.onHand),
              reserved: Quantity.fromJson(availability.reserved),
              available: Quantity.fromJson(availability.available),
            ),
      imageKey: item.imageKey,
      imageUrl: item.imageUrl,
    );
  }

  final String id;
  final String sku;
  final String name;
  final String currency;

  /// The smallest tier's price: what one unit costs before any break.
  final UnitPrice unitPrice;

  /// Every quantity break, smallest first; never empty.
  final List<CatalogTier> tiers;

  /// Null when inventory does not know this item.
  final CatalogAvailability? availability;

  /// True when inventory says no stock is available now.
  ///
  /// A null [availability] means inventory does not know the item; it is not
  /// an empty shelf, so the item stays purchasable.
  bool get isOutOfStock => availability != null && !availability!.isAvailable;

  /// The stock a customer may request now, or null when inventory does not
  /// know the item.
  Quantity? get availableStock => availability?.available;

  /// True when [quantity] can be requested now: the item is not out of stock
  /// and the quantity does not exceed the stock available.
  bool canOrder(Quantity quantity) {
    if (quantity.value <= Decimal.zero) return false;
    final CatalogAvailability? stock = availability;
    if (stock == null) return true;
    return stock.isAvailable && quantity.value <= stock.available.value;
  }

  /// The object-store key of the item's picture, when it has one.
  final String? imageKey;

  /// A short-lived signed link to the picture; null when there is none.
  final String? imageUrl;

  /// The price that applies to [quantity].
  ///
  /// Below the first break the first tier's price applies — the catalogue's
  /// "from" price is not a fee, it is the price of one unit.
  UnitPrice priceFor(Quantity quantity) {
    CatalogTier match = tiers.first;
    for (final tier in tiers) {
      if (quantity.compareTo(tier.minQty) < 0) break;
      match = tier;
    }
    return match.unitPrice;
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'itemId': id,
    'itemSku': sku,
    'itemName': name,
    'currency': currency,
    'unitPrice': unitPrice.toApiString(),
    'tiers': <Map<String, Object?>>[for (final tier in tiers) tier.toJson()],
    'availability': availability?.toJson(),
    'imageKey': imageKey,
    'imageUrl': imageUrl,
  };

  @override
  String toString() => 'CatalogItem($sku, $name)';
}

/// One page of the catalogue.
final class CatalogPage {
  const CatalogPage({
    required this.customerId,
    required this.priceListId,
    required this.priceListCode,
    required this.items,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory CatalogPage.fromJson(Map<String, Object?> json) {
    return CatalogPage(
      customerId: json['customerId'] as String,
      priceListId: json['priceListId'] as String?,
      priceListCode: json['priceListCode'] as String?,
      items: <CatalogItem>[
        for (final item in json['items'] as List<Object?>)
          CatalogItem.fromJson(item! as Map<String, Object?>),
      ],
      total: json['total'] as int,
      limit: json['limit'] as int,
      offset: json['offset'] as int,
    );
  }

  factory CatalogPage.fromDto(MeControllerCatalogResponse response) {
    return CatalogPage(
      customerId: response.customerId,
      priceListId: response.priceListId,
      priceListCode: response.priceListCode,
      items: <CatalogItem>[for (final item in response.items) CatalogItem.fromDto(item)],
      total: response.total,
      limit: response.limit,
      offset: response.offset,
    );
  }

  final String customerId;
  final String? priceListId;
  final String? priceListCode;
  final List<CatalogItem> items;
  final int total;
  final int limit;
  final int offset;

  bool get hasMore => offset + items.length < total;

  /// The shape the cache stores; [CatalogPage.fromJson] reads it back.
  Map<String, Object?> toJson() => <String, Object?>{
    'customerId': customerId,
    'priceListId': priceListId,
    'priceListCode': priceListCode,
    'items': <Map<String, Object?>>[for (final item in items) item.toJson()],
    'total': total,
    'limit': limit,
    'offset': offset,
  };
}
