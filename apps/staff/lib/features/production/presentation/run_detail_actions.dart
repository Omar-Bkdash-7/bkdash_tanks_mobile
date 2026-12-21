import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../sales/application/sales_config.dart';
import '../application/run_transitions.dart';
import '../application/runs_controller.dart';
import '../domain/production_run.dart';
import 'run_complete_sheet.dart';

/// Start, complete, cancel, resend and reverse, each gated by the state the
/// server is in.
final class RunDetailActions extends ConsumerStatefulWidget {
  const RunDetailActions({
    super.key,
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
  ConsumerState<RunDetailActions> createState() => _RunDetailActionsState();
}

class _RunDetailActionsState extends ConsumerState<RunDetailActions> {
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
