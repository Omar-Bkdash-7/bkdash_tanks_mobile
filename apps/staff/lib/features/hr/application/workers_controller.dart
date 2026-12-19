import 'dart:async';

import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../inventory/application/paged_list.dart';
import '../data/workers_repository.dart';
import '../domain/worker.dart';

final workersRepositoryProvider = Provider<WorkersSource>((ref) {
  return WorkersRepository(ref.watch(authStackProvider).http.dio);
});

/// The user whose attendance drafts and account lookups this device holds.
final hrUserIdProvider = Provider<String?>((ref) {
  final SessionState state = ref.watch(sessionStateProvider);
  return switch (state) {
    SessionSignedIn(:final session) || SessionExpired(:final session) => session.claims.userId,
    SessionUnknown() || SessionSignedOut() => null,
  };
});

/// Every worker, for the name lookups of the adjustment and payroll screens.
///
/// The list is read in pages of the contract's maximum size and stops at the
/// total the server reported, so a deployment with more than one page still
/// resolves every worker id.
final workforceProvider = FutureProvider.autoDispose<List<Worker>>((ref) async {
  final WorkersSource source = ref.watch(workersRepositoryProvider);
  final List<Worker> all = <Worker>[];
  int offset = 0;
  while (all.length < 5000) {
    final WorkerPage page = await source.list(limit: 200, offset: offset);
    all.addAll(page.workers);
    offset += page.workers.length;
    if (page.workers.isEmpty || offset >= page.total) break;
  }
  return all;
});

/// The distinct pay currencies of the active workers other than [baseCurrency],
/// sorted for the payroll calculate sheet's rate fields.
typedef ActivePayCurrencies = Future<List<String>> Function(String baseCurrency);

final activePayCurrenciesProvider = Provider<ActivePayCurrencies>((ref) {
  final WorkersSource source = ref.watch(workersRepositoryProvider);
  return (String baseCurrency) async {
    final List<Worker> active = <Worker>[];
    int offset = 0;
    while (true) {
      final WorkerPage page = await source.list(
        status: WorkerStatus.active,
        limit: 200,
        offset: offset,
      );
      active.addAll(page.workers);
      offset += page.workers.length;
      if (page.workers.isEmpty || offset >= page.total) break;
    }
    final Set<String> currencies = <String>{
      for (final worker in active)
        if (worker.payCurrency != baseCurrency) worker.payCurrency,
    };
    return currencies.toList(growable: false)..sort();
  };
});

/// Searches workers for the picker sheets, one page at a time.
typedef WorkerSearch = Future<List<Worker>> Function(String term);

final workerSearchProvider = Provider<WorkerSearch>((ref) {
  final WorkersSource source = ref.watch(workersRepositoryProvider);
  return (String term) async {
    final String trimmed = term.trim();
    final WorkerPage page = await source.list(
      search: trimmed.isEmpty ? null : trimmed,
      limit: 50,
      offset: 0,
    );
    return page.workers;
  };
});

/// The workers list reads one search term at a time.
final class WorkersQuery {
  const WorkersQuery({this.search = '', this.status, this.payType});

  final String search;
  final WorkerStatus? status;
  final PayType? payType;

  @override
  bool operator ==(Object other) =>
      other is WorkersQuery &&
      other.search == search &&
      other.status == status &&
      other.payType == payType;

  @override
  int get hashCode => Object.hash(search, status, payType);
}

final workersControllerProvider =
    NotifierProvider<WorkersController, PagedState<Worker, WorkersQuery>>(WorkersController.new);

/// The workers list (S7.1) on the shared paging engine of the app's lists.
final class WorkersController extends PagedController<Worker, WorkersQuery> {
  WorkersController() : super(const WorkersQuery());

  @override
  String get listLabel => 'the workers';

  @override
  Object keyOf(Worker item) => item.workerId;

  @override
  Future<PagedPage<Worker>> fetchPage({
    required WorkersQuery query,
    required int limit,
    required int offset,
  }) async {
    final WorkerPage page = await ref
        .read(workersRepositoryProvider)
        .list(
          search: query.search,
          status: query.status,
          payType: query.payType,
          limit: limit,
          offset: offset,
        );
    return PagedPage<Worker>(items: page.workers, total: page.total);
  }

  /// The search field, trimmed before it reaches the contract; a new term
  /// starts at the first page with the old rows dropped.
  void search(String text) {
    final WorkersQuery next = WorkersQuery(
      search: text.trim(),
      status: state.query.status,
      payType: state.query.payType,
    );
    if (next == state.query) return;
    state = PagedState<Worker, WorkersQuery>(query: next, loading: true);
    unawaited(refresh());
  }
}

/// One worker; an edit re-reads it.
final workerProvider = FutureProvider.autoDispose.family<Worker, String>((ref, workerId) {
  return ref.watch(workersRepositoryProvider).get(workerId);
});

/// One worker's pay history, newest period first.
final workerRatesProvider = FutureProvider.autoDispose.family<List<WorkerRate>, String>((
  ref,
  workerId,
) {
  return ref.watch(workersRepositoryProvider).rates(workerId);
});

/// The worker writes, each followed by the list refresh it makes stale.
final class WorkerWrites {
  WorkerWrites(this._ref);

  final Ref _ref;

  Future<Worker> create(WorkerWrite write, {required String idempotencyKey}) async {
    final Worker worker = await _ref
        .read(workersRepositoryProvider)
        .create(write, idempotencyKey: idempotencyKey);
    _afterList();
    return worker;
  }

  Future<Worker> update(
    String workerId,
    WorkerWrite write, {
    required String idempotencyKey,
  }) async {
    final Worker worker = await _ref
        .read(workersRepositoryProvider)
        .update(workerId, write, idempotencyKey: idempotencyKey);
    _afterList();
    _ref.invalidate(workerProvider(workerId));
    return worker;
  }

  Future<WorkerRate> addRate(
    String workerId,
    WorkerRateWrite write, {
    required String idempotencyKey,
  }) async {
    final WorkerRate rate = await _ref
        .read(workersRepositoryProvider)
        .addRate(workerId, write, idempotencyKey: idempotencyKey);
    _ref.invalidate(workerRatesProvider(workerId));
    return rate;
  }

  void _afterList() => unawaited(_ref.read(workersControllerProvider.notifier).refresh());
}

final workerWritesProvider = Provider<WorkerWrites>(WorkerWrites.new);
