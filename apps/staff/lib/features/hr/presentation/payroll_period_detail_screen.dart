import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../permissions/application/permissions_controller.dart';
import '../../sales/application/sales_config.dart';
import '../../sales/presentation/amount_text.dart';
import '../../sales/presentation/receipt_screen.dart';
import '../application/payroll_controller.dart';
import '../application/workers_controller.dart';
import '../data/workers_repository.dart';
import '../domain/payroll.dart';
import '../domain/worker.dart';
import 'hr_form_support.dart';
import 'hr_labels.dart';
import 'payroll_document.dart';
import 'payroll_pay_sheet.dart';
import 'payroll_period_parts.dart';

/// One payroll period of S7.4 with its items, totals and lifecycle actions.
///
/// Calculate needs `hr:write`, approve and cancel need `payroll:approve`; the
/// UI shows only the actions the account may do and hides the rest. A wrong
/// state (409 `not_draft`, `not_calculated`, `already_paid`,...) shows the
/// contract's sentence and re-reads the period.
class PayrollPeriodDetailScreen extends ConsumerWidget {
  const PayrollPeriodDetailScreen({super.key, required this.periodId});

  final String periodId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final AsyncValue<PayrollPeriodDetail> detail = ref.watch(payrollPeriodProvider(periodId));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.payroll_title)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: switch (detail) {
              AsyncData<PayrollPeriodDetail>(:final value) => _DetailBody(
                periodId: periodId,
                detail: value,
              ),
              AsyncError<PayrollPeriodDetail>(:final error) => Padding(
                padding: const EdgeInsets.all(BkdSpacing.lg),
                child: BkdAsyncView<PayrollPeriodDetail>(
                  state: error is ForbiddenFailure
                      ? const BkdAsyncForbidden<PayrollPeriodDetail>()
                      : BkdAsyncFailure<PayrollPeriodDetail>(
                          error is AppFailure ? error : const UnknownFailure(),
                          onRetry: () => ref.invalidate(payrollPeriodProvider(periodId)),
                        ),
                  builder: (context, value) => const SizedBox.shrink(),
                ),
              ),
              _ => const BkdSkeletonList(itemCount: 6),
            },
          ),
        ),
      ),
    );
  }
}

final class _DetailBody extends ConsumerStatefulWidget {
  const _DetailBody({required this.periodId, required this.detail});

  final String periodId;
  final PayrollPeriodDetail detail;

  @override
  ConsumerState<_DetailBody> createState() => _DetailBodyState();
}

class _DetailBodyState extends ConsumerState<_DetailBody> {
  bool _busy = false;

  /// Payment details the user just entered, kept for the receipt of this visit.
  final Map<String, PayrollItemPayWrite> _payments = <String, PayrollItemPayWrite>{};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final bool canWrite = permissions?.can(Permission.hrWrite) ?? false;
    final bool canApprove = permissions?.can(Permission.payrollApprove) ?? false;
    final bool canPay = permissions?.can(Permission.payrollPay) ?? false;
    final PayrollPeriodDetail detail = widget.detail;
    final PayrollPeriod period = detail.period;
    final bool anyPaid = detail.items.any((item) => item.status == PayrollItemStatus.paid);
    final bool canCancel =
        canApprove &&
        !anyPaid &&
        (period.status == PayrollStatus.draft ||
            period.status == PayrollStatus.calculated ||
            period.status == PayrollStatus.approved);
    final Map<String, String> workerNames = switch (ref.watch(workforceProvider)) {
      AsyncData<List<Worker>>(:final value) => <String, String>{
        for (final worker in value) worker.workerId: worker.fullName,
      },
      _ => const <String, String>{},
    };

    return ListView(
      padding: const EdgeInsets.all(BkdSpacing.md),
      children: <Widget>[
        BkdCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(period.docNo, style: Theme.of(context).textTheme.titleMedium),
                  ),
                  BkdStatusChip(
                    label: payrollStatusLabel(l10n, period.status),
                    tone: payrollStatusTone(period.status),
                  ),
                ],
              ),
              const SizedBox(height: BkdSpacing.sm),
              BkdKeyValueRow(label: l10n.payroll_name, value: period.name),
              BkdKeyValueRow(
                label: l10n.payroll_period,
                value: '${period.startDate.iso8601} – ${period.endDate.iso8601}',
              ),
              BkdKeyValueRow(label: l10n.payroll_version, value: period.version.toString()),
              if (period.confirmedAt case final String confirmedAt)
                BkdKeyValueRow(label: l10n.payroll_confirmedAt, value: confirmedAt),
              if (period.paidAt case final String paidAt)
                BkdKeyValueRow(label: l10n.payroll_paidAt, value: paidAt),
            ],
          ),
        ),
        if (period.status == PayrollStatus.draft && canWrite) ...<Widget>[
          const SizedBox(height: BkdSpacing.md),
          BkdButton(
            key: const Key('payroll_calculate'),
            label: l10n.payroll_calculate,
            icon: Icons.calculate_outlined,
            expand: true,
            loading: _busy,
            onPressed: _busy ? null : _calculate,
          ),
        ],
        if (period.status == PayrollStatus.calculated && canApprove) ...<Widget>[
          const SizedBox(height: BkdSpacing.md),
          BkdButton(
            key: const Key('payroll_approve'),
            label: l10n.payroll_approve,
            icon: Icons.fact_check_outlined,
            expand: true,
            loading: _busy,
            onPressed: _busy ? null : _approve,
          ),
        ],
        if (period.status == PayrollStatus.calculated && !canApprove) ...<Widget>[
          const SizedBox(height: BkdSpacing.sm),
          Text(l10n.payroll_waitingApproval, key: const Key('payroll_waiting_approval')),
        ],
        if (canCancel) ...<Widget>[
          const SizedBox(height: BkdSpacing.xs),
          BkdButton(
            key: const Key('payroll_cancel'),
            label: l10n.payroll_cancel,
            icon: Icons.cancel_outlined,
            variant: BkdButtonVariant.destructive,
            expand: true,
            onPressed: _busy ? null : _cancel,
          ),
        ],
        const SizedBox(height: BkdSpacing.lg),
        BkdSectionHeader(title: l10n.payroll_items),
        const SizedBox(height: BkdSpacing.xs),
        if (detail.items.isEmpty)
          BkdCard(
            child: BkdEmptyState(
              title: l10n.payroll_itemsEmpty,
              message: l10n.payroll_itemsEmptyBody,
              icon: Icons.receipt_long_outlined,
            ),
          )
        else
          for (final item in detail.items)
            _itemCard(
              context,
              item,
              workerName: workerNames[item.workerId] ?? item.workerId,
              period: period,
              canPay: canPay,
            ),
        const SizedBox(height: BkdSpacing.lg),
        BkdSectionHeader(title: l10n.payroll_totals),
        const SizedBox(height: BkdSpacing.xs),
        BkdCard(
          child: Column(
            children: <Widget>[
              for (final entry in detail.netTotalsByCurrency().entries)
                BkdKeyValueRow(
                  label: l10n.payroll_totalCurrency(entry.key),
                  value: formatCurrencyAmount(ref, entry.value, entry.key),
                ),
              BkdKeyValueRow(
                label: l10n.payroll_totalNetBase,
                value: formatBaseAmount(ref, detail.totalNetBase()),
                emphasized: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _itemCard(
    BuildContext context,
    PayrollItem item, {
    required String workerName,
    required PayrollPeriod period,
    required bool canPay,
  }) {
    final bool payable =
        canPay &&
        period.status == PayrollStatus.approved &&
        item.status == PayrollItemStatus.pending;
    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
      child: PayrollItemCard(
        item: item,
        workerName: workerName,
        onPay: payable ? () => _pay(context, item, workerName, period) : null,
        onReceipt: item.status == PayrollItemStatus.paid
            ? () => _openReceipt(context, item, workerName, period)
            : null,
      ),
    );
  }

  Future<void> _pay(
    BuildContext context,
    PayrollItem item,
    String workerName,
    PayrollPeriod period,
  ) async {
    final PayrollItemPayWrite? write = await showBkdBottomSheet<PayrollItemPayWrite>(
      context: context,
      builder: (context) => PayrollPaySheet(item: item, period: period, workerName: workerName),
    );
    if (write == null || !mounted) return;
    setState(() => _payments[item.itemId] = write);
  }

  void _openReceipt(
    BuildContext context,
    PayrollItem item,
    String workerName,
    PayrollPeriod period,
  ) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ReceiptScreen(
          content: payrollPaymentReceipt(
            ref,
            l10n,
            item: item,
            period: period,
            workerName: workerName,
            payment: _payments[item.itemId],
          ),
          fileName: payrollReceiptFileName(item),
        ),
      ),
    );
  }

  Future<void> _calculate() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final String base = ref.read(salesConfigProvider)?.baseCurrency ?? 'SYP';
    final List<String> currencies;
    try {
      currencies = await _neededCurrencies(base);
    } on Object catch (failure) {
      if (!mounted) return;
      BkdSnackBars.error(context, hrFailureMessage(l10n, failure));
      return;
    }
    if (!mounted) return;
    final Map<String, String>? fxRates = await showBkdBottomSheet<Map<String, String>>(
      context: context,
      builder: (context) => PayrollCalculateSheet(currencies: currencies, baseCurrency: base),
    );
    if (fxRates == null || !mounted || _busy) return;

    setState(() => _busy = true);
    try {
      final BkdIdempotentIntent intent = BkdIdempotentIntent();
      await intent.run((key) {
        return ref
            .read(payrollWritesProvider)
            .calculate(widget.periodId, fxRates: fxRates, idempotencyKey: key);
      });
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.payroll_calculated);
    } on AppFailure catch (failure) {
      if (!mounted) return;
      BkdSnackBars.error(context, hrFailureMessage(l10n, failure));
      _refreshAfterRefusal();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<List<String>> _neededCurrencies(String base) async {
    final WorkersSource source = ref.read(workersRepositoryProvider);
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
        if (worker.payCurrency != base) worker.payCurrency,
    };
    return currencies.toList(growable: false)..sort();
  }

  Future<void> _approve() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    // The approve route takes no body, so there is no reason field; the
    // confirmation is the final step and the call carries an idempotency key.
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.payroll_approveTitle),
        content: Text(l10n.payroll_approveBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.common_actionCancel),
          ),
          TextButton(
            key: const Key('payroll_approve_confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.payroll_approve),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted || _busy) return;

    setState(() => _busy = true);
    try {
      final BkdIdempotentIntent intent = BkdIdempotentIntent();
      await intent.run((key) {
        return ref.read(payrollWritesProvider).approve(widget.periodId, idempotencyKey: key);
      });
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.payroll_approved);
    } on AppFailure catch (failure) {
      if (!mounted) return;
      BkdSnackBars.error(context, hrFailureMessage(l10n, failure));
      _refreshAfterRefusal();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancel() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final String? reason = await showBkdReasonDialog(
      context: context,
      title: l10n.payroll_cancelTitle,
      message: l10n.payroll_cancelBody,
      confirmLabel: l10n.payroll_cancel,
    );
    if (reason == null || !mounted || _busy) return;

    setState(() => _busy = true);
    try {
      final BkdIdempotentIntent intent = BkdIdempotentIntent();
      await intent.run((key) {
        return ref
            .read(payrollWritesProvider)
            .cancel(widget.periodId, reason: reason, idempotencyKey: key);
      });
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.payroll_cancelled);
    } on AppFailure catch (failure) {
      if (!mounted) return;
      BkdSnackBars.error(context, hrFailureMessage(l10n, failure));
      _refreshAfterRefusal();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// A refusal is usually a state the app has not seen yet; re-reading the
  /// period replaces the stale action buttons with the server's state.
  void _refreshAfterRefusal() {
    ref.invalidate(payrollPeriodProvider(widget.periodId));
  }
}
