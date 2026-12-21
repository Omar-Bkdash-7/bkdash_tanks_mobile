import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../permissions/application/permissions_controller.dart';
import '../../sales/presentation/amount_text.dart';
import '../application/workers_controller.dart';
import '../domain/worker.dart';
import 'hr_labels.dart';
import 'worker_rate_sheet.dart';

/// One worker (S7.1): master data, effective-dated pay history, and the action
/// to add a new rate period.
///
/// History is never edited or deleted: a rate change adds a new period, and
/// the server refuses a period that overlaps another (`duplicate_period`).
class WorkerDetailScreen extends ConsumerWidget {
  const WorkerDetailScreen({super.key, required this.workerId});

  final String workerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final AsyncValue<Worker> worker = ref.watch(workerProvider(workerId));
    final bool canWrite = ref.watch(permissionsProvider)?.can(Permission.hrWrite) ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.workers_detail),
        actions: <Widget>[
          if (worker case AsyncData<Worker>(:final value))
            if (canWrite)
              IconButton(
                key: const Key('worker_edit'),
                tooltip: l10n.workers_edit,
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => context.push(AppRoutes.workerEdit(value.workerId)),
              ),
        ],
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: switch (worker) {
              AsyncData<Worker>(:final value) => _WorkerBody(worker: value),
              AsyncError<Worker>(:final error) => Padding(
                padding: const EdgeInsets.all(BkdSpacing.lg),
                child: BkdAsyncView<Worker>(
                  state: error is ForbiddenFailure
                      ? const BkdAsyncForbidden<Worker>()
                      : BkdAsyncFailure<Worker>(
                          error is AppFailure ? error : const UnknownFailure(),
                          onRetry: () => ref.invalidate(workerProvider(workerId)),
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

final class _WorkerBody extends ConsumerWidget {
  const _WorkerBody({required this.worker});

  final Worker worker;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final bool canWrite = permissions?.can(Permission.hrWrite) ?? false;
    final AsyncValue<List<WorkerRate>> rates = ref.watch(workerRatesProvider(worker.workerId));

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
                    child: Text(worker.fullName, style: Theme.of(context).textTheme.titleMedium),
                  ),
                  BkdStatusChip(
                    label: workerStatusLabel(l10n, worker.status),
                    tone: workerStatusTone(worker.status),
                  ),
                ],
              ),
              const SizedBox(height: BkdSpacing.sm),
              BkdKeyValueRow(label: l10n.workers_code, value: worker.code),
              _Row(label: l10n.workers_phone, value: worker.phone),
              _Row(label: l10n.workers_jobTitle, value: worker.jobTitle),
              _Row(label: l10n.workers_hireDate, value: worker.hireDate?.iso8601),
              _Row(label: l10n.workers_terminationDate, value: worker.terminationDate?.iso8601),
              BkdKeyValueRow(
                label: l10n.workers_payType,
                value: payTypeLabel(l10n, worker.payType),
              ),
              BkdKeyValueRow(label: l10n.workers_payCurrency, value: worker.payCurrency),
              _Row(label: l10n.workers_notes, value: worker.notes),
            ],
          ),
        ),
        const SizedBox(height: BkdSpacing.lg),
        Row(
          children: <Widget>[
            Expanded(child: BkdSectionHeader(title: l10n.workers_rates)),
            if (canWrite)
              TextButton.icon(
                key: const Key('worker_add_rate'),
                onPressed: () => _showAddRate(context, worker),
                icon: const Icon(Icons.add),
                label: Text(l10n.workers_addRate),
              ),
          ],
        ),
        switch (rates) {
          AsyncData<List<WorkerRate>>(:final value) when value.isEmpty => BkdCard(
            child: BkdEmptyState(
              title: l10n.workers_ratesEmpty,
              message: l10n.workers_ratesEmptyBody,
              icon: Icons.payments_outlined,
            ),
          ),
          AsyncData<List<WorkerRate>>(:final value) => Column(
            children: <Widget>[
              for (final rate in value)
                Padding(
                  padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
                  child: BkdCard(
                    padding: EdgeInsets.zero,
                    child: BkdListTile(
                      key: Key('worker_rate_${rate.rateId}'),
                      title: formatAmountWithCurrency(ref, rate.rate, rate.currency),
                      subtitle:
                          '${rate.effectiveFrom.iso8601} – '
                          '${rate.effectiveTo?.iso8601 ?? l10n.workers_rateOpenEnded}',
                    ),
                  ),
                ),
            ],
          ),
          AsyncError<List<WorkerRate>>(:final error) => BkdCard(
            child: error is NetworkFailure
                ? BkdOfflineState(
                    onRetry: () => ref.invalidate(workerRatesProvider(worker.workerId)),
                  )
                : BkdErrorState(
                    message: error is ForbiddenFailure
                        ? l10n.common_forbidden
                        : error is AppFailure
                        ? ErrorMessageResolver(l10n).forFailure(error, includeSupportCode: false)
                        : l10n.error_unexpected,
                    onRetry: () => ref.invalidate(workerRatesProvider(worker.workerId)),
                  ),
          ),
          _ => const BkdSkeletonList(itemCount: 2),
        },
      ],
    );
  }

  Future<void> _showAddRate(BuildContext context, Worker worker) {
    return showBkdBottomSheet<void>(
      context: context,
      builder: (context) => WorkerRateSheet(worker: worker),
    );
  }
}

final class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final String? value = this.value;
    if (value == null || value.isEmpty) return const SizedBox.shrink();
    return BkdKeyValueRow(label: label, value: value);
  }
}
