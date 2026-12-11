import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_data_cache/bkdash_data_cache.dart' show CacheWriteOutcome;
import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../data/catalogue_cache.dart';
import '../domain/catalog_item.dart';
import 'catalogue_providers.dart';

/// The catalogue list as the screen renders it.
///
/// A failure is a value here, not an `AsyncError`: the list keeps showing the
/// rows it already has while a refresh fails, which an error state would throw
/// away.
final class CatalogueState {
  const CatalogueState({
    this.items = const <CatalogItem>[],
    this.total = 0,
    this.currency = '',
    this.search = '',
    this.priceListCode,
    this.loadingFirstPage = false,
    this.refreshing = false,
    this.loadingMore = false,
    this.firstPageFailure,
    this.revalidateFailure,
    this.footerFailure,
    this.updatedAt,
    this.fromCache = false,
  });

  final List<CatalogItem> items;
  final int total;
  final String currency;
  final String search;

  /// The price list's code, when the server named it.
  final String? priceListCode;

  /// First page in flight and nothing to show below it.
  final bool loadingFirstPage;

  /// A pull-to-refresh or a stale-while-revalidate fetch is running behind rows
  /// that are already on screen.
  final bool refreshing;

  final bool loadingMore;

  /// A failed first page: the screen shows the full error state.
  final AppFailure? firstPageFailure;

  /// A failed refresh behind rows that stayed: shown as a one-line notice, never
  /// as an error screen over usable prices.
  final AppFailure? revalidateFailure;

  /// A failed next page: the footer offers a retry.
  final AppFailure? footerFailure;

  /// When the server answered (or the cache says it did).
  final DateTime? updatedAt;

  /// The rows came from the device; the stamp says how old they are.
  final bool fromCache;

  bool get hasMore => items.length < total;

  bool get isSearching => search.isNotEmpty;

  CatalogueState copyWith({
    List<CatalogItem>? items,
    int? total,
    String? currency,
    String? search,
    Object? priceListCode = _unset,
    bool? loadingFirstPage,
    bool? refreshing,
    bool? loadingMore,
    Object? firstPageFailure = _unset,
    Object? revalidateFailure = _unset,
    Object? footerFailure = _unset,
    Object? updatedAt = _unset,
    bool? fromCache,
  }) {
    return CatalogueState(
      items: items ?? this.items,
      total: total ?? this.total,
      currency: currency ?? this.currency,
      search: search ?? this.search,
      priceListCode: identical(priceListCode, _unset)
          ? this.priceListCode
          : priceListCode as String?,
      loadingFirstPage: loadingFirstPage ?? this.loadingFirstPage,
      refreshing: refreshing ?? this.refreshing,
      loadingMore: loadingMore ?? this.loadingMore,
      firstPageFailure: identical(firstPageFailure, _unset)
          ? this.firstPageFailure
          : firstPageFailure as AppFailure?,
      revalidateFailure: identical(revalidateFailure, _unset)
          ? this.revalidateFailure
          : revalidateFailure as AppFailure?,
      footerFailure: identical(footerFailure, _unset)
          ? this.footerFailure
          : footerFailure as AppFailure?,
      updatedAt: identical(updatedAt, _unset) ? this.updatedAt : updatedAt as DateTime?,
      fromCache: fromCache ?? this.fromCache,
    );
  }

  static const Object _unset = Object();
}

/// The paged catalogue: cache first, then the network, with one request at a
/// time and a search or currency change that cancels its predecessor.
final catalogueControllerProvider = NotifierProvider<CatalogueController, CatalogueState>(
  CatalogueController.new,
);

final class CatalogueController extends Notifier<CatalogueState> {
  /// design/07: the catalogue page is 100 rows, not the default 50.
  static const int pageSize = 100;

  CancelToken? _token;
  int _generation = 0;
  bool _disposed = false;

  @override
  CatalogueState build() {
    final String currency = ref.watch(catalogueEffectiveCurrencyProvider);
    final String search = ref.watch(catalogueSearchProvider);
    final int generation = ++_generation;

    _cancelInFlight();
    final CancelToken token = _token = CancelToken();
    _disposed = false;
    ref.onDispose(() {
      _disposed = true;
      _cancelInFlight();
    });

    unawaited(_loadFirstPage(currency, search, token, generation));
    return CatalogueState(currency: currency, search: search, loadingFirstPage: true);
  }

  /// Re-reads the first page, bypassing a fresh cache.
  ///
  /// The rows stay on screen while the request runs, so pull-to-refresh does
  /// not flash a skeleton over prices the user was reading.
  Future<void> refresh() async {
    if (_disposed) return;
    final String currency = state.currency;
    final String search = state.search;
    final int generation = ++_generation;

    _cancelInFlight();
    final CancelToken token = _token = CancelToken();

    state = state.copyWith(
      loadingFirstPage: state.items.isEmpty,
      refreshing: state.items.isNotEmpty,
      firstPageFailure: null,
      revalidateFailure: null,
      footerFailure: null,
    );
    await _loadFirstPage(currency, search, token, generation, forceNetwork: true);
  }

  /// Reads the next page and appends it, de-duplicating rows that overlap.
  Future<void> loadMore() async {
    if (_disposed || state.loadingFirstPage || state.refreshing || state.loadingMore) return;
    if (!state.hasMore) return;

    final int generation = _generation;
    final String currency = state.currency;
    final String search = state.search;
    final int offset = state.items.length;
    final CancelToken? token = _token;
    state = state.copyWith(loadingMore: true, footerFailure: null);

    try {
      final CatalogPage page = await ref
          .read(catalogRepositoryProvider)
          .page(
            currency: currency,
            offset: offset,
            limit: pageSize,
            search: search,
            cancelToken: token,
          );
      if (!_current(generation)) return;
      state = state.copyWith(
        items: _merge(state.items, page.items),
        total: page.total,
        loadingMore: false,
        footerFailure: null,
      );
    } on AppFailure catch (failure) {
      if (!_current(generation)) return;
      state = state.copyWith(loadingMore: false, footerFailure: failure);
    } on Object catch (error, stackTrace) {
      if (!_current(generation)) return;
      _log('the catalogue next page failed unexpectedly', error, stackTrace);
      state = state.copyWith(
        loadingMore: false,
        footerFailure: UnknownFailure(cause: error.toString()),
      );
    }
  }

  Future<void> _loadFirstPage(
    String currency,
    String search,
    CancelToken token,
    int generation, {
    bool forceNetwork = false,
  }) async {
    CatalogueCache? cache;
    if (search.isEmpty) cache = await _cache();

    if (!_current(generation)) return;

    if (!forceNetwork && search.isEmpty && cache != null) {
      final CachedCatalogue? cached = await cache.read(currency);
      if (!_current(generation)) return;
      if (cached != null) {
        state = CatalogueState(
          items: cached.page.items,
          total: cached.page.total,
          currency: currency,
          search: search,
          priceListCode: cached.page.priceListCode,
          updatedAt: cached.fetchedAt,
          fromCache: true,
          // A stale page is shown immediately and refreshed below, which is
          // exactly what the `refreshing` flag tells the footer to wait for.
          refreshing: cached.isStale,
        );
        if (cached.isFresh) return;
      }
    }

    await _fetchFirstPage(currency, search, token, generation, cache);
  }

  Future<void> _fetchFirstPage(
    String currency,
    String search,
    CancelToken token,
    int generation,
    CatalogueCache? cache,
  ) async {
    try {
      final CatalogPage page = await ref
          .read(catalogRepositoryProvider)
          .page(currency: currency, search: search, limit: pageSize, cancelToken: token);
      if (!_current(generation)) return;

      state = CatalogueState(
        items: page.items,
        total: page.total,
        currency: currency,
        search: search,
        priceListCode: page.priceListCode,
        updatedAt: ref.read(clockProvider).now(),
      );

      if (search.isEmpty && cache != null) {
        try {
          final CacheWriteOutcome outcome = await cache.write(currency, page);
          if (outcome != CacheWriteOutcome.stored) {
            _log('the catalogue page was not cached', StateError(outcome.name), StackTrace.current);
          }
        } on Object catch (error, stackTrace) {
          // A cache that cannot write must not fail a screen that already has
          // fresh rows; the next open simply fetches again.
          _log('the catalogue cache write failed', error, stackTrace);
        }
      }
    } on AppFailure catch (failure) {
      if (!_current(generation)) return;
      _failFirstPage(failure);
    } on Object catch (error, stackTrace) {
      if (!_current(generation)) return;
      _log('the catalogue first page failed unexpectedly', error, stackTrace);
      _failFirstPage(UnknownFailure(cause: error.toString()));
    }
  }

  void _failFirstPage(AppFailure failure) {
    if (state.items.isEmpty) {
      state = state.copyWith(loadingFirstPage: false, refreshing: false, firstPageFailure: failure);
      return;
    }
    state = state.copyWith(loadingFirstPage: false, refreshing: false, revalidateFailure: failure);
  }

  Future<CatalogueCache?> _cache() async {
    try {
      return await ref.read(catalogueCacheProvider.future);
    } on Object catch (error, stackTrace) {
      _log('the catalogue cache could not be opened', error, stackTrace);
      return null;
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

  /// Appends [page] to [existing], dropping rows already present.
  ///
  /// Offset paging can repeat a row when an item is inserted between two
  /// requests; de-duplicating by id keeps the list and its keys honest.
  static List<CatalogItem> _merge(List<CatalogItem> existing, List<CatalogItem> page) {
    final Set<String> seen = <String>{for (final item in existing) item.id};
    return <CatalogItem>[
      ...existing,
      for (final item in page)
        if (seen.add(item.id)) item,
    ];
  }
}
