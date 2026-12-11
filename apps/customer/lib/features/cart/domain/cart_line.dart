import 'package:bkdash_money/bkdash_money.dart';

import '../../catalogue/domain/catalog_item.dart';

/// One line of the in-memory cart.
///
/// The unit price is a snapshot of the tier that applied when the line was
/// added; C3 revalidates it when the cart opens, because the factory may have
/// changed the list since. The line total is always recomputed from the
/// [Money] types, never stored as a double.
final class CartLine {
  const CartLine({
    required this.itemId,
    required this.sku,
    required this.name,
    required this.currency,
    required this.quantity,
    required this.unitPrice,
  });

  factory CartLine.of(CatalogItem item, Quantity quantity) {
    return CartLine(
      itemId: item.id,
      sku: item.sku,
      name: item.name,
      currency: item.currency,
      quantity: quantity,
      unitPrice: item.priceFor(quantity),
    );
  }

  final String itemId;
  final String sku;
  final String name;
  final String currency;
  final Quantity quantity;
  final UnitPrice unitPrice;

  Money estimatedTotal(MoneyScale scale) => lineTotal(quantity, unitPrice, scale);

  CartLine copyWith({Quantity? quantity, UnitPrice? unitPrice}) {
    return CartLine(
      itemId: itemId,
      sku: sku,
      name: name,
      currency: currency,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
    );
  }

  @override
  String toString() => 'CartLine($sku, $quantity)';
}
