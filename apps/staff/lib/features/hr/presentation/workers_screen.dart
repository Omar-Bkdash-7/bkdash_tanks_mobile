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
import '../application/workers_controller.dart';
import '../domain/worker.dart';
import 'hr_labels.dart';

/// The workers list of S7.1, and the HR module's entry point.
///
/// The app bar leads to attendance, wage adjustments and payroll; the write
/// action appears only with `hr:write`, and the read states are the shared
/// paged-list states of the app.
class WorkersScreen extends ConsumerStatefulWidget {
  const WorkersScreen({super.key});

  @override
  ConsumerState<WorkersScreen> createState() => _WorkersScreenState();
}

class _WorkersScreenState extends ConsumerState<WorkersScreen> {
  late final TextEditingController _search = TextEditingController(
    text: ref.read(workersControllerProvider).query.search,
  );

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final PagedState<Worker, WorkersQuery> state = ref.watch(workersControllerProvider);
    final WorkersController controller = ref.read(workersControllerProvider.notifier);
    final bool canRead = permissions?.can(Permission.hrRead) ?? false;
    final bool canWrite = permissions?.can(Permission.hrWrite) ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.hr_workers),
        actions: <Widget>[
          if (canRead)
            IconButton(
              key: const Key('hr_attendance_button'),
              tooltip: l10n.hr_attendance,
              icon: const Icon(Icons.fact_check_outlined),
              onPressed: () => context.push(AppRoutes.attendance),
            ),
          if (canRead)
            IconButton(
              key: const Key('hr_adjustments_button'),
              tooltip: l10n.hr_adjustments,
              icon: const Icon(Icons.receipt_long_outlined),
              onPressed: () => context.push(AppRoutes.wageAdjustments),
            ),
          if (canRead)
            IconButton(
              key: const Key('hr_payroll_button'),
              tooltip: l10n.hr_payroll,
              icon: const Icon(Icons.account_balance_wallet_outlined),
              onPressed: () => context.push(AppRoutes.payroll),
            ),
        ],
      ),
      floatingActionButton: canWrite
          ? FloatingActionButton.extended(
              key: const Key('worker_new'),
              onPressed: () => context.push(AppRoutes.workerNew),
              icon: const Icon(Icons.person_add_alt_outlined),
              label: Text(l10n.workers_new),
            )
          : null,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: BkdPagedList<Worker>(
              items: state.items,
              hasMore: state.hasMore,
              loadingMore: state.loadingMore,
              loadingFirstPage: state.loadingFirstPage,
              forbidden: state.forbidden || permissions == null || !canRead,
              errorMessage: state.errorMessage,
              errorSupportCode: state.failure?.correlationId,
              footerError: state.footerErrorMessage,
              searchController: _search,
              searchHint: l10n.workers_searchHint,
              onSearchChanged: controller.search,
              onRefresh: controller.refresh,
              onLoadMore: controller.loadMore,
              onRetryLoadMore: controller.loadMore,
              onRetryError: controller.refresh,
              empty: BkdEmptyState(
                title: l10n.workers_empty,
                message: l10n.workers_emptyBody,
                icon: Icons.badge_outlined,
              ),
              itemBuilder: (context, worker) => _WorkerRow(worker: worker),
            ),
          ),
        ),
      ),
    );
  }
}

final class _WorkerRow extends StatelessWidget {
  const _WorkerRow({required this.worker});

  final Worker worker;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
      child: BkdCard(
        padding: EdgeInsets.zero,
        child: BkdListTile(
          key: Key('worker_row_${worker.workerId}'),
          title: worker.fullName,
          subtitle:
              '${worker.code} · ${payTypeLabel(l10n, worker.payType)} · ${worker.payCurrency}',
          trailing: BkdStatusChip(
            label: workerStatusLabel(l10n, worker.status),
            tone: workerStatusTone(worker.status),
          ),
          onTap: () => context.go(AppRoutes.worker(worker.workerId)),
        ),
      ),
    );
  }
}
