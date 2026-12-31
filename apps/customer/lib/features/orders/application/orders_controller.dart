import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../domain/customer_order.dart';
import 'order_providers.dart';

/// The status filters of the orders list; an empty set is "every status".
final ordersStatusFilterProvider = NotifierProvider<OrdersStatusFilter, Set<String>>(
  OrdersStatusFilter.new,
);

final class OrdersStatusFilter extends Notifier<Set<String>> {
  @override
  Set<String> build() => const <String>{};

  /// Toggles one status in the selection; null clears every status.
  void select(String? status) {
    if (status == null) {
      if (state.isEmpty) return;
      state = const <String>{};
      return;
    }
    final Set<String> next = <String>{...state};
    if (!next.remove(status)) next.add(status);
    state = Set<String>.unmodifiable(next);
  }

  /// Replaces the selection with [statuses]; an empty set shows every status.
  ///
  /// Re-sending the same selection is a no-op so the list is not rebuilt and
  /// re-read for a chip tap that changed nothing.
  void setAll(Set<String> statuses) {
    if (state.length == statuses.length && state.containsAll(statuses)) return;
    state = Set<String>.unmodifiable(statuses);
  }
}

/// The orders list as the screen renders it.
///
/// A failure is a value, not an `AsyncError`: rows already on screen stay while
/// a refresh fails, and an error state would throw them away.
final class OrdersState {
  const OrdersState({
    this.orders = const <CustomerOrder>[],
    this.total = 0,
    this.fetched = 0,
    this.statuses = const <String>{},
    this.loadingFirstPage = false,
    this.loadingMore = false,
    this.refreshing = false,
    this.firstPageFailure,
    this.footerFailure,
    this.updatedAt,
  });

  final List<CustomerOrder> orders;
  final int total;

  /// How many rows the server has returned so far; it is the next offset. With
  /// more than one status the server cannot filter, so rows of other statuses
  /// were read and dropped between [orders].
  final int fetched;

  /// The statuses selected on screen; empty means every status.
  final Set<String> statuses;

  /// The single wire status, when exactly one is selected.
  String? get status => statuses.length == 1 ? statuses.first : null;

  final bool loadingFirstPage;
  final bool loadingMore;
  final bool refreshing;
  final AppFailure? firstPageFailure;
  final AppFailure? footerFailure;
  final DateTime? updatedAt;

  bool get hasMore => fetched < total;

  /// Whether any row on screen can still change, or a selected non-terminal
  /// status (or every status, when none is selected) may still have matching
  /// rows on pages not read yet, which decides auto-refresh. Several statuses
  /// are filtered on the device while the server pages unfiltered rows, so
  /// visible rows alone are not enough.
  bool get hasNonTerminal {
    if (orders.any((order) => !order.isTerminal)) return true;
    if (!hasMore) return false;
    return statuses.isEmpty || statuses.any((status) => !OrderStatus.fromWire(status).isTerminal);
  }

  OrdersState copyWith({
    List<CustomerOrder>? orders,
    int? total,
    int? fetched,
    Set<String>? statuses,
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
      fetched: fetched ?? this.fetched,
      statuses: statuses ?? this.statuses,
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

  /// How many server pages one load call may read while skipping rows of the
  /// other statuses in a multi-status filter. The footer's load-more continues
  /// from [OrdersState.fetched] if a list is longer than this; the ceiling keeps
  /// one call from walking a huge list when nothing matches.
  static const int pagesPerBatch = 20;

  CancelToken? _token;
  int _generation = 0;
  bool _disposed = false;

  @override
  OrdersState build() {
    final Set<String> statuses = ref.watch(ordersStatusFilterProvider);
    final int generation = ++_generation;

    _cancelInFlight();
    final CancelToken token = _token = CancelToken();
    _disposed = false;
    ref.onDispose(() {
      _disposed = true;
      _cancelInFlight();
    });

    unawaited(_loadFirstPage(statuses, token, generation));
    return OrdersState(statuses: statuses, loadingFirstPage: true);
  }

  /// Re-reads the first page; the rows stay on screen while it runs.
  Future<void> refresh() async {
    if (_disposed) return;
    final Set<String> statuses = state.statuses;
    final int generation = ++_generation;

    _cancelInFlight();
    final CancelToken token = _token = CancelToken();

    state = state.copyWith(
      loadingFirstPage: state.orders.isEmpty,
      refreshing: state.orders.isNotEmpty,
      loadingMore: false,
      firstPageFailure: null,
      footerFailure: null,
    );
    await _fetchFirstPage(statuses, token, generation);
  }

  /// Reads the next page and appends it, dropping rows that repeat.
  Future<void> loadMore() async {
    if (_disposed || state.loadingFirstPage || state.loadingMore || state.refreshing) return;
    if (!state.hasMore) return;

    final int generation = _generation;
    final Set<String> statuses = state.statuses;
    final int offset = state.fetched;
    final CancelToken? token = _token;
    state = state.copyWith(loadingMore: true, footerFailure: null);

    try {
      final _OrdersBatch? batch = await _readBatch(
        statuses: statuses,
        startOffset: offset,
        total: state.total,
        token: token,
        generation: generation,
      );
      if (batch == null) return;
      state = state.copyWith(
        orders: _merge(state.orders, batch.matches),
        total: batch.total,
        fetched: batch.nextOffset,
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

  Future<void> _loadFirstPage(Set<String> statuses, CancelToken token, int generation) async {
    await _fetchFirstPage(statuses, token, generation);
  }

  Future<OrdersPage> _readPage({
    required Set<String> statuses,
    required int offset,
    CancelToken? token,
  }) {
    return ref
        .read(orderRepositoryProvider)
        .list(
          offset: offset,
          limit: pageSize,
          // The contract filters by one status. For several statuses the rows
          // are read unfiltered and matched on the device.
          status: statuses.length == 1 ? statuses.first : null,
          cancelToken: token,
        );
  }

  static List<CustomerOrder> _filter(List<CustomerOrder> orders, Set<String> statuses) {
    if (statuses.isEmpty) return orders;
    return <CustomerOrder>[
      for (final order in orders)
        if (statuses.contains(order.status.wire)) order,
    ];
  }

  Future<void> _fetchFirstPage(Set<String> statuses, CancelToken token, int generation) async {
    try {
      final _OrdersBatch? batch = await _readBatch(
        statuses: statuses,
        startOffset: 0,
        total: 0,
        token: token,
        generation: generation,
      );
      if (batch == null) return;
      state = OrdersState(
        orders: _merge(const <CustomerOrder>[], batch.matches),
        total: batch.total,
        fetched: batch.nextOffset,
        statuses: statuses,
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

  /// Reads from [startOffset] until a page yields matching rows, the list ends
  /// or [pagesPerBatch] pages were read.
  ///
  /// With several statuses the server pages all orders and the device keeps
  /// the selected ones; reading only one raw page would leave an empty list
  /// with nothing to press to reach the matches on the next page.
  Future<_OrdersBatch?> _readBatch({
    required Set<String> statuses,
    required int startOffset,
    required int total,
    required CancelToken? token,
    required int generation,
  }) async {
    final List<CustomerOrder> matches = <CustomerOrder>[];
    int offset = startOffset;
    int knownTotal = total;
    int pages = 0;
    do {
      final OrdersPage page = await _readPage(statuses: statuses, offset: offset, token: token);
      if (!_current(generation)) return null;
      pages++;
      knownTotal = page.total;
      offset += page.orders.length;
      matches.addAll(_filter(page.orders, statuses));
      if (matches.isNotEmpty || page.orders.isEmpty) break;
    } while (offset < knownTotal && pages < pagesPerBatch);
    return _OrdersBatch(matches: matches, total: knownTotal, nextOffset: offset);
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

/// What one batch of server pages produced.
final class _OrdersBatch {
  const _OrdersBatch({required this.matches, required this.total, required this.nextOffset});

  final List<CustomerOrder> matches;
  final int total;

  /// The raw server offset after the pages read, including rows dropped by the
  /// status filter.
  final int nextOffset;
}
