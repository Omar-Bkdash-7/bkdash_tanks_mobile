import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../data/payments_repository.dart';
import '../domain/cash_sale.dart';
import '../domain/payment.dart';

final paymentsRepositoryProvider = Provider<PaymentsSource>((ref) {
  return PaymentsRepository(ref.watch(authStackProvider).http.dio);
});

final class PaymentsState {
  const PaymentsState({
    this.items = const <Payment>[],
    this.total = 0,
    this.loading = false,
    this.loadingMore = false,
    this.failure,
    this.moreFailure,
    this.forbidden = false,
  });

  final List<Payment> items;
  final int total;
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

final paymentsControllerProvider = NotifierProvider<PaymentsController, PaymentsState>(
  PaymentsController.new,
);

/// The receipts list of design/03: newest first, the same paging rule as the
/// other sales lists. The contract offers no filters here, so the list only
/// pages.
final class PaymentsController extends Notifier<PaymentsState> {
  static const int pageSize = 20;

  int _generation = 0;

  @override
  PaymentsState build() {
    Future<void>.microtask(refresh);
    return const PaymentsState(loading: true);
  }

  Future<void> refresh() async {
    final int generation = ++_generation;
    state = PaymentsState(items: state.items, total: state.total, loading: true);
    try {
      final PaymentPage page = await ref.read(paymentsRepositoryProvider).list(limit: pageSize);
      if (!ref.mounted || generation != _generation) return;
      state = PaymentsState(items: page.payments, total: page.total);
    } on ForbiddenFailure {
      if (!ref.mounted || generation != _generation) return;
      state = const PaymentsState(forbidden: true);
    } on AppFailure catch (failure) {
      if (!ref.mounted || generation != _generation) return;
      state = PaymentsState(failure: failure);
    } on Object catch (error, stackTrace) {
      if (!ref.mounted || generation != _generation) return;
      ref
          .read(loggerProvider)
          .log(LogLevel.error, 'could not read the payments', error: error, stackTrace: stackTrace);
      state = PaymentsState(failure: UnknownFailure(cause: error));
    }
  }

  Future<void> loadMore() async {
    if (state.loading || state.loadingMore || !state.hasMore) return;
    final int generation = _generation;
    state = PaymentsState(items: state.items, total: state.total, loadingMore: true);
    try {
      final PaymentPage page = await ref
          .read(paymentsRepositoryProvider)
          .list(limit: pageSize, offset: state.items.length);
      if (!ref.mounted || generation != _generation) return;
      state = PaymentsState(items: <Payment>[...state.items, ...page.payments], total: page.total);
    } on AppFailure catch (failure) {
      if (!ref.mounted || generation != _generation) return;
      state = PaymentsState(items: state.items, total: state.total, moreFailure: failure);
    } on Object catch (error, stackTrace) {
      if (!ref.mounted || generation != _generation) return;
      ref
          .read(loggerProvider)
          .log(
            LogLevel.error,
            'could not read the next page of payments',
            error: error,
            stackTrace: stackTrace,
          );
      state = PaymentsState(
        items: state.items,
        total: state.total,
        moreFailure: UnknownFailure(cause: error),
      );
    }
  }
}

/// One receipt with its allocations; a write re-reads it.
final paymentProvider = FutureProvider.autoDispose.family<Payment, String>((ref, paymentId) {
  return ref.watch(paymentsRepositoryProvider).get(paymentId);
});

/// The two money writes, each with the caller's key.
final class PaymentWrites {
  PaymentWrites(this._ref);

  final Ref _ref;

  Future<PaymentResult> create(PaymentDraft draft, {required String idempotencyKey}) async {
    final PaymentResult result = await _ref
        .read(paymentsRepositoryProvider)
        .create(draft, idempotencyKey: idempotencyKey);
    _after(result.payment.paymentId);
    return result;
  }

  Future<PaymentResult> voidPayment(
    String paymentId, {
    String? reason,
    required String idempotencyKey,
  }) async {
    final PaymentResult result = await _ref
        .read(paymentsRepositoryProvider)
        .voidPayment(paymentId, reason: reason, idempotencyKey: idempotencyKey);
    _after(paymentId);
    return result;
  }

  Future<CashSaleResult> cashSale(CashSaleDraft draft, {required String idempotencyKey}) async {
    final CashSaleResult result = await _ref
        .read(paymentsRepositoryProvider)
        .cashSale(draft, idempotencyKey: idempotencyKey);
    _after(result.payment.paymentId);
    return result;
  }

  void _after(String paymentId) {
    _ref.invalidate(paymentProvider(paymentId));
    unawaited(_ref.read(paymentsControllerProvider.notifier).refresh());
  }
}

final paymentWritesProvider = Provider<PaymentWrites>(PaymentWrites.new);
