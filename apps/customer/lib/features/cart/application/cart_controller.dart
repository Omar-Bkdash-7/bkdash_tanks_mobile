import 'dart:async';

import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../catalogue/application/catalogue_providers.dart';
import '../../catalogue/domain/catalog_item.dart';
import '../data/cart_store.dart';
import '../domain/cart_line.dart';
import 'cart_revalidation.dart';

/// The platform store the app writes; a test overrides it with an in-memory one.
final cartStoreProvider = Provider<CartStore>((ref) => SharedPreferencesCartStore());

/// The user id that owns the cart, or null while signed out.
///
/// It is a provider of its own so the cart reacts to a session change (a
/// logout empties it) without every test of the cart having to build the auth
/// stack: a cart test overrides this one value.
final cartOwnerProvider = Provider<String?>((ref) {
  final SessionState session = ref.watch(sessionStateProvider);
  return session is SessionSignedIn ? session.session.userId : null;
});

/// Revalidation reads the same catalogue repository as the catalogue screen.
final cartRevalidatorProvider = Provider<CartRevalidator>((ref) {
  return CartRevalidator(ref.watch(catalogRepositoryProvider));
});

/// The cart as the screens render it.
final class CartState {
  const CartState({
    this.lines = const <CartLine>[],
    this.loading = false,
    this.ownerId,
    this.revalidating = false,
    this.revalidationFailure,
  });

  final List<CartLine> lines;

  /// The stored cart is being read; the screen shows a skeleton.
  final bool loading;

  /// The user the lines belong to; null while signed out.
  final String? ownerId;

  /// The catalogue check of this currency is running.
  final bool revalidating;

  /// The catalogue check could not run; the lines keep their old prices.
  final AppFailure? revalidationFailure;

  bool get isEmpty => lines.isEmpty;

  CartState copyWith({
    List<CartLine>? lines,
    bool? loading,
    Object? ownerId = _unset,
    bool? revalidating,
    Object? revalidationFailure = _unset,
  }) {
    return CartState(
      lines: lines ?? this.lines,
      loading: loading ?? this.loading,
      ownerId: identical(ownerId, _unset) ? this.ownerId : ownerId as String?,
      revalidating: revalidating ?? this.revalidating,
      revalidationFailure: identical(revalidationFailure, _unset)
          ? this.revalidationFailure
          : revalidationFailure as AppFailure?,
    );
  }

  static const Object _unset = Object();
}

/// The local cart of design/03: per user, persisted, currency-separated.
///
/// Everything the item-detail screen needs is [add]; everything the cart and
/// checkout screens need is [linesIn], [estimatedTotal] and [clear]. A change
/// is written to the store behind the state, so a write that fails is logged
/// and never blocks the tap that asked for it.
final cartControllerProvider = NotifierProvider<CartController, CartState>(CartController.new);

/// Why adding an item to the cart did or did not succeed.
enum CartAddResult { added, cartFull, outOfStock, insufficientStock }

final class CartController extends Notifier<CartState> {
  /// design/02: a cart holds at most 100 lines.
  static const int maxLines = 100;

  int _generation = 0;
  bool _mutated = false;
  bool _disposed = false;

  @override
  CartState build() {
    final String? ownerId = ref.watch(cartOwnerProvider);
    final int generation = ++_generation;
    _mutated = false;
    ref.onDispose(() {
      _disposed = true;
    });

    if (ownerId == null) return const CartState();

    unawaited(_load(ownerId, generation));
    return CartState(ownerId: ownerId, loading: true);
  }

  Future<void> _load(String ownerId, int generation) async {
    try {
      final List<CartLine> stored = await ref.read(cartStoreProvider).read(ownerId);
      if (!_current(generation)) return;
      // A tap that arrived before the disk read finished owns the newer state.
      if (_mutated) {
        state = state.copyWith(loading: false);
        return;
      }
      state = CartState(lines: stored, ownerId: ownerId);
    } on Object catch (error, stackTrace) {
      if (!_current(generation)) return;
      _log('the stored cart could not be read', error, stackTrace);
      state = state.copyWith(loading: false);
    }
  }

  /// Lines of one currency; money of two currencies never sums.
  List<CartLine> linesIn(String currency) => <CartLine>[
    for (final line in state.lines)
      if (line.currency == currency) line,
  ];

  /// The estimated total of [currency]'s orderable lines.
  ///
  /// An item that left the price list is kept on screen with its notice, but it
  /// cannot be part of the order, so it is not part of the estimate the review
  /// step repeats either.
  Money estimatedTotal(String currency, MoneyScale scale) {
    var total = Money.zero(currency, scale);
    for (final line in linesIn(currency)) {
      if (!line.isOrderable) continue;
      total = total.add(line.estimatedTotal(scale));
    }
    return total;
  }

  /// Adds [quantity] of [item], merging with the same item and currency.
  ///
  /// Returns false when the cart is full, the item is out of stock or the
  /// quantity exceeds the stock available; the screen shows that as a business
  /// refusal rather than silently dropping the tap.
  bool add(CatalogItem item, Quantity quantity) => tryAdd(item, quantity) == CartAddResult.added;

  /// Adds [quantity] of [item] and says why when it is refused.
  CartAddResult tryAdd(CatalogItem item, Quantity quantity) {
    final int index = state.lines.indexWhere(
      (line) => line.itemId == item.id && line.currency == item.currency,
    );
    final Quantity nextQuantity = index >= 0
        ? Quantity(state.lines[index].quantity.value + quantity.value)
        : quantity;
    if (item.isOutOfStock) return CartAddResult.outOfStock;
    if (!item.canOrder(nextQuantity)) return CartAddResult.insufficientStock;
    if (index >= 0) {
      final List<CartLine> next = <CartLine>[...state.lines];
      next[index] = CartLine.of(item, nextQuantity);
      _setLines(next);
      return CartAddResult.added;
    }
    if (state.lines.length >= maxLines) return CartAddResult.cartFull;
    _setLines(<CartLine>[...state.lines, CartLine.of(item, quantity)]);
    return CartAddResult.added;
  }

  /// Replaces the quantity of one line and re-prices it from its own snapshot.
  ///
  /// Returns false and leaves the line unchanged when the item left the price
  /// list, is out of stock or the quantity would exceed the stock available.
  /// A notice is cleared on success: the person is now looking at the line and
  /// at the quantity that produced the price. An unavailable line cannot be
  /// brought back by editing its quantity from the stale snapshot.
  bool setQuantity(String itemId, String currency, Quantity quantity) {
    if (quantity.value <= Decimal.zero) return false;
    final int index = state.lines.indexWhere(
      (line) => line.itemId == itemId && line.currency == currency,
    );
    if (index < 0) return false;
    final CartLine target = state.lines[index];
    if (target.notice == CartLineNotice.unavailable ||
        target.item.isOutOfStock ||
        !target.item.canOrder(quantity)) {
      return false;
    }
    _setLines(<CartLine>[
      for (final line in state.lines)
        if (line.itemId == itemId && line.currency == currency)
          line.copyWith(quantity: Quantity(quantity.value), notice: null, previousUnitPrice: null)
        else
          line,
    ]);
    return true;
  }

  void remove(String itemId, {String? currency}) {
    _setLines(<CartLine>[
      for (final line in state.lines)
        if (line.itemId != itemId || (currency != null && line.currency != currency)) line,
    ]);
  }

  /// Stores the result of a revalidation and flags what changed.
  void applyRevalidation(String currency, List<CartLine> updated) {
    _setLines(<CartLine>[
      for (final line in state.lines)
        if (line.currency == currency) _match(updated, line) ?? line else line,
    ]);
  }

  void setRevalidating(bool value) {
    if (_disposed) return;
    state = state.copyWith(revalidating: value, revalidationFailure: null);
  }

  void setRevalidationFailure(AppFailure? failure) {
    if (_disposed) return;
    state = state.copyWith(revalidationFailure: failure, revalidating: false);
  }

  /// Clears one currency's lines after that order was accepted.
  void clearCurrency(String currency) {
    _setLines(<CartLine>[
      for (final line in state.lines)
        if (line.currency != currency) line,
    ]);
  }

  /// Clears every line; the cart screen's "empty the cart" and the tests use it.
  void clear() => _setLines(const <CartLine>[]);

  /// Replaces the cart's lines with [lines]; Order again uses it.
  ///
  /// The cap still applies: a reorder that would exceed 100 lines keeps as many
  /// as fit and the caller reports the rest as not added.
  void replaceWith(List<CartLine> lines) {
    _setLines(<CartLine>[...lines].take(maxLines).toList(growable: false));
  }

  void _setLines(List<CartLine> next) {
    _mutated = true;
    state = state.copyWith(lines: List<CartLine>.unmodifiable(next), loading: false);
    unawaited(_persist(next));
  }

  Future<void> _persist(List<CartLine> lines) async {
    final String? ownerId = state.ownerId;
    if (ownerId == null) return;
    try {
      await ref.read(cartStoreProvider).write(ownerId, lines);
    } on Object catch (error, stackTrace) {
      _log('the cart could not be saved', error, stackTrace);
    }
  }

  bool _current(int generation) => !_disposed && generation == _generation;

  void _log(String message, Object error, StackTrace stackTrace) {
    if (_disposed) return;
    ref.read(loggerProvider).log(LogLevel.warning, message, error: error, stackTrace: stackTrace);
  }

  static CartLine? _match(List<CartLine> updated, CartLine line) {
    for (final candidate in updated) {
      if (candidate.itemId == line.itemId) return candidate;
    }
    return null;
  }
}

/// The currency the cart screen shows, from the same switch as the catalogue.
final cartCurrencyProvider = NotifierProvider<CartCurrencyController, String?>(
  CartCurrencyController.new,
);

final class CartCurrencyController extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String currency) => state = currency;
}

/// The cart's currency: the explicit choice, else the catalogue's.
final cartEffectiveCurrencyProvider = Provider<String>((ref) {
  final List<String> currencies = ref.watch(catalogueCurrencyOptionsProvider);
  final String? selected = ref.watch(cartCurrencyProvider);
  if (selected != null && currencies.contains(selected)) return selected;
  return ref.watch(catalogueEffectiveCurrencyProvider);
});
