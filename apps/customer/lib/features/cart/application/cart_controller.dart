import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../catalogue/domain/catalog_item.dart';
import '../domain/cart_line.dart';

/// The in-memory cart of this build.
///
/// C3 owns persistence, currency separation across restarts and the 100-line
/// cap's UI. C2.2 needs exactly one seam: adding a catalogue item at the tier
/// price of the chosen quantity. Keeping the state here, behind a provider,
/// means C3 can replace the store without touching the item-detail screen.
final cartControllerProvider = NotifierProvider<CartController, List<CartLine>>(CartController.new);

final class CartController extends Notifier<List<CartLine>> {
  /// design/02: a cart holds at most 100 lines.
  static const int maxLines = 100;

  @override
  List<CartLine> build() => const <CartLine>[];

  /// Adds [quantity] of [item], merging with the same item and currency.
  ///
  /// Returns false when the cart is full; the screen shows that as a business
  /// refusal rather than silently dropping the tap.
  bool add(CatalogItem item, Quantity quantity) {
    final int index = state.indexWhere(
      (line) => line.itemId == item.id && line.currency == item.currency,
    );
    if (index >= 0) {
      final CartLine current = state[index];
      final Quantity merged = Quantity(current.quantity.value + quantity.value);
      final List<CartLine> next = <CartLine>[...state];
      next[index] = CartLine.of(item, merged);
      state = List<CartLine>.unmodifiable(next);
      return true;
    }
    if (state.length >= maxLines) return false;
    state = List<CartLine>.unmodifiable(<CartLine>[...state, CartLine.of(item, quantity)]);
    return true;
  }

  /// Lines of one currency; money of two currencies never sums.
  List<CartLine> linesIn(String currency) => <CartLine>[
    for (final line in state)
      if (line.currency == currency) line,
  ];

  /// The estimated total of [currency]'s lines.
  Money estimatedTotal(String currency, MoneyScale scale) {
    var total = Money.zero(currency, scale);
    for (final line in linesIn(currency)) {
      total = total.add(line.estimatedTotal(scale));
    }
    return total;
  }

  void remove(String itemId, {String? currency}) {
    state = List<CartLine>.unmodifiable(<CartLine>[
      for (final line in state)
        if (line.itemId != itemId || (currency != null && line.currency != currency)) line,
    ]);
  }

  /// Clears the cart after a 201 (C3 owns the call site).
  void clear() => state = const <CartLine>[];
}
