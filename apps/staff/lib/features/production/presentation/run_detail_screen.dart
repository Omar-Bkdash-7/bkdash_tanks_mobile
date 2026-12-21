import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../permissions/application/permissions_controller.dart';
import '../../sales/presentation/amount_text.dart';
import '../application/runs_controller.dart';
import '../domain/production_run.dart';
import 'run_detail_actions.dart';
import 'run_detail_sections.dart';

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
        RunDetailHeader(run: _run),
        if (_run.status == RunStatus.completed &&
            (_run.inventoryStatus == RunInventoryStatus.pending ||
                _run.inventoryStatus == RunInventoryStatus.failed)) ...<Widget>[
          const SizedBox(height: BkdSpacing.sm),
          RunStockPosting(run: _run),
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
                RunMaterialRow(key: Key('run_material_row_${line.lineId}'), line: line),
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
        RunDetailActions(run: _run, busy: _busy, canWrite: canWrite, onBusy: _setBusy),
      ],
    );
  }

  void _setBusy(bool value) {
    if (mounted) setState(() => _busy = value);
  }
}
