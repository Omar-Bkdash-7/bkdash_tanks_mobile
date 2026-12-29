import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_money/bkdash_money.dart';

import '../../cart/domain/cart_line.dart';
import '../../catalogue/data/catalog_repository.dart';
import '../../catalogue/domain/catalog_item.dart';
import '../domain/customer_order.dart';

/// One line whose price moved since the order was placed.
final class ReorderPriceChange {
  const ReorderPriceChange({required this.name, required this.from, required this.to});

  final String name;
  final UnitPrice from;
  final UnitPrice to;
}

/// What "Order again" would put in the cart.
final class ReorderPlan {
  const ReorderPlan({
    required this.lines,
    required this.unavailable,
    required this.priceChanges,
    this.failure,
  });

  /// The lines to add, priced by the current catalogue at the old quantity.
  final List<CartLine> lines;

  /// Items the price list no longer has, by name; never dropped silently.
  final List<String> unavailable;

  /// Items whose current price differs from the order's.
  final List<ReorderPriceChange> priceChanges;

  /// The catalogue could not be read; the cart is left untouched.
  final AppFailure? failure;

  bool get hasChanges => unavailable.isNotEmpty || priceChanges.isNotEmpty;
}

/// Copies an order's lines into the cart at today's prices and availability.
///
/// design/02: the quantities are preserved exactly, an item that left the price
/// list is listed for the person rather than dropped, and a moved price is
/// reported before anything is added.
final class ReorderService {
  ReorderService(this._repository);

  final CatalogRepository _repository;

  static const int pageSize = 100;
  static const int maxPages = 10;

  Future<ReorderPlan> plan(CustomerOrder order) async {
    try {
      final Map<String, CatalogItem> current = <String, CatalogItem>{};
      for (var page = 0; page < maxPages; page++) {
        final CatalogPage result = await _repository.page(
          currency: order.currency,
          offset: page * pageSize,
          limit: pageSize,
        );
        for (final item in result.items) {
          current[item.id] = item;
        }
        if (!result.hasMore || result.items.isEmpty) break;
      }

      final List<CartLine> lines = <CartLine>[];
      final List<String> unavailable = <String>[];
      final List<ReorderPriceChange> changes = <ReorderPriceChange>[];

      for (final line in order.lines) {
        final CatalogItem? item = current[line.itemId];
        // A fallback price in another currency is not a price for this order's
        // currency, and comparing the two currencies is meaningless.
        if (item == null || item.currency != order.currency) {
          unavailable.add(line.name);
          continue;
        }
        final Quantity quantity = Quantity.parse(line.quantity);
        if (!item.canOrder(quantity)) {
          unavailable.add(line.name);
          continue;
        }
        final CartLine cartLine = CartLine.of(item, quantity);
        if (cartLine.unitPrice.compareTo(UnitPrice.parse(line.unitPrice, order.currency)) != 0) {
          changes.add(
            ReorderPriceChange(
              name: line.name,
              from: UnitPrice.parse(line.unitPrice, order.currency),
              to: cartLine.unitPrice,
            ),
          );
        }
        lines.add(cartLine);
      }

      return ReorderPlan(lines: lines, unavailable: unavailable, priceChanges: changes);
    } on AppFailure catch (failure) {
      return _failed(failure);
    } on Object catch (error) {
      return _failed(UnknownFailure(cause: error.toString()));
    }
  }

  static ReorderPlan _failed(AppFailure failure) {
    return ReorderPlan(
      lines: const <CartLine>[],
      unavailable: const <String>[],
      priceChanges: const <ReorderPriceChange>[],
      failure: failure,
    );
  }
}
