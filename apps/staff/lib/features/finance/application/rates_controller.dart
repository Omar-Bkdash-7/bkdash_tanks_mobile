import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../sales/application/invoices_controller.dart';
import '../data/rates_repository.dart';
import '../domain/exchange_rate.dart';

final ratesRepositoryProvider = Provider<RatesSource>((ref) {
  return RatesRepository(ref.watch(authStackProvider).http.dio);
});

final class RatesState {
  const RatesState({
    this.current = CurrentRates.empty,
    this.history = const <ExchangeRateRecord>[],
    this.nextCursor,
    this.loaded = false,
    this.loading = false,
    this.loadingMore = false,
    this.failure,
    this.moreFailure,
    this.forbidden = false,
  });

  final CurrentRates current;
  final List<ExchangeRateRecord> history;
  final String? nextCursor;
  final bool loaded;
  final bool loading;
  final bool loadingMore;
  final AppFailure? failure;
  final AppFailure? moreFailure;
  final bool forbidden;

  bool get loadingFirstPage => !loaded && loading;
  bool get hasMore => nextCursor != null;
}

final ratesControllerProvider = NotifierProvider<RatesController, RatesState>(RatesController.new);

/// The exchange-rate screen of S8.4: the current rate per currency and the
/// keyset-paged history log.
///
/// The first load asks for the current rates and the first history page in
/// parallel. A late answer from an earlier refresh is ignored, and a page's
/// rows are de-duplicated by id so a rate entered between two pages can never
/// show twice.
final class RatesController extends Notifier<RatesState> {
  static const int pageSize = 50;

  int _generation = 0;

  @override
  RatesState build() {
    Future<void>.microtask(() async {
      if (!ref.mounted) return;
      await refresh();
    });
    return const RatesState(loading: true);
  }

  Future<void> refresh() async {
    final int generation = ++_generation;
    final RatesState before = state;
    state = RatesState(
      current: before.current,
      history: before.history,
      nextCursor: before.nextCursor,
      loaded: before.loaded,
      loading: true,
      moreFailure: null,
    );
    try {
      final List<Object> answers = await Future.wait<Object>(<Future<Object>>[
        ref.read(ratesRepositoryProvider).current(),
        ref.read(ratesRepositoryProvider).history(limit: pageSize),
      ]);
      if (!ref.mounted || generation != _generation) return;
      final CurrentRates current = answers[0] as CurrentRates;
      final RateHistoryPage page = answers[1] as RateHistoryPage;
      state = RatesState(
        current: current,
        history: _dedupe(page.rates),
        nextCursor: page.nextCursor,
        loaded: true,
        loading: false,
      );
    } on ForbiddenFailure catch (failure) {
      if (!ref.mounted || generation != _generation) return;
      state = RatesState(
        current: before.current,
        history: before.history,
        nextCursor: before.nextCursor,
        loaded: before.loaded,
        failure: failure,
        forbidden: true,
      );
    } on AppFailure catch (failure) {
      if (!ref.mounted || generation != _generation) return;
      state = RatesState(
        current: before.current,
        history: before.history,
        nextCursor: before.nextCursor,
        loaded: before.loaded,
        failure: failure,
      );
    } on Object {
      if (!ref.mounted || generation != _generation) return;
      state = RatesState(
        current: before.current,
        history: before.history,
        nextCursor: before.nextCursor,
        loaded: before.loaded,
        failure: const UnknownFailure(),
      );
    }
  }

  Future<void> loadMore() async {
    final String? cursor = state.nextCursor;
    if (cursor == null || state.loadingMore || state.loading) return;
    final int generation = _generation;
    state = RatesState(
      current: state.current,
      history: state.history,
      nextCursor: cursor,
      loaded: state.loaded,
      loadingMore: true,
    );
    try {
      final RateHistoryPage page = await ref
          .read(ratesRepositoryProvider)
          .history(limit: pageSize, cursor: cursor);
      if (!ref.mounted || generation != _generation) return;
      state = RatesState(
        current: state.current,
        history: _dedupe(<ExchangeRateRecord>[...state.history, ...page.rates]),
        nextCursor: page.nextCursor,
        loaded: true,
      );
    } on ForbiddenFailure catch (failure) {
      if (!ref.mounted || generation != _generation) return;
      state = RatesState(
        current: state.current,
        history: state.history,
        nextCursor: cursor,
        loaded: state.loaded,
        moreFailure: failure,
        forbidden: true,
      );
    } on AppFailure catch (failure) {
      if (!ref.mounted || generation != _generation) return;
      state = RatesState(
        current: state.current,
        history: state.history,
        nextCursor: cursor,
        loaded: state.loaded,
        moreFailure: failure,
      );
    } on Object {
      if (!ref.mounted || generation != _generation) return;
      state = RatesState(
        current: state.current,
        history: state.history,
        nextCursor: cursor,
        loaded: state.loaded,
        moreFailure: const UnknownFailure(),
      );
    }
  }

  List<ExchangeRateRecord> _dedupe(List<ExchangeRateRecord> rows) {
    final Set<String> seen = <String>{};
    return <ExchangeRateRecord>[
      for (final row in rows)
        if (seen.add(row.id)) row,
    ];
  }
}

/// The exchange-rate create, followed by the refreshes it makes stale.
///
/// Every FX form reads `officialRatesProvider`; invalidating it makes the next
/// form open with the new rate, and the rates screen refreshes with the new
/// row in its history.
final class RateWrites {
  RateWrites(this._ref);

  final Ref _ref;

  Future<ExchangeRateSnapshot> create(RateWrite write, {required String idempotencyKey}) async {
    final ExchangeRateSnapshot snapshot = await _ref
        .read(ratesRepositoryProvider)
        .set(write, idempotencyKey: idempotencyKey);
    _ref.invalidate(officialRatesProvider);
    unawaited(_ref.read(ratesControllerProvider.notifier).refresh());
    return snapshot;
  }
}

final rateWritesProvider = Provider<RateWrites>(RateWrites.new);
