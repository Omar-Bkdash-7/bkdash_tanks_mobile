import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../data/orders_repository.dart';
import '../domain/sales_order.dart';

final ordersRepositoryProvider = Provider<OrdersSource>((ref) {
  return OrdersRepository(ref.watch(authStackProvider).http.dio);
});

/// The filters the orders list sends.
final class OrdersQuery {
  const OrdersQuery({this.search = '', this.status, this.source, this.customerId});

  final String search;
  final OrderStatus? status;
  final OrderSource? source;
  final String? customerId;

  OrdersQuery withSearch(String value) =>
      OrdersQuery(search: value, status: status, source: source, customerId: customerId);

  @override
  bool operator ==(Object other) =>
      other is OrdersQuery &&
      other.search == search &&
      other.status == status &&
      other.source == source &&
      other.customerId == customerId;

  @override
  int get hashCode => Object.hash(search, status, source, customerId);
}

final class OrdersState {
  const OrdersState({
    this.items = const <SalesOrder>[],
    this.total = 0,
    this.query = const OrdersQuery(),
    this.loading = false,
    this.loadingMore = false,
    this.failure,
    this.moreFailure,
    this.forbidden = false,
  });

  final List<SalesOrder> items;
  final int total;
  final OrdersQuery query;
  final bool loading;
  final bool loadingMore;
  final AppFailure? failure;
  final AppFailure? moreFailure;
  final bool forbidden;

  bool get hasMore => items.length < total;
  bool get loadingFirstPage => loading && items.isEmpty;
  String? get errorMessage => failure?.message;
  String? get footerErrorMessage => moreFailure?.message;
}

final ordersControllerProvider = NotifierProvider<OrdersController, OrdersState>(
  OrdersController.new,
);

/// The orders list of design/03 (S2.4): search, the status and source chips,
/// and the same paging rule as the other lists.
final class OrdersController extends Notifier<OrdersState> {
  static const int pageSize = 20;

  int _generation = 0;
  bool _bootPending = false;

  @override
  OrdersState build() {
    _bootPending = true;
    Future<void>.microtask(() async {
      _bootPending = false;
      if (!ref.mounted) return;
      await refresh();
    });
    return const OrdersState(loading: true);
  }

  /// Folds a deep link's customer into the lookups, as the customers list does
  /// with its status.
  ///
  /// Entering `/sales/orders` without a `customerId` clears the scope a previous
  /// visit left behind, so the list never hides orders under a filter the URL
  /// no longer shows.
  void applyCustomer(String? customerId) {
    if (customerId == state.query.customerId) return;
    final OrdersQuery next = OrdersQuery(
      search: state.query.search,
      status: state.query.status,
      source: state.query.source,
      customerId: customerId,
    );
    if (_bootPending) {
      state = OrdersState(query: next, loading: true);
      return;
    }
    unawaited(refresh(query: next));
  }

  Future<void> refresh({OrdersQuery? query}) async {
    final int generation = ++_generation;
    final OrdersQuery effective = query ?? state.query;
    final bool sameQuery = effective == state.query;
    state = OrdersState(
      query: effective,
      items: sameQuery ? state.items : const <SalesOrder>[],
      total: sameQuery ? state.total : 0,
      loading: true,
    );
    try {
      final OrderPage page = await ref
          .read(ordersRepositoryProvider)
          .list(
            search: effective.search,
            status: effective.status,
            source: effective.source,
            customerId: effective.customerId,
            limit: pageSize,
          );
      if (!ref.mounted || generation != _generation) return;
      state = OrdersState(items: page.orders, total: page.total, query: effective);
    } on ForbiddenFailure {
      if (!ref.mounted || generation != _generation) return;
      state = OrdersState(query: effective, forbidden: true);
    } on AppFailure catch (failure) {
      if (!ref.mounted || generation != _generation) return;
      state = OrdersState(query: effective, failure: failure);
    } on Object catch (error, stackTrace) {
      if (!ref.mounted || generation != _generation) return;
      ref
          .read(loggerProvider)
          .log(LogLevel.error, 'could not read the orders', error: error, stackTrace: stackTrace);
      state = OrdersState(
        query: effective,
        failure: UnknownFailure(cause: error),
      );
    }
  }

  Future<void> loadMore() async {
    if (state.loading || state.loadingMore || !state.hasMore) return;
    final int generation = _generation;
    final OrdersQuery query = state.query;
    state = OrdersState(items: state.items, total: state.total, query: query, loadingMore: true);
    try {
      final OrderPage page = await ref
          .read(ordersRepositoryProvider)
          .list(
            search: query.search,
            status: query.status,
            source: query.source,
            customerId: query.customerId,
            limit: pageSize,
            offset: state.items.length,
          );
      if (!ref.mounted || generation != _generation) return;
      state = OrdersState(
        items: <SalesOrder>[...state.items, ...page.orders],
        total: page.total,
        query: query,
      );
    } on AppFailure catch (failure) {
      if (!ref.mounted || generation != _generation) return;
      state = OrdersState(
        items: state.items,
        total: state.total,
        query: query,
        moreFailure: failure,
      );
    } on Object catch (error, stackTrace) {
      if (!ref.mounted || generation != _generation) return;
      ref
          .read(loggerProvider)
          .log(
            LogLevel.error,
            'could not read the next page of orders',
            error: error,
            stackTrace: stackTrace,
          );
      state = OrdersState(
        items: state.items,
        total: state.total,
        query: query,
        moreFailure: UnknownFailure(cause: error),
      );
    }
  }

  /// The chips report `status:<WIRE>` and `source:<WIRE>` in one request.
  void applyFilters(Set<String> ids) {
    OrderStatus? status;
    OrderSource? source;
    for (final id in ids) {
      if (id.startsWith('status:')) {
        status = OrderStatus.tryParse(id.substring('status:'.length));
      } else if (id.startsWith('source:')) {
        source = OrderSource.tryParse(id.substring('source:'.length));
      }
    }
    unawaited(
      refresh(
        query: OrdersQuery(
          search: state.query.search,
          status: status,
          source: source,
          customerId: state.query.customerId,
        ),
      ),
    );
  }

  void search(String text) => unawaited(refresh(query: state.query.withSearch(text.trim())));
}

/// One order with its lines; a transition re-reads it.
final orderProvider = FutureProvider.autoDispose.family<SalesOrder, String>((ref, orderId) {
  return ref.watch(ordersRepositoryProvider).get(orderId);
});

/// The three transitions and the create, each with the caller's key.
///
/// A transition answers the new order snapshot, so the screen shows the state
/// the server accepted instead of the one it hoped for.
final class OrderWrites {
  OrderWrites(this._ref);

  final Ref _ref;

  OrdersSource get _source => _ref.read(ordersRepositoryProvider);

  Future<SalesOrder> create(SalesDocumentDraft draft, {required String idempotencyKey}) async {
    final SalesOrder order = await _source.create(draft, idempotencyKey: idempotencyKey);
    unawaited(_ref.read(ordersControllerProvider.notifier).refresh());
    return order;
  }

  Future<SalesOrder> confirm(String orderId, {required String idempotencyKey}) async {
    final SalesOrder order = await _source.confirm(orderId, idempotencyKey: idempotencyKey);
    _after(orderId);
    return order;
  }

  Future<SalesOrder> reject(
    String orderId, {
    required String reason,
    required String idempotencyKey,
  }) async {
    final SalesOrder order = await _source.reject(
      orderId,
      reason: reason,
      idempotencyKey: idempotencyKey,
    );
    _after(orderId);
    return order;
  }

  Future<SalesOrder> cancel(
    String orderId, {
    required String reason,
    required String idempotencyKey,
  }) async {
    final SalesOrder order = await _source.cancel(
      orderId,
      reason: reason,
      idempotencyKey: idempotencyKey,
    );
    _after(orderId);
    return order;
  }

  void _after(String orderId) {
    _ref.invalidate(orderProvider(orderId));
    unawaited(_ref.read(ordersControllerProvider.notifier).refresh());
  }
}

final orderWritesProvider = Provider<OrderWrites>(OrderWrites.new);
