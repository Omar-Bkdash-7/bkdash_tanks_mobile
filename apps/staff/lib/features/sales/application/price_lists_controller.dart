import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../data/catalogue_repository.dart';
import '../data/price_lists_repository.dart';
import '../domain/catalogue_item.dart';
import '../domain/price_list.dart';

/// The price-list screens' network and the item picker's catalogue.
final priceListsRepositoryProvider = Provider<PriceListsSource>((ref) {
  return PriceListsRepository(ref.watch(authStackProvider).http.dio);
});

final catalogueRepositoryProvider = Provider<CatalogueSource>((ref) {
  return CatalogueRepository(ref.watch(authStackProvider).http.dio);
});

/// The filters the price-list screen sends.
final class PriceListsQuery {
  const PriceListsQuery({this.search = '', this.includeInactive = false});

  final String search;
  final bool includeInactive;

  PriceListsQuery withSearch(String value) =>
      PriceListsQuery(search: value, includeInactive: includeInactive);

  PriceListsQuery withInactive(bool value) =>
      PriceListsQuery(search: search, includeInactive: value);

  @override
  bool operator ==(Object other) =>
      other is PriceListsQuery &&
      other.search == search &&
      other.includeInactive == includeInactive;

  @override
  int get hashCode => Object.hash(search, includeInactive);
}

/// One page of price lists plus the paging state.
final class PriceListsState {
  const PriceListsState({
    this.items = const <PriceList>[],
    this.total = 0,
    this.query = const PriceListsQuery(),
    this.loading = false,
    this.loadingMore = false,
    this.failure,
    this.moreFailure,
    this.forbidden = false,
  });

  final List<PriceList> items;
  final int total;
  final PriceListsQuery query;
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

final priceListsControllerProvider = NotifierProvider<PriceListsController, PriceListsState>(
  PriceListsController.new,
);

/// The price-list list: the same paging rule as the customers list, with one
/// generation counter so a slow answer cannot replace a newer search.
final class PriceListsController extends Notifier<PriceListsState> {
  static const int pageSize = 20;

  int _generation = 0;

  @override
  PriceListsState build() {
    Future<void>.microtask(() async {
      if (!ref.mounted) return;
      await refresh();
    });
    return const PriceListsState(loading: true);
  }

  Future<void> refresh({PriceListsQuery? query}) async {
    final int generation = ++_generation;
    final PriceListsQuery effective = query ?? state.query;
    final bool sameQuery = effective == state.query;
    state = PriceListsState(
      query: effective,
      items: sameQuery ? state.items : const <PriceList>[],
      total: sameQuery ? state.total : 0,
      loading: true,
    );
    try {
      final PriceListPage page = await ref
          .read(priceListsRepositoryProvider)
          .list(
            search: effective.search,
            includeInactive: effective.includeInactive,
            limit: pageSize,
          );
      if (!ref.mounted || generation != _generation) return;
      state = PriceListsState(items: page.priceLists, total: page.total, query: effective);
    } on ForbiddenFailure {
      if (!ref.mounted || generation != _generation) return;
      state = PriceListsState(query: effective, forbidden: true);
    } on AppFailure catch (failure) {
      if (!ref.mounted || generation != _generation) return;
      state = PriceListsState(query: effective, failure: failure);
    } on Object catch (error, stackTrace) {
      if (!ref.mounted || generation != _generation) return;
      ref
          .read(loggerProvider)
          .log(
            LogLevel.error,
            'could not read the price lists',
            error: error,
            stackTrace: stackTrace,
          );
      state = PriceListsState(
        query: effective,
        failure: UnknownFailure(cause: error),
      );
    }
  }

  Future<void> loadMore() async {
    if (state.loading || state.loadingMore || !state.hasMore) return;
    final int generation = _generation;
    final PriceListsQuery query = state.query;
    state = PriceListsState(
      items: state.items,
      total: state.total,
      query: query,
      loadingMore: true,
    );
    try {
      final PriceListPage page = await ref
          .read(priceListsRepositoryProvider)
          .list(
            search: query.search,
            includeInactive: query.includeInactive,
            limit: pageSize,
            offset: state.items.length,
          );
      if (!ref.mounted || generation != _generation) return;
      state = PriceListsState(
        items: <PriceList>[...state.items, ...page.priceLists],
        total: page.total,
        query: query,
      );
    } on AppFailure catch (failure) {
      if (!ref.mounted || generation != _generation) return;
      state = PriceListsState(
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
            'could not read the next page of price lists',
            error: error,
            stackTrace: stackTrace,
          );
      state = PriceListsState(
        items: state.items,
        total: state.total,
        query: query,
        moreFailure: UnknownFailure(cause: error),
      );
    }
  }

  void search(String text) => refresh(query: state.query.withSearch(text.trim()));

  void setIncludeInactive(bool value) => refresh(query: state.query.withInactive(value));
}

/// One price list with its tiers; every write re-reads it.
final priceListProvider = FutureProvider.autoDispose.family<PriceListDetail, String>((ref, id) {
  return ref.watch(priceListsRepositoryProvider).get(id);
});

/// Reads one price list with its tiers for the counter's price preview.
typedef PriceListLookup = Future<PriceListDetail> Function(String priceListId);

final priceListLookupProvider = Provider<PriceListLookup>((ref) {
  return ref.watch(priceListsRepositoryProvider).get;
});

/// Searches the catalogue for the item pickers.
typedef CatalogueSearch = Future<List<CatalogueItem>> Function(String term);

final catalogueSearchProvider = Provider<CatalogueSearch>((ref) {
  final CatalogueSource source = ref.watch(catalogueRepositoryProvider);
  return (String term) async {
    final CataloguePage page = await source.list(search: term.trim(), limit: 20);
    return page.items;
  };
});

/// The create, edit and tier writes, each with the caller's key.
final class PriceListWrites {
  PriceListWrites(this._ref);

  final Ref _ref;

  PriceListsSource get _source => _ref.read(priceListsRepositoryProvider);

  Future<PriceListDetail> create({
    required String code,
    required String name,
    bool isDefault = false,
    bool isActive = true,
    required String idempotencyKey,
  }) async {
    final PriceListDetail detail = await _source.create(
      code: code,
      name: name,
      isDefault: isDefault,
      isActive: isActive,
      idempotencyKey: idempotencyKey,
    );
    _after(detail.list.priceListId);
    return detail;
  }

  Future<PriceListDetail> update(
    String priceListId, {
    String? code,
    String? name,
    bool? isDefault,
    bool? isActive,
    required String idempotencyKey,
  }) async {
    final PriceListDetail detail = await _source.update(
      priceListId,
      code: code,
      name: name,
      isDefault: isDefault,
      isActive: isActive,
      idempotencyKey: idempotencyKey,
    );
    _after(detail.list.priceListId);
    return detail;
  }

  Future<PriceListDetail> upsertItems(
    String priceListId,
    List<PriceListItemInput> items, {
    required String idempotencyKey,
  }) async {
    final PriceListDetail detail = await _source.upsertItems(
      priceListId,
      items,
      idempotencyKey: idempotencyKey,
    );
    _after(detail.list.priceListId);
    return detail;
  }

  Future<PriceListDetail> removeItem(
    String priceListId, {
    required String itemId,
    required String currency,
    required String minQty,
    required String idempotencyKey,
  }) async {
    final PriceListDetail detail = await _source.removeItem(
      priceListId,
      itemId: itemId,
      currency: currency,
      minQty: minQty,
      idempotencyKey: idempotencyKey,
    );
    _after(detail.list.priceListId);
    return detail;
  }

  void _after(String priceListId) {
    _ref.invalidate(priceListProvider(priceListId));
    unawaited(_ref.read(priceListsControllerProvider.notifier).refresh());
  }
}

final priceListWritesProvider = Provider<PriceListWrites>(PriceListWrites.new);
