import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../domain/customer_order.dart';
import 'order_providers.dart';

/// The status filter of the orders list; null is "every status".
final ordersStatusFilterProvider = NotifierProvider<OrdersStatusFilter, String?>(
  OrdersStatusFilter.new,
);

final class OrdersStatusFilter extends Notifier<String?> {
  @override
  String? build() => null;

  /// One chip at a time: the contract's `status` is a single value.
  void select(String? status) => state = state == status ? null : status;
}

/// The orders list as the screen renders it.
///
/// A failure is a value, not an `AsyncError`: rows already on screen stay while
/// a refresh fails, and an error state would throw them away.
final class OrdersState {
  const OrdersState({
    this.orders = const <CustomerOrder>[],
    this.total = 0,
    this.status,
    this.loadingFirstPage = false,
    this.loadingMore = false,
    this.refreshing = false,
    this.firstPageFailure,
    this.footerFailure,
    this.updatedAt,
  });

  final List<CustomerOrder> orders;
  final int total;
  final String? status;
  final bool loadingFirstPage;
  final bool loadingMore;
  final bool refreshing;
  final AppFailure? firstPageFailure;
  final AppFailure? footerFailure;
  final DateTime? updatedAt;

  bool get hasMore => orders.length < total;

  /// Whether any row on screen can still change, which decides auto-refresh.
  bool get hasNonTerminal => orders.any((order) => !order.isTerminal);

  OrdersState copyWith({
    List<CustomerOrder>? orders,
    int? total,
    String? status,
    bool? loadingFirstPage,
    bool? loadingMore,
    bool? refreshing,
    Object? firstPageFailure = _unset,
    Object? footerFailure = _unset,
    Object? updatedAt = _unset,
  }) {
    return OrdersState(
      orders: orders ?? this.orders,
      total: total ?? this.total,
      status: status ?? this.status,
      loadingFirstPage: loadingFirstPage ?? this.loadingFirstPage,
      loadingMore: loadingMore ?? this.loadingMore,
      refreshing: refreshing ?? this.refreshing,
      firstPageFailure: identical(firstPageFailure, _unset)
          ? this.firstPageFailure
          : firstPageFailure as AppFailure?,
      footerFailure: identical(footerFailure, _unset)
          ? this.footerFailure
          : footerFailure as AppFailure?,
      updatedAt: identical(updatedAt, _unset) ? this.updatedAt : updatedAt as DateTime?,
    );
  }

  static const Object _unset = Object();
}

/// The paged list of the customer's own orders.
final ordersControllerProvider = NotifierProvider<OrdersController, OrdersState>(
  OrdersController.new,
);

final class OrdersController extends Notifier<OrdersState> {
  /// The contract's default page for a list.
  static const int pageSize = 20;

  CancelToken? _token;
  int _generation = 0;
  bool _disposed = false;

  @override
  OrdersState build() {
    final String? status = ref.watch(ordersStatusFilterProvider);
    final int generation = ++_generation;

    _cancelInFlight();
    final CancelToken token = _token = CancelToken();
    _disposed = false;
    ref.onDispose(() {
      _disposed = true;
      _cancelInFlight();
    });

    unawaited(_loadFirstPage(status, token, generation));
    return OrdersState(status: status, loadingFirstPage: true);
  }

  /// Re-reads the first page; the rows stay on screen while it runs.
  Future<void> refresh() async {
    if (_disposed) return;
    final String? status = state.status;
    final int generation = ++_generation;

    _cancelInFlight();
    final CancelToken token = _token = CancelToken();

    state = state.copyWith(
      loadingFirstPage: state.orders.isEmpty,
      refreshing: state.orders.isNotEmpty,
      firstPageFailure: null,
      footerFailure: null,
    );
    await _fetchFirstPage(status, token, generation);
  }

  /// Reads the next page and appends it, dropping rows that repeat.
  Future<void> loadMore() async {
    if (_disposed || state.loadingFirstPage || state.loadingMore || state.refreshing) return;
    if (!state.hasMore) return;

    final int generation = _generation;
    final String? status = state.status;
    final int offset = state.orders.length;
    final CancelToken? token = _token;
    state = state.copyWith(loadingMore: true, footerFailure: null);

    try {
      final OrdersPage page = await ref
          .read(orderRepositoryProvider)
          .list(offset: offset, limit: pageSize, status: status, cancelToken: token);
      if (!_current(generation)) return;
      state = state.copyWith(
        orders: _merge(state.orders, page.orders),
        total: page.total,
        loadingMore: false,
        footerFailure: null,
      );
    } on AppFailure catch (failure) {
      if (!_current(generation)) return;
      state = state.copyWith(loadingMore: false, footerFailure: failure);
    } on Object catch (error, stackTrace) {
      if (!_current(generation)) return;
      _log('the orders next page failed unexpectedly', error, stackTrace);
      state = state.copyWith(
        loadingMore: false,
        footerFailure: UnknownFailure(cause: error.toString()),
      );
    }
  }

  Future<void> _loadFirstPage(String? status, CancelToken token, int generation) async {
    await _fetchFirstPage(status, token, generation);
  }

  Future<void> _fetchFirstPage(String? status, CancelToken token, int generation) async {
    try {
      final OrdersPage page = await ref
          .read(orderRepositoryProvider)
          .list(limit: pageSize, status: status, cancelToken: token);
      if (!_current(generation)) return;
      state = OrdersState(
        orders: page.orders,
        total: page.total,
        status: status,
        updatedAt: ref.read(clockProvider).now(),
      );
    } on AppFailure catch (failure) {
      if (!_current(generation)) return;
      state = state.copyWith(loadingFirstPage: false, refreshing: false, firstPageFailure: failure);
    } on Object catch (error, stackTrace) {
      if (!_current(generation)) return;
      _log('the orders first page failed unexpectedly', error, stackTrace);
      state = state.copyWith(
        loadingFirstPage: false,
        refreshing: false,
        firstPageFailure: UnknownFailure(cause: error.toString()),
      );
    }
  }

  bool _current(int generation) => !_disposed && generation == _generation;

  void _cancelInFlight() {
    final CancelToken? token = _token;
    if (token != null && !token.isCancelled) token.cancel();
    _token = null;
  }

  void _log(String message, Object error, StackTrace stackTrace) {
    if (_disposed) return;
    ref.read(loggerProvider).log(LogLevel.warning, message, error: error, stackTrace: stackTrace);
  }

  static List<CustomerOrder> _merge(List<CustomerOrder> existing, List<CustomerOrder> page) {
    final Set<String> seen = <String>{for (final order in existing) order.orderId};
    return <CustomerOrder>[
      ...existing,
      for (final order in page)
        if (seen.add(order.orderId)) order,
    ];
  }
}
