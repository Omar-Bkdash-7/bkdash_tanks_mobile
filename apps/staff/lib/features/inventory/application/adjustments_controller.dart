import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/stock_adjustment.dart';
import 'inventory_providers.dart';
import 'paged_list.dart';

/// The status filter of the adjustments list.
final class AdjustmentsQuery {
  const AdjustmentsQuery({this.status});

  final AdjustmentStatus? status;

  @override
  bool operator ==(Object other) => other is AdjustmentsQuery && other.status == status;

  @override
  int get hashCode => status.hashCode;
}

final adjustmentsControllerProvider =
    NotifierProvider<AdjustmentsController, PagedState<StockAdjustment>>(AdjustmentsController.new);

/// The adjustment documents (S4.5), newest first as the server pages them.
final class AdjustmentsController extends PagedController<StockAdjustment> {
  AdjustmentsQuery _query = const AdjustmentsQuery();

  // The screen reads the current filter back to render its chips. The query is
  // a request detail, so it stays here rather than in the rendered row state.
  // ignore: avoid_public_notifier_properties
  AdjustmentsQuery get query => _query;

  @override
  Object get queryKey => _query;

  @override
  String get listLabel => 'the stock adjustments';

  @override
  Object keyOf(StockAdjustment adjustment) => adjustment.adjustmentId;

  @override
  Future<PagedPage<StockAdjustment>> fetchPage({required int limit, required int offset}) async {
    final AdjustmentPage page = await ref
        .read(adjustmentsRepositoryProvider)
        .list(status: _query.status, limit: limit, offset: offset);
    return PagedPage<StockAdjustment>(items: page.adjustments, total: page.total);
  }

  /// The status chip; `null` clears it.
  void setStatus(AdjustmentStatus? status) {
    final next = AdjustmentsQuery(status: status);
    if (next == _query) return;
    _query = next;
    state = PagedState<StockAdjustment>(loading: true);
    if (bootPending) return;
    unawaited(refresh());
  }
}

/// One adjustment; a write re-reads it.
final adjustmentProvider = FutureProvider.autoDispose.family<StockAdjustment, String>((
  ref,
  adjustmentId,
) {
  return ref.watch(adjustmentsRepositoryProvider).get(adjustmentId);
});

/// The confirm and the cancel of a saved draft, each with the caller's key.
final class AdjustmentWrites {
  AdjustmentWrites(this._ref);

  final Ref _ref;

  Future<StockAdjustment> confirm(String adjustmentId, {required String idempotencyKey}) async {
    final StockAdjustment adjustment = await _ref
        .read(adjustmentsRepositoryProvider)
        .confirm(adjustmentId, idempotencyKey: idempotencyKey);
    _after(adjustmentId);
    return adjustment;
  }

  Future<StockAdjustment> cancel(
    String adjustmentId, {
    required String reason,
    required String idempotencyKey,
  }) async {
    final StockAdjustment adjustment = await _ref
        .read(adjustmentsRepositoryProvider)
        .cancel(adjustmentId, reason: reason, idempotencyKey: idempotencyKey);
    _after(adjustmentId);
    return adjustment;
  }

  void _after(String adjustmentId) {
    _ref.invalidate(adjustmentProvider(adjustmentId));
    unawaited(_ref.read(adjustmentsControllerProvider.notifier).refresh());
  }
}

final adjustmentWritesProvider = Provider<AdjustmentWrites>(AdjustmentWrites.new);
