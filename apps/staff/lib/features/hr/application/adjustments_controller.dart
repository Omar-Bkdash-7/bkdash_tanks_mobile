import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../inventory/application/paged_list.dart';
import '../data/wage_adjustments_repository.dart';
import '../domain/wage_adjustment.dart';

final wageAdjustmentsRepositoryProvider = Provider<WageAdjustmentsSource>((ref) {
  return WageAdjustmentsRepository(ref.watch(authStackProvider).http.dio);
});

/// The filters of the wage adjustment list (worker, kind, status, period).
final class AdjustmentsQuery {
  const AdjustmentsQuery({this.workerId, this.kind, this.status, this.from, this.to});

  final String? workerId;
  final WageAdjustmentKind? kind;
  final WageAdjustmentStatus? status;
  final BusinessDate? from;
  final BusinessDate? to;

  @override
  bool operator ==(Object other) =>
      other is AdjustmentsQuery &&
      other.workerId == workerId &&
      other.kind == kind &&
      other.status == status &&
      other.from == from &&
      other.to == to;

  @override
  int get hashCode => Object.hash(workerId, kind, status, from, to);
}

final adjustmentsControllerProvider =
    NotifierProvider<AdjustmentsController, PagedState<WageAdjustment, AdjustmentsQuery>>(
      AdjustmentsController.new,
    );

/// The wage adjustments list of S7.3 on the shared paging engine.
final class AdjustmentsController extends PagedController<WageAdjustment, AdjustmentsQuery> {
  AdjustmentsController() : super(const AdjustmentsQuery());

  @override
  String get listLabel => 'the wage adjustments';

  @override
  Object keyOf(WageAdjustment item) => item.adjustmentId;

  @override
  Future<PagedPage<WageAdjustment>> fetchPage({
    required AdjustmentsQuery query,
    required int limit,
    required int offset,
  }) async {
    final WageAdjustmentPage page = await ref
        .read(wageAdjustmentsRepositoryProvider)
        .list(
          workerId: query.workerId,
          kind: query.kind,
          status: query.status,
          from: query.from,
          to: query.to,
          limit: limit,
          offset: offset,
        );
    return PagedPage<WageAdjustment>(items: page.adjustments, total: page.total);
  }

  void setWorker(String? workerId) {
    final AdjustmentsQuery current = state.query;
    _apply(
      AdjustmentsQuery(
        workerId: workerId,
        kind: current.kind,
        status: current.status,
        from: current.from,
        to: current.to,
      ),
    );
  }

  void setKind(WageAdjustmentKind? kind) {
    final AdjustmentsQuery current = state.query;
    _apply(
      AdjustmentsQuery(
        workerId: current.workerId,
        kind: kind,
        status: current.status,
        from: current.from,
        to: current.to,
      ),
    );
  }

  void setStatus(WageAdjustmentStatus? status) {
    final AdjustmentsQuery current = state.query;
    _apply(
      AdjustmentsQuery(
        workerId: current.workerId,
        kind: current.kind,
        status: status,
        from: current.from,
        to: current.to,
      ),
    );
  }

  void setPeriod(BusinessDate? from, BusinessDate? to) {
    final AdjustmentsQuery current = state.query;
    _apply(
      AdjustmentsQuery(
        workerId: current.workerId,
        kind: current.kind,
        status: current.status,
        from: from,
        to: to,
      ),
    );
  }

  void clearFilters() {
    _apply(const AdjustmentsQuery());
  }

  void _apply(AdjustmentsQuery next) {
    if (next == state.query) return;
    state = PagedState<WageAdjustment, AdjustmentsQuery>(query: next, loading: true);
    unawaited(refresh());
  }
}

/// The create and the void, each followed by a list refresh.
final class WageAdjustmentWrites {
  WageAdjustmentWrites(this._ref);

  final Ref _ref;

  Future<WageAdjustment> create(WageAdjustmentWrite write, {required String idempotencyKey}) async {
    final WageAdjustment adjustment = await _ref
        .read(wageAdjustmentsRepositoryProvider)
        .create(write, idempotencyKey: idempotencyKey);
    _afterList();
    return adjustment;
  }

  Future<WageAdjustment> voidAdjustment(
    String adjustmentId, {
    required String reason,
    required String idempotencyKey,
  }) async {
    final WageAdjustment adjustment = await _ref
        .read(wageAdjustmentsRepositoryProvider)
        .voidAdjustment(adjustmentId, reason: reason, idempotencyKey: idempotencyKey);
    _afterList();
    return adjustment;
  }

  void _afterList() => unawaited(_ref.read(adjustmentsControllerProvider.notifier).refresh());
}

final wageAdjustmentWritesProvider = Provider<WageAdjustmentWrites>(WageAdjustmentWrites.new);
