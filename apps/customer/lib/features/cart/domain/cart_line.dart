import 'package:bkdash_money/bkdash_money.dart';

import '../../catalogue/domain/catalog_item.dart';

/// What a revalidation found wrong with a line.
///
/// A line is never dropped silently: an item that left the price list, a line
/// the factory has no stock for and a price that moved are all shown with the
/// copy that explains them (design/02).
enum CartLineNotice {
  /// The item is no longer in this customer's price list.
  unavailable,

  /// The item is priced but the factory reports no available stock.
  outOfStock,

  /// The quantity on the line exceeds the stock available now.
  insufficientStock,

  /// The catalogue now prices this quantity differently.
  priceChanged,
}

/// One line of the cart.
///
/// It holds the catalogue row as it was when the line was added, so the tier
/// and the price are always recomputed through `bkdash_money` instead of being
/// stored as a double. C3 revalidates that snapshot against the catalogue when
/// the cart opens, because the factory may have changed the list since.
final class CartLine {
  const CartLine({required this.item, required this.quantity, this.notice, this.previousUnitPrice});

  factory CartLine.of(CatalogItem item, Quantity quantity) {
    return CartLine(item: item, quantity: quantity);
  }

  /// Reads a line back from the device.
  ///
  /// The notice is not stored: it is the result of a revalidation that belongs
  /// to this session, and a stale warning on the next launch would be wrong.
  factory CartLine.fromJson(Map<String, Object?> json) {
    return CartLine(
      item: CatalogItem.fromJson(json['item'] as Map<String, Object?>),
      quantity: Quantity.fromJson(json['quantity']),
    );
  }

  final CatalogItem item;
  final Quantity quantity;

  /// The last revalidation's finding, or null when the line is fine.
  final CartLineNotice? notice;

  /// The price the line had before revalidation changed it.
  final UnitPrice? previousUnitPrice;

  String get itemId => item.id;
  String get sku => item.sku;
  String get name => item.name;
  String get currency => item.currency;

  /// The tier price of [quantity] from the line's snapshot.
  UnitPrice get unitPrice => item.priceFor(quantity);

  /// The rounded line total; the scale comes from `/v1/config`.
  Money estimatedTotal(MoneyScale scale) => lineTotal(quantity, unitPrice, scale);

  bool get isUnavailable => notice == CartLineNotice.unavailable;

  /// True when the line may be part of an order: the item is still priced, it
  /// is not out of stock and the quantity does not exceed the stock available.
  bool get isOrderable =>
      notice != CartLineNotice.unavailable &&
      notice != CartLineNotice.outOfStock &&
      notice != CartLineNotice.insufficientStock &&
      item.canOrder(quantity);

  CartLine copyWith({
    CatalogItem? item,
    Quantity? quantity,
    Object? notice = _unset,
    Object? previousUnitPrice = _unset,
  }) {
    return CartLine(
      item: item ?? this.item,
      quantity: quantity ?? this.quantity,
      notice: identical(notice, _unset) ? this.notice : notice as CartLineNotice?,
      previousUnitPrice: identical(previousUnitPrice, _unset)
          ? this.previousUnitPrice
          : previousUnitPrice as UnitPrice?,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'item': item.toJson(),
    'quantity': quantity.toApiString(),
  };

  @override
  String toString() => 'CartLine($sku, $quantity)';

  static const Object _unset = Object();
}
