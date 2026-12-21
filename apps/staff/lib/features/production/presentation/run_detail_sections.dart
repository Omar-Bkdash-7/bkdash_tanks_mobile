import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../inventory/presentation/quantity_text.dart';
import '../application/equipment_controller.dart';
import '../application/runs_controller.dart';
import '../domain/equipment.dart';
import '../domain/production_run.dart';
import 'production_labels.dart';

final class RunDetailHeader extends ConsumerWidget {
  const RunDetailHeader({super.key, required this.run});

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
final class RunMaterialRow extends StatelessWidget {
  const RunMaterialRow({super.key, required this.line});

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
final class RunStockPosting extends ConsumerStatefulWidget {
  const RunStockPosting({super.key, required this.run});

  final ProductionRun run;

  @override
  ConsumerState<RunStockPosting> createState() => _RunStockPostingState();
}

class _RunStockPostingState extends ConsumerState<RunStockPosting> {
  SagaPollController? _poller;

  @override
  void initState() {
    super.initState();
    if (widget.run.inventoryStatus == RunInventoryStatus.pending) {
      _poller = SagaPollController(check: _check)..start();
    }
  }

  @override
  void didUpdateWidget(covariant RunStockPosting oldWidget) {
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
    final ProductionRun run = await ref.read(runLookupProvider)(widget.run.runId);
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
