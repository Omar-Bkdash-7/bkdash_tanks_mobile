import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../inventory/application/paged_list.dart';
import '../../permissions/application/permissions_controller.dart';
import '../application/runs_controller.dart';
import '../domain/production_run.dart';
import 'production_labels.dart';

/// The run list of S6.3: the five states, the runs whose stock posting failed,
/// and the plan action.
class RunsScreen extends ConsumerStatefulWidget {
  const RunsScreen({super.key});

  @override
  ConsumerState<RunsScreen> createState() => _RunsScreenState();
}

class _RunsScreenState extends ConsumerState<RunsScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final PagedState<ProductionRun, RunsQuery> state = ref.watch(runsControllerProvider);
    final RunsController controller = ref.read(runsControllerProvider.notifier);
    final bool canRead = permissions?.can(Permission.productionRead) ?? false;
    final bool canWrite = permissions?.can(Permission.productionWrite) ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.production_runs),
        actions: <Widget>[
          if (canRead)
            IconButton(
              key: const Key('production_reports_button'),
              tooltip: l10n.production_reports,
              icon: const Icon(Icons.insights_outlined),
              onPressed: () => context.push(AppRoutes.reports),
            ),
        ],
      ),
      floatingActionButton: canWrite
          ? FloatingActionButton.extended(
              key: const Key('run_new'),
              onPressed: () => context.push(AppRoutes.runNew),
              icon: const Icon(Icons.add_task_outlined),
              label: Text(l10n.run_new),
            )
          : null,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: BkdPagedList<ProductionRun>(
              items: state.items,
              hasMore: state.hasMore,
              loadingMore: state.loadingMore,
              loadingFirstPage: state.loadingFirstPage,
              forbidden: state.forbidden || !canRead,
              errorMessage: state.errorMessage,
              errorSupportCode: state.failure?.correlationId,
              footerError: state.footerErrorMessage,
              filters: _filters(l10n),
              selectedFilters: _selected(state.query),
              onFiltersChanged: controller.applyFilters,
              onRefresh: controller.refresh,
              onLoadMore: controller.loadMore,
              onRetryLoadMore: controller.loadMore,
              onRetryError: controller.refresh,
              empty: BkdEmptyState(
                title: l10n.run_empty,
                message: l10n.run_emptyBody,
                icon: Icons.precision_manufacturing_outlined,
              ),
              itemBuilder: (context, run) => _RunRow(run: run),
            ),
          ),
        ),
      ),
    );
  }

  List<BkdFilterOption> _filters(AppLocalizations l10n) => <BkdFilterOption>[
    for (final status in RunStatus.values)
      BkdFilterOption(id: 'status:${status.wireName}', label: runStatusLabel(l10n, status)),
    BkdFilterOption(
      id: 'inventory:${RunInventoryStatus.failed.wireName}',
      label: l10n.run_needsResend,
    ),
  ];

  Set<String> _selected(RunsQuery query) => <String>{
    if (query.status != null) 'status:${query.status!.wireName}',
    if (query.inventoryStatus != null) 'inventory:${query.inventoryStatus!.wireName}',
  };
}

final class _RunRow extends StatelessWidget {
  const _RunRow({required this.run});

  final ProductionRun run;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final RunOutput? first = run.outputs.isEmpty ? null : run.outputs.first;
    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
      child: BkdCard(
        padding: EdgeInsets.zero,
        child: BkdListTile(
          key: Key('run_row_${run.runId}'),
          title: '${run.runNo} · ${first?.itemName ?? l10n.run_title}',
          subtitle: <String>[
            if (first != null) '${first.goodQty} ${first.unitCode}',
            if (run.plannedDate case final String date) date,
            if (run.inventoryStatus == RunInventoryStatus.failed) l10n.run_needsResend,
          ].join(' · '),
          trailing: BkdStatusChip(
            label: runStatusLabel(l10n, run.status),
            tone: runStatusTone(run.status),
          ),
          onTap: () => context.go(AppRoutes.run(run.runId)),
        ),
      ),
    );
  }
}
