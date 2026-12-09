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

  CustomersQuery withStatus(CustomerStatus? value) =>
      CustomersQuery(search: search, status: value, type: type, includeMerged: includeMerged);

  CustomersQuery withType(CustomerType? value) =>
      CustomersQuery(search: search, status: status, type: value, includeMerged: includeMerged);

  CustomersQuery withMerged(bool value) =>
      CustomersQuery(search: search, status: status, type: type, includeMerged: value);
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
    this.forbidden = false,
  });

  final List<Customer> items;
  final int total;
  final CustomersQuery query;
  final bool loading;
  final bool loadingMore;
  final AppFailure? failure;

  /// A 403: the shared forbidden state, not an error with a retry.
  final bool forbidden;

  bool get hasMore => items.length < total;

  bool get loadingFirstPage => loading && items.isEmpty;

  String? get errorMessage => failure?.message;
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

  @override
  CustomersState build() {
    Future<void>.microtask(refresh);
    return const CustomersState(loading: true);
  }

  /// Re-reads the first page for [query] (or the current filters).
  Future<void> refresh({CustomersQuery? query}) async {
    final int generation = ++_generation;
    final CustomersQuery effective = query ?? state.query;
    state = CustomersState(query: effective, items: state.items, total: state.total, loading: true);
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
      if (generation != _generation) return;
      state = CustomersState(items: page.customers, total: page.total, query: effective);
    } on ForbiddenFailure {
      if (generation != _generation) return;
      state = CustomersState(query: effective, forbidden: true);
    } on AppFailure catch (failure) {
      if (generation != _generation) return;
      state = CustomersState(query: effective, items: const <Customer>[], failure: failure);
    }
  }

  /// Reads the next page of the current filters.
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
      if (generation != _generation) return;
      state = CustomersState(
        items: <Customer>[...state.items, ...page.customers],
        total: page.total,
        query: query,
      );
    } on AppFailure catch (failure) {
      if (generation != _generation) return;
      state = CustomersState(
        items: state.items,
        total: state.total,
        query: query,
        failure: failure,
      );
    }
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

  /// The selected status, from the chip ids the list reports.
  void setStatus(CustomerStatus? status) => refresh(query: state.query.withStatus(status));

  /// The selected type, from the chip ids the list reports.
  void setType(CustomerType? type) => refresh(query: state.query.withType(type));

  void setIncludeMerged(bool includeMerged) =>
      refresh(query: state.query.withMerged(includeMerged));

  void search(String text) => refresh(query: state.query.withSearch(text.trim()));
}

/// One customer's detail snapshot; a new page load re-reads it.
final customerProvider = FutureProvider.autoDispose.family<Customer, String>((ref, customerId) {
  return ref.watch(customersRepositoryProvider).get(customerId);
});
