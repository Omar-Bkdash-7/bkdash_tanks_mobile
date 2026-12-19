import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../inventory/application/paged_list.dart';
import '../data/production_runs_repository.dart';
import '../domain/production_run.dart';

final productionRunsRepositoryProvider = Provider<ProductionRunsSource>((ref) {
  return ProductionRunsRepository(ref.watch(authStackProvider).http.dio);
});

/// The run list reads one state and one stock-posting state at a time.
final class RunsQuery {
  const RunsQuery({this.status, this.inventoryStatus});

  final RunStatus? status;
  final RunInventoryStatus? inventoryStatus;

  @override
  bool operator ==(Object other) =>
      other is RunsQuery && other.status == status && other.inventoryStatus == inventoryStatus;

  @override
  int get hashCode => Object.hash(status, inventoryStatus);
}

final runsControllerProvider =
    NotifierProvider<RunsController, PagedState<ProductionRun, RunsQuery>>(RunsController.new);

/// The run list (S6.3) on the shared paging engine of the app's lists.
final class RunsController extends PagedController<ProductionRun, RunsQuery> {
  RunsController() : super(const RunsQuery());

  @override
  String get listLabel => 'the run list';

  @override
  Object keyOf(ProductionRun item) => item.runId;

  @override
  Future<PagedPage<ProductionRun>> fetchPage({
    required RunsQuery query,
    required int limit,
    required int offset,
  }) async {
    final RunPage page = await ref
        .read(productionRunsRepositoryProvider)
        .list(
          status: query.status,
          inventoryStatus: query.inventoryStatus,
          limit: limit,
          offset: offset,
        );
    return PagedPage<ProductionRun>(items: page.runs, total: page.total);
  }

  /// The chips: a `status:` id picks the run state, and `inventory:` picks the
  /// stock posting behind a completed run.
  void applyFilters(Set<String> selected) {
    final String? statusId = selected.where((id) => id.startsWith('status:')).firstOrNull;
    final String? inventoryId = selected.where((id) => id.startsWith('inventory:')).firstOrNull;
    final RunsQuery next = RunsQuery(
      status: statusId == null ? null : RunStatus.tryParse(statusId.substring(7)),
      inventoryStatus: inventoryId == null
          ? null
          : RunInventoryStatus.tryParse(inventoryId.substring(10)),
    );
    if (next == state.query) return;
    state = PagedState<ProductionRun, RunsQuery>(query: next, loading: true);
    unawaited(refresh());
  }
}

/// One run; a write re-reads it.
final runProvider = FutureProvider.autoDispose.family<ProductionRun, String>((ref, runId) {
  return ref.watch(productionRunsRepositoryProvider).get(runId);
});

/// Reads one run straight from the source, for the stock-posting poller.
typedef RunLookup = Future<ProductionRun> Function(String runId);

final runLookupProvider = Provider<RunLookup>((ref) {
  return ref.watch(productionRunsRepositoryProvider).get;
});

/// The run writes, each followed by a list and detail refresh.
final class RunWrites {
  RunWrites(this._ref);

  final Ref _ref;

  Future<ProductionRun> plan(RunPlan plan, {required String idempotencyKey}) async {
    final ProductionRun run = await _ref
        .read(productionRunsRepositoryProvider)
        .create(plan, idempotencyKey: idempotencyKey);
    _after(run.runId);
    return run;
  }

  /// Stores the counted actuals; the completion call follows with its own key.
  Future<ProductionRun> updateActuals(
    String runId,
    RunActuals actuals, {
    required String idempotencyKey,
  }) async {
    final ProductionRun run = await _ref
        .read(productionRunsRepositoryProvider)
        .update(runId, actuals, idempotencyKey: idempotencyKey);
    _after(runId);
    return run;
  }

  Future<ProductionRun> start(String runId, {required String idempotencyKey}) async {
    final ProductionRun run = await _ref
        .read(productionRunsRepositoryProvider)
        .start(runId, idempotencyKey: idempotencyKey);
    _after(runId);
    return run;
  }

  Future<ProductionRun> cancel(
    String runId, {
    String? reason,
    required String idempotencyKey,
  }) async {
    final ProductionRun run = await _ref
        .read(productionRunsRepositoryProvider)
        .cancel(runId, reason: reason, idempotencyKey: idempotencyKey);
    _after(runId);
    return run;
  }

  Future<ProductionRun> resend(String runId, {required String idempotencyKey}) async {
    final ProductionRun run = await _ref
        .read(productionRunsRepositoryProvider)
        .resend(runId, idempotencyKey: idempotencyKey);
    _after(runId);
    return run;
  }

  Future<ProductionRun> reverse(
    String runId, {
    String? reason,
    required String idempotencyKey,
  }) async {
    final ProductionRun run = await _ref
        .read(productionRunsRepositoryProvider)
        .reverse(runId, reason: reason, idempotencyKey: idempotencyKey);
    _after(runId);
    return run;
  }

  void _after(String runId) {
    _ref.invalidate(runProvider(runId));
    unawaited(_ref.read(runsControllerProvider.notifier).refresh());
  }
}

final runWritesProvider = Provider<RunWrites>(RunWrites.new);
