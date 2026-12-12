import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter/foundation.dart' show protected;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';

/// One page as a source answers it.
final class PagedPage<T> {
  const PagedPage({required this.items, required this.total, this.costsVisible = false});

  final List<T> items;

  /// The rows that match the query, not the rows in this page.
  final int total;

  /// Whether the server included cost fields (`costs:read`).
  final bool costsVisible;
}

/// The state every paged inventory list renders.
///
/// It separates a failed first page (the error state replaces the list) from a
/// failed next page (the rows already read stay and the footer retries), which
/// is the one rule design/08 asks of every list.
final class PagedState<T> {
  const PagedState({
    this.items = const [],
    this.total = 0,
    this.loading = false,
    this.loadingMore = false,
    this.failure,
    this.moreFailure,
    this.forbidden = false,
    this.costsVisible = false,
  });

  final List<T> items;
  final int total;
  final bool loading;
  final bool loadingMore;
  final AppFailure? failure;

  /// A failed next page; [failure] stays null so the list is not replaced.
  final AppFailure? moreFailure;
  final bool forbidden;
  final bool costsVisible;

  bool get hasMore => items.length < total;

  bool get loadingFirstPage => loading && items.isEmpty;

  String? get errorMessage => failure?.message;

  String? get footerErrorMessage => moreFailure?.message;

  PagedState<T> copyWith({
    List<T>? items,
    int? total,
    bool? loading,
    bool? loadingMore,
    AppFailure? failure,
    AppFailure? moreFailure,
    bool? forbidden,
    bool? costsVisible,
    bool clearFailure = false,
    bool clearMoreFailure = false,
  }) {
    return PagedState<T>(
      items: items ?? this.items,
      total: total ?? this.total,
      loading: loading ?? this.loading,
      loadingMore: loadingMore ?? this.loadingMore,
      failure: clearFailure ? null : failure ?? this.failure,
      moreFailure: clearMoreFailure ? null : moreFailure ?? this.moreFailure,
      forbidden: forbidden ?? this.forbidden,
      costsVisible: costsVisible ?? this.costsVisible,
    );
  }
}

/// The paging rules of the inventory lists, written once.
///
/// A subclass only says what one page is ([fetchPage]) and how a row is
/// identified ([keyOf]). Everything else — the generation counter that drops a
/// slow answer, the duplicate filter that keeps two pages from showing the same
/// row when new stock lands between them, the forbidden and failure states — is
/// here.
abstract class PagedController<T> extends Notifier<PagedState<T>> {
  /// The contract's page size for these lists.
  static const int pageSize = 20;

  int _generation = 0;
  bool _bootPending = false;

  /// The query the current list shows, for the screens that read it back.
  // The query is a request detail, not something a row list renders: exposing
  // it as a getter is deliberate, so Riverpod's state-only rule is relaxed.
  // ignore: avoid_public_notifier_properties
  Object get queryKey;

  @protected
  Future<PagedPage<T>> fetchPage({required int limit, required int offset});

  /// The identity that must appear once, however many pages are read.
  @protected
  Object keyOf(T item);

  /// A short phrase for the log line, e.g. "the items list".
  @protected
  String get listLabel;

  @override
  PagedState<T> build() {
    _bootPending = true;
    Future<void>.microtask(() async {
      _bootPending = false;
      if (!ref.mounted) return;
      await refresh();
    });
    return PagedState<T>(loading: true);
  }

  /// Whether the first read is still queued, so a route filter can join it.
  @protected
  bool get bootPending => _bootPending;

  Future<void> refresh() async {
    final int generation = ++_generation;
    state = state.copyWith(loading: true, clearFailure: true, clearMoreFailure: true);
    try {
      final PagedPage<T> page = await fetchPage(limit: pageSize, offset: 0);
      if (!ref.mounted || generation != _generation) return;
      state = PagedState<T>(items: page.items, total: page.total, costsVisible: page.costsVisible);
    } on ForbiddenFailure {
      if (!ref.mounted || generation != _generation) return;
      state = PagedState<T>(forbidden: true).copyWith(loading: false);
    } on AppFailure catch (failure) {
      if (!ref.mounted || generation != _generation) return;
      state = PagedState<T>(failure: failure, loading: false);
    } on Object catch (error, stackTrace) {
      if (!ref.mounted || generation != _generation) return;
      _log('could not read $listLabel', error, stackTrace);
      state = PagedState<T>(failure: UnknownFailure(cause: error), loading: false);
    }
  }

  Future<void> loadMore() async {
    if (state.loading || state.loadingMore || !state.hasMore) return;
    final int generation = _generation;
    state = state.copyWith(loadingMore: true, clearMoreFailure: true);
    try {
      final PagedPage<T> page = await fetchPage(limit: pageSize, offset: state.items.length);
      if (!ref.mounted || generation != _generation) return;
      final Set<Object> seen = <Object>{for (final item in state.items) keyOf(item)};
      final List<T> fresh = <T>[
        for (final item in page.items)
          if (seen.add(keyOf(item))) item,
      ];
      state = state.copyWith(
        items: <T>[...state.items, ...fresh],
        total: page.total,
        loadingMore: false,
        costsVisible: page.costsVisible,
      );
    } on AppFailure catch (failure) {
      if (!ref.mounted || generation != _generation) return;
      state = state.copyWith(loadingMore: false, moreFailure: failure);
    } on Object catch (error, stackTrace) {
      if (!ref.mounted || generation != _generation) return;
      _log('could not read the next page of $listLabel', error, stackTrace);
      state = state.copyWith(loadingMore: false, moreFailure: UnknownFailure(cause: error));
    }
  }

  void _log(String message, Object error, StackTrace stackTrace) {
    ref.read(loggerProvider).log(LogLevel.error, message, error: error, stackTrace: stackTrace);
  }
}
