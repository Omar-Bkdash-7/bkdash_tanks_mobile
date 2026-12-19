import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../data/customers_repository.dart';
import '../domain/customer.dart';

final customersRepositoryProvider = Provider<CustomersSource>((ref) {
  return CustomersRepository(ref.watch(authStackProvider).http.dio);
});

/// The filters the customers list sends, and what the chips show.
final class CustomersQuery {
  const CustomersQuery({this.search = '', this.status, this.type, this.includeMerged = false});

  final String search;
  final CustomerStatus? status;
  final CustomerType? type;
  final bool includeMerged;

  CustomersQuery withSearch(String value) =>
      CustomersQuery(search: value, status: status, type: type, includeMerged: includeMerged);

  @override
  bool operator ==(Object other) =>
      other is CustomersQuery &&
      other.search == search &&
      other.status == status &&
      other.type == type &&
      other.includeMerged == includeMerged;

  @override
  int get hashCode => Object.hash(search, status, type, includeMerged);
}

/// One page of customers plus the paging state the list renders.
final class CustomersState {
  const CustomersState({
    this.items = const <Customer>[],
    this.total = 0,
    this.query = const CustomersQuery(),
    this.loading = false,
    this.loadingMore = false,
    this.failure,
    this.moreFailure,
    this.forbidden = false,
  });

  final List<Customer> items;
  final int total;
  final CustomersQuery query;
  final bool loading;
  final bool loadingMore;

  /// A failed first page: the shared error state replaces the list.
  final AppFailure? failure;

  /// A failed next page: the rows already read stay on screen and the footer
  /// carries the retry.
  final AppFailure? moreFailure;

  /// A 403: the shared forbidden state, not an error with a retry.
  final bool forbidden;

  bool get hasMore => items.length < total;

  bool get loadingFirstPage => loading && items.isEmpty;

  String? get errorMessage => failure?.message;

  String? get footerErrorMessage => moreFailure?.message;
}

final customersControllerProvider = NotifierProvider<CustomersController, CustomersState>(
  CustomersController.new,
);

/// The customers list: one generation counter drops a slow answer that a
/// newer search already replaced.
final class CustomersController extends Notifier<CustomersState> {
  /// The contract's page size for this list.
  static const int pageSize = 20;

  int _generation = 0;
  bool _bootPending = false;

  @override
  CustomersState build() {
    _bootPending = true;
    Future<void>.microtask(() async {
      _bootPending = false;
      if (!ref.mounted) return;
      await refresh();
    });
    return const CustomersState(loading: true);
  }

  /// Applies the status and type a Sales deep link carried.
  ///
  /// The first read is still queued on a fresh controller, so it adopts the
  /// route's filters instead of making an unfiltered request the user would
  /// briefly see. A later deep link re-reads the first page.
  void applyRouteFilters({CustomerStatus? status, CustomerType? type}) {
    final CustomersQuery next = CustomersQuery(
      search: state.query.search,
      status: status,
      type: type,
      includeMerged: state.query.includeMerged,
    );
    if (next == state.query) return;
    if (_bootPending) {
      state = CustomersState(query: next, loading: true);
      return;
    }
    refresh(query: next);
  }

  /// Re-reads the first page for [query] (or the current filters).
  ///
  /// A changed query drops the rows of the old one: a search result that does
  /// not match the field is worse than a skeleton.
  Future<void> refresh({CustomersQuery? query}) async {
    final int generation = ++_generation;
    final CustomersQuery effective = query ?? state.query;
    final bool sameQuery = effective == state.query;
    state = CustomersState(
      query: effective,
      items: sameQuery ? state.items : const <Customer>[],
      total: sameQuery ? state.total : 0,
      loading: true,
    );
    try {
      final CustomerPage page = await ref
          .read(customersRepositoryProvider)
          .list(
            search: effective.search,
            status: effective.status,
            type: effective.type,
            includeMerged: effective.includeMerged,
            limit: pageSize,
          );
      if (!ref.mounted || generation != _generation) return;
      state = CustomersState(items: page.customers, total: page.total, query: effective);
    } on ForbiddenFailure {
      if (!ref.mounted || generation != _generation) return;
      state = CustomersState(query: effective, forbidden: true);
    } on AppFailure catch (failure) {
      if (!ref.mounted || generation != _generation) return;
      state = CustomersState(query: effective, failure: failure);
    } on Object catch (error, stackTrace) {
      if (!ref.mounted || generation != _generation) return;
      _logFailure('read the customers list', error, stackTrace);
      state = CustomersState(
        query: effective,
        failure: UnknownFailure(cause: error),
      );
    }
  }

  /// Reads the next page of the current filters.
  ///
  /// A failed next page keeps the rows already read and reports through the
  /// footer, not the whole-page error state.
  Future<void> loadMore() async {
    if (state.loading || state.loadingMore || !state.hasMore) return;
    final int generation = _generation;
    final CustomersQuery query = state.query;
    state = CustomersState(items: state.items, total: state.total, query: query, loadingMore: true);
    try {
      final CustomerPage page = await ref
          .read(customersRepositoryProvider)
          .list(
            search: query.search,
            status: query.status,
            type: query.type,
            includeMerged: query.includeMerged,
            limit: pageSize,
            offset: state.items.length,
          );
      if (!ref.mounted || generation != _generation) return;
      state = CustomersState(
        items: <Customer>[...state.items, ...page.customers],
        total: page.total,
        query: query,
      );
    } on AppFailure catch (failure) {
      if (!ref.mounted || generation != _generation) return;
      state = CustomersState(
        items: state.items,
        total: state.total,
        query: query,
        moreFailure: failure,
      );
    } on Object catch (error, stackTrace) {
      if (!ref.mounted || generation != _generation) return;
      _logFailure('read the next page of customers', error, stackTrace);
      state = CustomersState(
        items: state.items,
        total: state.total,
        query: query,
        moreFailure: UnknownFailure(cause: error),
      );
    }
  }

  void _logFailure(String action, Object error, StackTrace stackTrace) {
    ref
        .read(loggerProvider)
        .log(LogLevel.error, 'could not $action', error: error, stackTrace: stackTrace);
  }

  /// The chips the list reports, applied in one request: the ids are
  /// `status:<WIRE>`, `type:<WIRE>` and `merged`.
  void applyFilters(Set<String> ids) {
    CustomerStatus? status;
    CustomerType? type;
    for (final id in ids) {
      if (id.startsWith('status:')) {
        status = CustomerStatus.parse(id.substring('status:'.length));
      } else if (id.startsWith('type:')) {
        type = CustomerType.parse(id.substring('type:'.length));
      }
    }
    refresh(
      query: CustomersQuery(
        search: state.query.search,
        status: status,
        type: type,
        includeMerged: ids.contains('merged'),
      ),
    );
  }

  /// The search field, trimmed before it reaches the contract.
  void search(String text) => refresh(query: state.query.withSearch(text.trim()));
}

/// One customer's detail snapshot; a new page load re-reads it.
final customerProvider = FutureProvider.autoDispose.family<Customer, String>((ref, customerId) {
  return ref.watch(customersRepositoryProvider).get(customerId);
});

/// Searches customers for the sales pickers, dropping merged records.
typedef CustomerSearch = Future<List<Customer>> Function(String term);

final customerSearchProvider = Provider<CustomerSearch>((ref) {
  final CustomersSource source = ref.watch(customersRepositoryProvider);
  return (String term) async {
    final CustomerPage page = await source.list(search: term.trim(), limit: 10);
    return <Customer>[
      for (final row in page.customers)
        if (row.status != CustomerStatus.merged) row,
    ];
  };
});

/// The walk-in customer the counter flow preselects.
typedef WalkInCustomerLookup = Future<Customer?> Function();

final walkInCustomerLookupProvider = Provider<WalkInCustomerLookup>((ref) {
  final CustomersSource source = ref.watch(customersRepositoryProvider);
  return () async {
    final CustomerPage page = await source.list(
      type: CustomerType.walkIn,
      status: CustomerStatus.active,
      limit: 1,
    );
    return page.customers.isEmpty ? null : page.customers.first;
  };
});
