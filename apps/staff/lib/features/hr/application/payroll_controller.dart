import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../inventory/application/paged_list.dart';
import '../data/payroll_repository.dart';
import '../domain/payroll.dart';

final payrollRepositoryProvider = Provider<PayrollSource>((ref) {
  return PayrollRepository(ref.watch(authStackProvider).http.dio);
});

/// The payroll periods list reads one status filter at a time.
final class PayrollQuery {
  const PayrollQuery({this.status});

  final PayrollStatus? status;

  @override
  bool operator ==(Object other) => other is PayrollQuery && other.status == status;

  @override
  int get hashCode => status.hashCode;
}

final payrollControllerProvider =
    NotifierProvider<PayrollController, PagedState<PayrollPeriod, PayrollQuery>>(
      PayrollController.new,
    );

/// The payroll periods list of S7.4 on the shared paging engine.
final class PayrollController extends PagedController<PayrollPeriod, PayrollQuery> {
  PayrollController() : super(const PayrollQuery());

  @override
  String get listLabel => 'the payroll periods';

  @override
  Object keyOf(PayrollPeriod item) => item.periodId;

  @override
  Future<PagedPage<PayrollPeriod>> fetchPage({
    required PayrollQuery query,
    required int limit,
    required int offset,
  }) async {
    final PayrollPeriodPage page = await ref
        .read(payrollRepositoryProvider)
        .list(status: query.status, limit: limit, offset: offset);
    return PagedPage<PayrollPeriod>(items: page.periods, total: page.total);
  }

  void setStatus(PayrollStatus? status) {
    final PayrollQuery next = PayrollQuery(status: status);
    if (next == state.query) return;
    state = PagedState<PayrollPeriod, PayrollQuery>(query: next, loading: true);
    unawaited(refresh());
  }
}

/// One payroll period with its items; every transition re-reads it.
final payrollPeriodProvider = FutureProvider.autoDispose.family<PayrollPeriodDetail, String>((
  ref,
  periodId,
) {
  return ref.watch(payrollRepositoryProvider).get(periodId);
});

/// The payroll lifecycle writes, each followed by the reads it makes stale.
///
/// Calculate, approve and cancel are separate calls with separate permissions
/// (`hr:write` and `payroll:approve`); the UI shows only the actions the
/// account may perform, and the server still authorises each one.
final class PayrollWrites {
  PayrollWrites(this._ref);

  final Ref _ref;

  Future<PayrollPeriod> create(PayrollCreateWrite write, {required String idempotencyKey}) async {
    final PayrollPeriod period = await _ref
        .read(payrollRepositoryProvider)
        .create(write, idempotencyKey: idempotencyKey);
    _afterList();
    return period;
  }

  Future<PayrollCalculation> calculate(
    String periodId, {
    required Map<String, String> fxRates,
    required String idempotencyKey,
  }) async {
    final PayrollCalculation calculation = await _ref
        .read(payrollRepositoryProvider)
        .calculate(periodId, fxRates: fxRates, idempotencyKey: idempotencyKey);
    _afterPeriod(periodId);
    return calculation;
  }

  Future<PayrollPeriod> approve(String periodId, {required String idempotencyKey}) async {
    final PayrollPeriod period = await _ref
        .read(payrollRepositoryProvider)
        .approve(periodId, idempotencyKey: idempotencyKey);
    _afterPeriod(periodId);
    return period;
  }

  Future<PayrollPeriod> cancel(
    String periodId, {
    required String reason,
    required String idempotencyKey,
  }) async {
    final PayrollPeriod period = await _ref
        .read(payrollRepositoryProvider)
        .cancel(periodId, reason: reason, idempotencyKey: idempotencyKey);
    _afterPeriod(periodId);
    return period;
  }

  Future<PayrollPayment> payItem(
    String itemId,
    PayrollItemPayWrite write, {
    required String idempotencyKey,
  }) async {
    final PayrollPayment payment = await _ref
        .read(payrollRepositoryProvider)
        .payItem(itemId, write, idempotencyKey: idempotencyKey);
    _afterPeriod(payment.item.periodId);
    return payment;
  }

  void _afterList() => unawaited(_ref.read(payrollControllerProvider.notifier).refresh());

  void _afterPeriod(String periodId) {
    _afterList();
    _ref.invalidate(payrollPeriodProvider(periodId));
  }
}

final payrollWritesProvider = Provider<PayrollWrites>(PayrollWrites.new);
