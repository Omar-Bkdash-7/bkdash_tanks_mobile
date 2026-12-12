import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/stock.dart';
import 'inventory_providers.dart';
import 'paged_list.dart';

/// One item's live quantities, the source of the item detail (S4.1).
///
/// The contract has no `GET /v1/items/:id` and no `itemId` filter on
/// `GET /v1/stock/balances`, so the detail reads the quantities from
/// `POST /v1/stock/availability`, which takes the item id in its body. The
/// item's name, unit and cost come from the balance row the caller opened.
final itemAvailabilityProvider = FutureProvider.autoDispose.family<AvailabilityLine, String>((
  ref,
  itemId,
) async {
  final AvailabilityResult result = await ref.read(stockRepositoryProvider).availability(
    <AvailabilityRequestLine>[
      AvailabilityRequestLine(itemId: itemId, quantity: Quantity(Decimal.one)),
    ],
  );
  for (final line in result.lines) {
    if (line.itemId == itemId) return line;
  }
  throw const NotFoundFailure(message: 'This item is not in the answer.');
});

/// Item labels for a document whose lines carry only an `itemId`.
///
/// The contract's adjustment lines have no name or SKU, so the detail reads the
/// first page of balances once and maps what it finds. A line beyond that page
/// falls back to its short id, which is still enough to look the item up.
final balanceLabelsProvider = FutureProvider.autoDispose<Map<String, StockBalance>>((ref) async {
  final StockBalancePage page = await ref.watch(stockRepositoryProvider).balances(limit: 100);
  return <String, StockBalance>{for (final balance in page.balances) balance.itemId: balance};
});

/// The filter of the balances view (S4.2).
///
/// `lowStockOnly` is a query parameter of the gateway's balances schema, so the
/// server hides the safe rows instead of the app filtering one page.
final class BalancesQuery {
  const BalancesQuery({this.lowStockOnly = false});

  final bool lowStockOnly;

  @override
  bool operator ==(Object other) => other is BalancesQuery && other.lowStockOnly == lowStockOnly;

  @override
  int get hashCode => lowStockOnly.hashCode;
}

final balancesControllerProvider =
    NotifierProvider<BalancesController, PagedState<StockBalance, BalancesQuery>>(
      BalancesController.new,
    );

/// Every item's on-hand, reserved and available quantity.
final class BalancesController extends PagedController<StockBalance, BalancesQuery> {
  BalancesController() : super(const BalancesQuery());

  @override
  String get listLabel => 'the stock balances';

  @override
  Object keyOf(StockBalance balance) => balance.itemId;

  @override
  Future<PagedPage<StockBalance>> fetchPage({
    required BalancesQuery query,
    required int limit,
    required int offset,
  }) async {
    final StockBalancePage page = await ref
        .read(stockRepositoryProvider)
        .balances(lowStockOnly: query.lowStockOnly, limit: limit, offset: offset);
    return PagedPage<StockBalance>(
      items: page.balances,
      total: page.total,
      costsVisible: page.costsVisible,
    );
  }

  /// The low-stock chip.
  void setLowStockOnly(bool lowStockOnly) {
    final BalancesQuery next = BalancesQuery(lowStockOnly: lowStockOnly);
    if (next == state.query) return;
    state = PagedState<StockBalance, BalancesQuery>(query: next, loading: true);
    if (bootPending) return;
    unawaited(refresh());
  }
}

/// The filters of the ledger (S4.2): item, movement kind and a date window.
final class LedgerQuery {
  const LedgerQuery({this.itemId, this.type, this.from, this.to});

  final String? itemId;
  final MovementType? type;
  final BusinessDate? from;
  final BusinessDate? to;

  LedgerQuery copyWith({
    String? itemId,
    MovementType? type,
    BusinessDate? from,
    BusinessDate? to,
    bool clearType = false,
    bool clearFrom = false,
    bool clearTo = false,
  }) {
    return LedgerQuery(
      itemId: itemId ?? this.itemId,
      type: clearType ? null : type ?? this.type,
      from: clearFrom ? null : from ?? this.from,
      to: clearTo ? null : to ?? this.to,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is LedgerQuery &&
      other.itemId == itemId &&
      other.type == type &&
      other.from == from &&
      other.to == to;

  @override
  int get hashCode => Object.hash(itemId, type, from, to);
}

final ledgerControllerProvider =
    NotifierProvider<LedgerController, PagedState<StockMovement, LedgerQuery>>(
      LedgerController.new,
    );

/// The append-only stock history.
///
/// The quantities keep their sign: a sale is negative. The screen decides how
/// to show that sign, so the controller never rewrites a value.
final class LedgerController extends PagedController<StockMovement, LedgerQuery> {
  LedgerController() : super(const LedgerQuery());

  @override
  String get listLabel => 'the stock ledger';

  @override
  Object keyOf(StockMovement movement) => movement.movementId;

  @override
  Future<PagedPage<StockMovement>> fetchPage({
    required LedgerQuery query,
    required int limit,
    required int offset,
  }) async {
    final MovementPage page = await ref
        .read(stockRepositoryProvider)
        .ledger(
          itemId: query.itemId,
          type: query.type,
          from: query.from,
          to: query.to,
          limit: limit,
          offset: offset,
        );
    return PagedPage<StockMovement>(
      items: page.movements,
      total: page.total,
      costsVisible: page.costsVisible,
    );
  }

  /// Applies a filter; a new window drops the rows of the old one.
  void apply(LedgerQuery next) {
    if (next == state.query) return;
    state = PagedState<StockMovement, LedgerQuery>(query: next, loading: true);
    if (bootPending) return;
    unawaited(refresh());
  }

  /// The kind chip; `null` clears it.
  void setType(MovementType? type) =>
      apply(state.query.copyWith(type: type, clearType: type == null));
}
