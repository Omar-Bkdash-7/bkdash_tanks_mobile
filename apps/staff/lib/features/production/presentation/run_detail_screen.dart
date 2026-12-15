import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../inventory/presentation/quantity_text.dart';
import '../../permissions/application/permissions_controller.dart';
import '../../sales/application/sales_config.dart';
import '../../sales/presentation/amount_text.dart';
import '../application/equipment_controller.dart';
import '../application/run_transitions.dart';
import '../application/runs_controller.dart';
import '../domain/equipment.dart';
import '../domain/production_run.dart';
import 'production_labels.dart';
import 'run_complete_sheet.dart';

/// One run (S6.3): the plan, the counted actuals, the stock posting and the
/// transitions the current state allows.
class RunDetailScreen extends ConsumerWidget {
  const RunDetailScreen({super.key, required this.runId});

  final String runId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final AsyncValue<ProductionRun> run = ref.watch(runProvider(runId));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.run_title)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: switch (run) {
              AsyncData<ProductionRun>(:final value) => _Body(run: value),
              AsyncError<ProductionRun>(:final error) => Padding(
                padding: const EdgeInsets.all(BkdSpacing.lg),
                child: BkdAsyncView<ProductionRun>(
                  state: error is ForbiddenFailure
                      ? const BkdAsyncForbidden<ProductionRun>()
                      : BkdAsyncFailure<ProductionRun>(
                          error is AppFailure ? error : const UnknownFailure(),
                          onRetry: () => ref.invalidate(runProvider(runId)),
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

final class _Body extends ConsumerStatefulWidget {
  const _Body({required this.run});

  final ProductionRun run;

  @override
  ConsumerState<_Body> createState() => _BodyState();
}

class _BodyState extends ConsumerState<_Body> {
  bool _busy = false;

  ProductionRun get _run => widget.run;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final bool canWrite = permissions?.can(Permission.productionWrite) ?? false;
    final bool canSeeCosts = permissions?.can(Permission.costsRead) ?? false;

    return ListView(
      padding: const EdgeInsets.all(BkdSpacing.md),
      children: <Widget>[
        _Header(run: _run),
        if (_run.status == RunStatus.completed &&
            (_run.inventoryStatus == RunInventoryStatus.pending ||
                _run.inventoryStatus == RunInventoryStatus.failed)) ...<Widget>[
          const SizedBox(height: BkdSpacing.sm),
          _StockPosting(run: _run),
        ],
        BkdSectionHeader(title: l10n.run_outputs),
        BkdCard(
          child: Column(
            children: <Widget>[
              for (final output in _run.outputs)
                BkdListTile(
                  key: Key('run_output_${output.lineId}'),
                  title: output.itemName,
                  subtitle:
                      '${l10n.run_goodQty}: ${output.goodQty} ${output.unitCode} · '
                      '${l10n.run_rejectQty}: ${output.rejectQty}',
                  trailing: canSeeCosts && output.totalCostBase != null
                      ? Text(formatBaseAmount(ref, output.totalCostBase))
                      : null,
                ),
            ],
          ),
        ),
        BkdSectionHeader(title: l10n.run_materials),
        BkdCard(
          child: Column(
            children: <Widget>[
              for (final line in _run.materials)
                _MaterialRow(key: Key('run_material_row_${line.lineId}'), line: line),
            ],
          ),
        ),
        if (canSeeCosts) ...<Widget>[
          BkdSectionHeader(title: l10n.run_costs),
          BkdCard(
            child: Column(
              children: <Widget>[
                BkdKeyValueRow(
                  label: l10n.run_materialCost,
                  value: formatBaseAmount(ref, _run.materialCostBase),
                ),
                BkdKeyValueRow(
                  label: l10n.run_extraCost,
                  value: formatBaseAmount(ref, _run.extraCostBase),
                ),
                BkdKeyValueRow(
                  label: l10n.run_totalCost,
                  value: formatBaseAmount(ref, _run.totalCostBase),
                  emphasized: true,
                ),
              ],
            ),
          ),
        ],
        if (_run.note case final String note) ...<Widget>[
          const SizedBox(height: BkdSpacing.sm),
          BkdCard(child: Text('${l10n.run_note}: $note')),
        ],
        _Actions(run: _run, busy: _busy, canWrite: canWrite, onBusy: _setBusy),
      ],
    );
  }

  void _setBusy(bool value) {
    if (mounted) setState(() => _busy = value);
  }
}

final class _Header extends ConsumerWidget {
  const _Header({required this.run});

  final ProductionRun run;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final String? equipmentId = run.equipmentId;
    final String equipment = equipmentId == null
        ? '—'
        : switch (equipmentId.isEmpty ? null : ref.watch(equipmentProvider(equipmentId))) {
            AsyncData<Equipment>(:final value) => value.name,
            _ => equipmentId,
          };

    return BkdCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(child: Text(run.runNo, style: Theme.of(context).textTheme.titleMedium)),
              BkdStatusChip(
                label: runStatusLabel(l10n, run.status),
                tone: runStatusTone(run.status),
              ),
            ],
          ),
          const SizedBox(height: BkdSpacing.sm),
          BkdKeyValueRow(label: l10n.run_equipment, value: equipment),
          if (run.plannedDate case final String date)
            BkdKeyValueRow(label: l10n.run_plannedDate, value: date),
          if (run.businessDate case final String date)
            BkdKeyValueRow(label: l10n.run_businessDate, value: date),
          if (run.shift case final String shift)
            BkdKeyValueRow(label: l10n.run_shift, value: shift),
          if (run.startedAt case final String started)
            BkdKeyValueRow(label: l10n.run_startedAt, value: started),
          if (run.completedAt case final String completed)
            BkdKeyValueRow(label: l10n.run_completedAt, value: completed),
          if (run.cancelReason case final String reason)
            BkdKeyValueRow(label: l10n.run_cancelReason, value: reason),
        ],
      ),
    );
  }
}

/// One component: planned, counted and the variance as a signed quantity.
final class _MaterialRow extends StatelessWidget {
  const _MaterialRow({super.key, required this.line});

  final RunMaterial line;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final String planned = line.plannedQty ?? '—';
    final String? variance = _variance(line.plannedQty, line.actualQty);

    return BkdListTile(
      title: line.materialName,
      subtitle: '${line.materialSku} · ${line.unitCode}',
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          Text('${line.actualQty} / $planned', style: BkdTextStyles.of(context).numericSmall),
          if (variance != null)
            Text(
              '${l10n.run_variance}: $variance',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: variance.startsWith('-') ? Theme.of(context).colorScheme.error : null,
              ),
            ),
        ],
      ),
    );
  }

  static String? _variance(String? planned, String actual) {
    if (planned == null) return null;
    try {
      final Quantity plannedQty = Quantity.parse(planned);
      final Quantity actualQty = Quantity.parse(actual);
      final Quantity variance = Quantity(actualQty.value - plannedQty.value);
      return variance.value == Decimal.zero ? null : formatQuantity(variance);
    } on Object {
      return null;
    }
  }
}

/// The stock posting behind a completed run: a saga banner while it runs, and
/// the server's own reason plus the resend action when it failed.
final class _StockPosting extends ConsumerStatefulWidget {
  const _StockPosting({required this.run});

  final ProductionRun run;

  @override
  ConsumerState<_StockPosting> createState() => _StockPostingState();
}

class _StockPostingState extends ConsumerState<_StockPosting> {
  SagaPollController? _poller;

  @override
  void initState() {
    super.initState();
    if (widget.run.inventoryStatus == RunInventoryStatus.pending) {
      _poller = SagaPollController(check: _check)..start();
    }
  }

  @override
  void didUpdateWidget(covariant _StockPosting oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.run.inventoryStatus == RunInventoryStatus.pending) {
      _poller ??= SagaPollController(check: _check)..start();
    } else {
      _poller?.dispose();
      _poller = null;
    }
  }

  @override
  void dispose() {
    _poller?.dispose();
    _poller = null;
    super.dispose();
  }

  Future<bool> _check() async {
    final ProductionRun run = await ref
        .read(productionRunsRepositoryProvider)
        .get(widget.run.runId);
    if (run.status == RunStatus.completed && run.inventoryStatus == RunInventoryStatus.pending) {
      return false;
    }
    if (!mounted) return true;
    ref.invalidate(runProvider(widget.run.runId));
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final SagaPollController? poller = _poller;
    if (poller != null) return BkdProcessingBanner.saga(controller: poller);

    return BkdCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.run_inventoryFailed,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              BkdStatusChip(
                label: runInventoryLabel(l10n, widget.run.inventoryStatus),
                tone: runInventoryTone(widget.run.inventoryStatus),
              ),
            ],
          ),
          if (widget.run.inventoryError case final String error) ...<Widget>[
            const SizedBox(height: BkdSpacing.xxs),
            Text(error, style: Theme.of(context).textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}

/// Start, complete, cancel, resend and reverse, each gated by the state the
/// server is in.
final class _Actions extends ConsumerStatefulWidget {
  const _Actions({
    required this.run,
    required this.busy,
    required this.canWrite,
    required this.onBusy,
  });

  final ProductionRun run;
  final bool busy;
  final bool canWrite;
  final ValueChanged<bool> onBusy;

  @override
  ConsumerState<_Actions> createState() => _ActionsState();
}

class _ActionsState extends ConsumerState<_Actions> {
  final BkdIdempotentIntent _cancelIntent = BkdIdempotentIntent();
  final BkdIdempotentIntent _resendIntent = BkdIdempotentIntent();
  final BkdIdempotentIntent _reverseIntent = BkdIdempotentIntent();
  final BkdIdempotentIntent _actualsIntent = BkdIdempotentIntent();
  final BkdIdempotentIntent _completeIntent = BkdIdempotentIntent();

  ProductionRun get _run => widget.run;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (!widget.canWrite) return const SizedBox.shrink();
    final bool busy = widget.busy;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SizedBox(height: BkdSpacing.lg),
        if (_run.canStart)
          BkdIdempotentButton(
            key: const Key('run_start'),
            label: l10n.run_start,
            icon: Icons.play_arrow_outlined,
            expand: true,
            onSubmit: _start,
          ),
        if (_run.canComplete) ...<Widget>[
          const SizedBox(height: BkdSpacing.xs),
          BkdButton(
            key: const Key('run_complete'),
            label: l10n.run_complete,
            icon: Icons.check_circle_outline,
            expand: true,
            onPressed: busy ? null : _complete,
          ),
        ],
        if (_run.canResend) ...<Widget>[
          const SizedBox(height: BkdSpacing.xs),
          BkdButton(
            key: const Key('run_resend'),
            label: l10n.run_resend,
            icon: Icons.refresh_outlined,
            expand: true,
            onPressed: busy ? null : _resend,
          ),
        ],
        if (_run.canReverse) ...<Widget>[
          const SizedBox(height: BkdSpacing.xs),
          BkdButton(
            key: const Key('run_reverse'),
            label: l10n.run_reverse,
            icon: Icons.undo_outlined,
            variant: BkdButtonVariant.destructive,
            expand: true,
            onPressed: busy ? null : _reverse,
          ),
        ],
        if (_run.canCancel) ...<Widget>[
          const SizedBox(height: BkdSpacing.xs),
          BkdButton(
            key: const Key('run_cancel'),
            label: l10n.run_cancel,
            icon: Icons.cancel_outlined,
            variant: BkdButtonVariant.destructive,
            expand: true,
            onPressed: busy ? null : _cancel,
          ),
        ],
      ],
    );
  }

  Future<void> _start(String idempotencyKey) async {
    final l10n = AppLocalizations.of(context);
    try {
      await ref.read(runWritesProvider).start(_run.runId, idempotencyKey: idempotencyKey);
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.run_started);
    } on AppFailure catch (failure) {
      if (!mounted) return;
      BkdSnackBars.error(context, _failureText(l10n, failure));
      rethrow;
    } on Object {
      if (!mounted) return;
      BkdSnackBars.error(context, l10n.error_unexpected);
      rethrow;
    }
  }

  /// The counted actuals first, then the completion, each with its own key: a
  /// timeout on either leaves a record the tray can check.
  Future<void> _complete() async {
    final l10n = AppLocalizations.of(context);
    final RunCounts? counts = await showRunCompleteSheet(context, _run);
    if (counts == null || !mounted) return;

    widget.onBusy(true);
    final BusinessDate today = currentBusinessDate(ref.read(clockProvider).now());
    try {
      final ProductionRun updated = await _actualsIntent.run<ProductionRun>(
        (key) => ref
            .read(runWritesProvider)
            .updateActuals(
              _run.runId,
              RunActuals(
                outputs: counts.outputs,
                materials: counts.materials,
                expectedVersion: _run.version,
              ),
              idempotencyKey: key,
            ),
      );
      await _completeIntent.run<ProductionRun>(
        (key) => ref
            .read(runCompletionsProvider)
            .complete(
              updated,
              RunCompletion(businessDate: today, expectedVersion: updated.version),
              idempotencyKey: key,
            ),
      );
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.run_completed);
    } on AppFailure catch (failure) {
      if (!mounted) return;
      BkdSnackBars.error(context, _failureText(l10n, failure));
    } on Object {
      if (!mounted) return;
      BkdSnackBars.error(context, l10n.error_unexpected);
    } finally {
      widget.onBusy(false);
    }
  }

  Future<void> _cancel() async {
    final l10n = AppLocalizations.of(context);
    final String? reason = await showBkdReasonDialog(
      context: context,
      title: l10n.run_cancel,
      message: l10n.run_cancelBody,
      confirmLabel: l10n.run_cancel,
    );
    if (reason == null || !mounted) return;

    widget.onBusy(true);
    try {
      await _cancelIntent.run<void>((key) async {
        await ref.read(runWritesProvider).cancel(_run.runId, reason: reason, idempotencyKey: key);
      });
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.run_cancelled);
    } on AppFailure catch (failure) {
      if (!mounted) return;
      BkdSnackBars.error(context, _failureText(l10n, failure));
    } on Object {
      if (!mounted) return;
      BkdSnackBars.error(context, l10n.error_unexpected);
    } finally {
      widget.onBusy(false);
    }
  }

  /// Resend asks twice: once for the reason it exists, once to confirm.
  Future<void> _resend() async {
    final l10n = AppLocalizations.of(context);
    final bool first = await _confirm(
      title: l10n.run_resendTitle,
      body: l10n.run_resendBody,
      confirmKey: const Key('run_resend_confirm'),
    );
    if (!first || !mounted) return;

    widget.onBusy(true);
    try {
      await _resendIntent.run<void>((key) async {
        await ref.read(runWritesProvider).resend(_run.runId, idempotencyKey: key);
      });
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.run_resent);
    } on AppFailure catch (failure) {
      if (!mounted) return;
      BkdSnackBars.error(context, _failureText(l10n, failure));
    } on Object {
      if (!mounted) return;
      BkdSnackBars.error(context, l10n.error_unexpected);
    } finally {
      widget.onBusy(false);
    }
  }

  /// Reverse asks for a reason and then confirms it.
  Future<void> _reverse() async {
    final l10n = AppLocalizations.of(context);
    final String? reason = await showBkdReasonDialog(
      context: context,
      title: l10n.run_reverse,
      message: l10n.run_reverseBody,
      confirmLabel: l10n.run_continue,
    );
    if (reason == null || !mounted) return;

    final bool confirmed = await _confirm(
      title: l10n.run_reverseTitle,
      body: l10n.run_reverseBody,
      confirmKey: const Key('run_reverse_confirm'),
    );
    if (!confirmed || !mounted) return;

    widget.onBusy(true);
    try {
      await _reverseIntent.run<void>((key) async {
        await ref.read(runWritesProvider).reverse(_run.runId, reason: reason, idempotencyKey: key);
      });
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.run_reversed);
    } on AppFailure catch (failure) {
      if (!mounted) return;
      BkdSnackBars.error(context, _failureText(l10n, failure));
    } on Object {
      if (!mounted) return;
      BkdSnackBars.error(context, l10n.error_unexpected);
    } finally {
      widget.onBusy(false);
    }
  }

  Future<bool> _confirm({
    required String title,
    required String body,
    required Key confirmKey,
  }) async {
    final l10n = AppLocalizations.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.bom_cancel),
          ),
          TextButton(
            key: confirmKey,
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.run_continue),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  String _failureText(AppLocalizations l10n, AppFailure failure) =>
      ErrorMessageResolver(l10n).forFailure(failure, includeSupportCode: false);
}
