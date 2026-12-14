import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../inventory/application/paged_list.dart';
import '../data/supplier_payments_repository.dart';
import '../domain/account.dart';
import '../domain/supplier_payment.dart';

final supplierPaymentsRepositoryProvider = Provider<SupplierPaymentsSource>((ref) {
  return SupplierPaymentsRepository(ref.watch(authStackProvider).http.dio);
});

final accountsRepositoryProvider = Provider<AccountsSource>((ref) {
  return AccountsRepository(ref.watch(authStackProvider).http.dio);
});

/// The accounts a payment may name; empty when the account cannot read them,
/// because the form then says no account is available instead of blocking.
final accountsProvider = FutureProvider<List<FinanceAccount>>((ref) async {
  try {
    return await ref.watch(accountsRepositoryProvider).list();
  } on AppFailure {
    return const <FinanceAccount>[];
  }
});

final class SupplierPaymentsQuery {
  const SupplierPaymentsQuery({this.supplierId});

  final String? supplierId;

  @override
  bool operator ==(Object other) =>
      other is SupplierPaymentsQuery && other.supplierId == supplierId;

  @override
  int get hashCode => supplierId.hashCode;
}

final supplierPaymentsControllerProvider =
    NotifierProvider<
      SupplierPaymentsController,
      PagedState<SupplierPayment, SupplierPaymentsQuery>
    >(SupplierPaymentsController.new);

/// The supplier payments of S5.3 on the shared paging engine.
final class SupplierPaymentsController
    extends PagedController<SupplierPayment, SupplierPaymentsQuery> {
  SupplierPaymentsController() : super(const SupplierPaymentsQuery());

  @override
  String get listLabel => 'the supplier payments';

  @override
  Object keyOf(SupplierPayment item) => item.paymentId;

  @override
  Future<PagedPage<SupplierPayment>> fetchPage({
    required SupplierPaymentsQuery query,
    required int limit,
    required int offset,
  }) async {
    final SupplierPaymentPage page = await ref
        .read(supplierPaymentsRepositoryProvider)
        .list(supplierId: query.supplierId, limit: limit, offset: offset);
    return PagedPage<SupplierPayment>(items: page.payments, total: page.total);
  }

  /// The supplier a link carried; the route decides the scope.
  void applySupplier(String? supplierId) {
    final SupplierPaymentsQuery next = SupplierPaymentsQuery(supplierId: supplierId);
    if (next == state.query) return;
    state = PagedState<SupplierPayment, SupplierPaymentsQuery>(query: next, loading: true);
    if (bootPending) return;
    unawaited(refresh());
  }
}

/// One supplier payment with its allocations; a void re-reads it.
final supplierPaymentProvider = FutureProvider.autoDispose.family<SupplierPayment, String>((
  ref,
  paymentId,
) {
  return ref.watch(supplierPaymentsRepositoryProvider).get(paymentId);
});

/// The create and the void, each followed by a list refresh.
final class SupplierPaymentWrites {
  SupplierPaymentWrites(this._ref);

  final Ref _ref;

  Future<SupplierPayment> create(
    SupplierPaymentWrite write, {
    required String idempotencyKey,
  }) async {
    final SupplierPayment payment = await _ref
        .read(supplierPaymentsRepositoryProvider)
        .create(write, idempotencyKey: idempotencyKey);
    _refreshList();
    return payment;
  }

  Future<SupplierPayment> voidPayment(
    String paymentId, {
    String? reason,
    required String idempotencyKey,
  }) async {
    final SupplierPayment payment = await _ref
        .read(supplierPaymentsRepositoryProvider)
        .voidPayment(paymentId, reason: reason, idempotencyKey: idempotencyKey);
    _refreshList();
    _ref.invalidate(supplierPaymentProvider(paymentId));
    return payment;
  }

  void _refreshList() =>
      unawaited(_ref.read(supplierPaymentsControllerProvider.notifier).refresh());
}

final supplierPaymentWritesProvider = Provider<SupplierPaymentWrites>(SupplierPaymentWrites.new);
