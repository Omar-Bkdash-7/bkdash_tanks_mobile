import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../data/returns_repository.dart';
import '../domain/sales_return.dart';

final returnsRepositoryProvider = Provider<ReturnsSource>((ref) {
  return ReturnsRepository(ref.watch(authStackProvider).http.dio);
});

/// The filters the returns list sends: a status and/or an inventory status.
final class ReturnsQuery {
  const ReturnsQuery({this.status, this.inventoryStatus, this.invoiceId, this.customerId});

  final ReturnStatus? status;
  final ReturnInventoryStatus? inventoryStatus;
  final String? invoiceId;
  final String? customerId;

  @override
  bool operator ==(Object other) =>
      other is ReturnsQuery &&
      other.status == status &&
      other.inventoryStatus == inventoryStatus &&
      other.invoiceId == invoiceId &&
      other.customerId == customerId;

  @override
  int get hashCode => Object.hash(status, inventoryStatus, invoiceId, customerId);
}

final class ReturnsState {
  const ReturnsState({
    this.items = const <SalesReturn>[],
    this.total = 0,
    this.query = const ReturnsQuery(),
    this.loading = false,
    this.loadingMore = false,
    this.failure,
    this.moreFailure,
    this.forbidden = false,
  });

  final List<SalesReturn> items;
  final int total;
  final ReturnsQuery query;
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

final returnsControllerProvider = NotifierProvider<ReturnsController, ReturnsState>(
  ReturnsController.new,
);

/// The returns list of design/03 (S3.4): the status and inventory-status chips,
/// the same paging rule as the other sales lists.
final class ReturnsController extends Notifier<ReturnsState> {
  static const int pageSize = 20;

  int _generation = 0;
  bool _bootPending = false;

  @override
  ReturnsState build() {
    _bootPending = true;
    Future<void>.microtask(() async {
      _bootPending = false;
      if (!ref.mounted) return;
      await refresh();
    });
    return const ReturnsState(loading: true);
  }

  /// Folds an invoice link into the lookups; entering the list without one
  /// clears the scope a previous visit left behind.
  void applyScope({String? invoiceId, String? customerId}) {
    final ReturnsQuery next = ReturnsQuery(
      status: state.query.status,
      inventoryStatus: state.query.inventoryStatus,
      invoiceId: invoiceId,
      customerId: customerId,
    );
    if (next == state.query) return;
    if (_bootPending) {
      state = ReturnsState(query: next, loading: true);
      return;
    }
    unawaited(refresh(query: next));
  }

  Future<void> refresh({ReturnsQuery? query}) async {
    final int generation = ++_generation;
    final ReturnsQuery effective = query ?? state.query;
    final bool sameQuery = effective == state.query;
    state = ReturnsState(
      query: effective,
      items: sameQuery ? state.items : const <SalesReturn>[],
      total: sameQuery ? state.total : 0,
      loading: true,
    );
    try {
      final ReturnPage page = await ref
          .read(returnsRepositoryProvider)
          .list(
            status: effective.status,
            inventoryStatus: effective.inventoryStatus,
            invoiceId: effective.invoiceId,
            customerId: effective.customerId,
            limit: pageSize,
          );
      if (!ref.mounted || generation != _generation) return;
      state = ReturnsState(items: page.returns, total: page.total, query: effective);
    } on ForbiddenFailure {
      if (!ref.mounted || generation != _generation) return;
      state = ReturnsState(query: effective, forbidden: true);
    } on AppFailure catch (failure) {
      if (!ref.mounted || generation != _generation) return;
      state = ReturnsState(query: effective, failure: failure);
    } on Object catch (error, stackTrace) {
      if (!ref.mounted || generation != _generation) return;
      ref
          .read(loggerProvider)
          .log(LogLevel.error, 'could not read the returns', error: error, stackTrace: stackTrace);
      state = ReturnsState(
        query: effective,
        failure: UnknownFailure(cause: error),
      );
    }
  }

  Future<void> loadMore() async {
    if (state.loading || state.loadingMore || !state.hasMore) return;
    final int generation = _generation;
    final ReturnsQuery query = state.query;
    state = ReturnsState(items: state.items, total: state.total, query: query, loadingMore: true);
    try {
      final ReturnPage page = await ref
          .read(returnsRepositoryProvider)
          .list(
            status: query.status,
            inventoryStatus: query.inventoryStatus,
            invoiceId: query.invoiceId,
            customerId: query.customerId,
            limit: pageSize,
            offset: state.items.length,
          );
      if (!ref.mounted || generation != _generation) return;
      state = ReturnsState(
        items: <SalesReturn>[...state.items, ...page.returns],
        total: page.total,
        query: query,
      );
    } on AppFailure catch (failure) {
      if (!ref.mounted || generation != _generation) return;
      state = ReturnsState(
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
            'could not read the next page of returns',
            error: error,
            stackTrace: stackTrace,
          );
      state = ReturnsState(
        items: state.items,
        total: state.total,
        query: query,
        moreFailure: UnknownFailure(cause: error),
      );
    }
  }

  /// The chips report `status:<WIRE>` and `inventory:<WIRE>` in one request.
  void applyFilters(Set<String> ids) {
    ReturnStatus? status;
    ReturnInventoryStatus? inventoryStatus;
    for (final id in ids) {
      if (id.startsWith('status:')) {
        status = ReturnStatus.tryParse(id.substring('status:'.length));
      } else if (id.startsWith('inventory:')) {
        inventoryStatus = ReturnInventoryStatus.tryParse(id.substring('inventory:'.length));
      }
    }
    unawaited(
      refresh(
        query: ReturnsQuery(
          status: status,
          inventoryStatus: inventoryStatus,
          invoiceId: state.query.invoiceId,
          customerId: state.query.customerId,
        ),
      ),
    );
  }
}

/// One return with its lines; a write re-reads it.
final salesReturnProvider = FutureProvider.autoDispose.family<SalesReturn, String>((ref, returnId) {
  return ref.watch(returnsRepositoryProvider).get(returnId);
});

/// The create and the restock retry, each with the caller's key.
final class ReturnWrites {
  ReturnWrites(this._ref);

  final Ref _ref;

  Future<SalesReturn> create(ReturnDraft draft, {required String idempotencyKey}) async {
    final SalesReturn salesReturn = await _ref
        .read(returnsRepositoryProvider)
        .create(draft, idempotencyKey: idempotencyKey);
    _after(salesReturn.returnId);
    return salesReturn;
  }

  Future<SalesReturn> retry(String returnId, {required String idempotencyKey}) async {
    final SalesReturn salesReturn = await _ref
        .read(returnsRepositoryProvider)
        .retry(returnId, idempotencyKey: idempotencyKey);
    _after(returnId);
    return salesReturn;
  }

  void _after(String returnId) {
    _ref.invalidate(salesReturnProvider(returnId));
    unawaited(_ref.read(returnsControllerProvider.notifier).refresh());
  }
}

final returnWritesProvider = Provider<ReturnWrites>(ReturnWrites.new);
