import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_money/bkdash_money.dart';

import '../../catalogue/data/catalog_repository.dart';
import '../../catalogue/domain/catalog_item.dart';
import '../domain/cart_line.dart';

/// What a revalidation of the cart found.
final class CartRevalidation {
  const CartRevalidation({required this.lines, this.failure});

  /// The lines with the catalogue's current price and availability, and a
  /// notice where one changed.
  final List<CartLine> lines;

  /// A catalogue read that failed; the lines keep their old snapshot and the
  /// screen says the check could not run.
  final AppFailure? failure;

  bool get isFailure => failure != null;

  /// The lines whose price moved or which the factory cannot serve.
  List<CartLine> get changed => <CartLine>[
    for (final line in lines)
      if (line.notice != null) line,
  ];
}

/// Re-reads the price list for the lines of one currency.
///
/// A line the factory reports out of stock or above the available quantity
/// stays in the cart with a notice, but is left out of the order and estimate
/// until the person lowers the quantity. An item that left this currency's
/// price list is marked unavailable. A fallback price in another currency is
/// not a price for this cart line, so it counts as unavailable here too.
final class CartRevalidator {
  CartRevalidator(this._repository);

  final CatalogRepository _repository;

  /// design/07: the catalogue page is 100 rows.
  static const int pageSize = 100;

  /// A ceiling on the pages one revalidation reads, so a huge list cannot turn
  /// opening the cart into unbounded traffic.
  static const int maxPages = 10;

  Future<CartRevalidation> revalidate({
    required String currency,
    required List<CartLine> lines,
  }) async {
    if (lines.isEmpty) return CartRevalidation(lines: lines);

    final Map<String, CatalogItem> current = <String, CatalogItem>{};
    try {
      for (var page = 0; page < maxPages; page++) {
        final CatalogPage result = await _repository.page(
          currency: currency,
          offset: page * pageSize,
          limit: pageSize,
        );
        for (final item in result.items) {
          current[item.id] = item;
        }
        if (!result.hasMore || result.items.isEmpty) break;
      }

      return CartRevalidation(
        lines: <CartLine>[for (final line in lines) _revalidateLine(line, current[line.itemId])],
      );
    } on AppFailure catch (failure) {
      return CartRevalidation(lines: lines, failure: failure);
    } on Object catch (error) {
      return CartRevalidation(
        lines: lines,
        failure: UnknownFailure(cause: error.toString()),
      );
    }
  }

  CartLine _revalidateLine(CartLine line, CatalogItem? fresh) {
    if (fresh == null || fresh.currency != line.currency) {
      return line.copyWith(notice: CartLineNotice.unavailable, previousUnitPrice: null);
    }

    final UnitPrice previous = line.unitPrice;
    final CartLine updated = line.copyWith(item: fresh, previousUnitPrice: null);
    final UnitPrice next = updated.unitPrice;

    if (next.compareTo(previous) != 0) {
      return updated.copyWith(notice: CartLineNotice.priceChanged, previousUnitPrice: previous);
    }
    final availability = fresh.availability;
    if (availability != null) {
      if (!availability.isAvailable) {
        return updated.copyWith(notice: CartLineNotice.outOfStock);
      }
      if (!fresh.canOrder(line.quantity)) {
        return updated.copyWith(notice: CartLineNotice.insufficientStock);
      }
    }
    return updated.copyWith(notice: null);
  }
}
