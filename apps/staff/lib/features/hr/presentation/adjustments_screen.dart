import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../../inventory/application/paged_list.dart';
import '../../permissions/application/permissions_controller.dart';
import '../../sales/application/sales_config.dart';
import '../../sales/presentation/amount_text.dart';
import '../application/adjustments_controller.dart';
import '../application/workers_controller.dart';
import '../domain/wage_adjustment.dart';
import '../domain/worker.dart';
import 'adjustment_sheet.dart';
import 'hr_labels.dart';
import 'worker_picker_sheet.dart';

/// The wage adjustment list of S7.3 with worker, period, kind and status
/// filters, the create action (`hr:write`) and the void action with a reason.
class WageAdjustmentsScreen extends ConsumerWidget {
  const WageAdjustmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final PagedState<WageAdjustment, AdjustmentsQuery> state = ref.watch(
      adjustmentsControllerProvider,
    );
    final AdjustmentsController controller = ref.read(adjustmentsControllerProvider.notifier);
    final bool canRead = permissions?.can(Permission.hrRead) ?? false;
    final bool canWrite = permissions?.can(Permission.hrWrite) ?? false;
    final AdjustmentsQuery query = state.query;

    final Map<String, String> workerNames = switch (ref.watch(workforceProvider)) {
      AsyncData<List<Worker>>(:final value) => <String, String>{
        for (final worker in value) worker.workerId: worker.fullName,
      },
      _ => const <String, String>{},
    };
    final String? selectedWorkerName = query.workerId == null ? null : workerNames[query.workerId!];
    final bool hasFilters =
        query.workerId != null ||
        query.kind != null ||
        query.status != null ||
        query.from != null ||
        query.to != null;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.adjustments_title)),
      floatingActionButton: canWrite
          ? FloatingActionButton.extended(
              key: const Key('adjustment_new'),
              onPressed: () => context.push(AppRoutes.wageAdjustmentNew),
              icon: const Icon(Icons.add),
              label: Text(l10n.adjustments_new),
            )
          : null,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    BkdSpacing.md,
                    BkdSpacing.xs,
                    BkdSpacing.md,
                    0,
                  ),
                  child: Wrap(
                    spacing: BkdSpacing.xs,
                    runSpacing: BkdSpacing.xxs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      OutlinedButton.icon(
                        key: const Key('adjustments_filter_worker'),
                        onPressed: () => _pickWorker(context, ref),
                        icon: const Icon(Icons.person_outline),
                        label: Text(selectedWorkerName ?? l10n.adjustments_allWorkers),
                      ),
                      OutlinedButton.icon(
                        key: const Key('adjustments_filter_period'),
                        onPressed: () => _pickPeriod(context, ref),
                        icon: const Icon(Icons.date_range_outlined),
                        label: Text(
                          query.from == null && query.to == null
                              ? l10n.adjustments_anyDate
                              : '${query.from?.iso8601 ?? '…'} – ${query.to?.iso8601 ?? '…'}',
                        ),
                      ),
                      if (hasFilters)
                        TextButton(
                          key: const Key('adjustments_filter_clear'),
                          onPressed: controller.clearFilters,
                          child: Text(l10n.adjustments_clearFilters),
                        ),
                    ],
                  ),
                ),
                _FilterChips<WageAdjustmentKind>(
                  prefix: 'adjustments_kind',
                  values: WageAdjustmentKind.values,
                  selected: query.kind,
                  wireName: (kind) => kind.wireName,
                  label: adjustmentKindLabel,
                  onSelected: controller.setKind,
                  bottom: 0,
                ),
                _FilterChips<WageAdjustmentStatus>(
                  prefix: 'adjustments_status',
                  values: WageAdjustmentStatus.values,
                  selected: query.status,
                  wireName: (status) => status.wireName,
                  label: adjustmentStatusLabel,
                  onSelected: controller.setStatus,
                  bottom: BkdSpacing.xxs,
                ),
                Expanded(
                  child: BkdPagedList<WageAdjustment>(
                    items: state.items,
                    hasMore: state.hasMore,
                    loadingMore: state.loadingMore,
                    loadingFirstPage: state.loadingFirstPage,
                    forbidden: state.forbidden || permissions == null || !canRead,
                    errorMessage: state.errorMessage,
                    errorSupportCode: state.failure?.correlationId,
                    footerError: state.footerErrorMessage,
                    onRefresh: controller.refresh,
                    onLoadMore: controller.loadMore,
                    onRetryLoadMore: controller.loadMore,
                    onRetryError: controller.refresh,
                    empty: BkdEmptyState(
                      title: l10n.adjustments_empty,
                      message: l10n.adjustments_emptyBody,
                      icon: Icons.receipt_long_outlined,
                    ),
                    itemBuilder: (context, adjustment) => _AdjustmentRow(
                      adjustment: adjustment,
                      workerName: workerNames[adjustment.workerId],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickWorker(BuildContext context, WidgetRef ref) async {
    final String? selectedId = ref.read(adjustmentsControllerProvider).query.workerId;
    final Worker? picked = await showWorkerPicker(context, selectedId: selectedId);
    if (picked == null || !context.mounted) return;
    ref.read(adjustmentsControllerProvider.notifier).setWorker(picked.workerId);
  }

  Future<void> _pickPeriod(BuildContext context, WidgetRef ref) async {
    final BusinessDate today = currentBusinessDate(ref.read(clockProvider).now());
    final AdjustmentsQuery query = ref.read(adjustmentsControllerProvider).query;
    final BusinessDate first = BusinessDate(2020, 1, 1);
    final BusinessDate last = BusinessDate(today.year + 1, 1, 1);
    DateTimeRange? initial;
    final BusinessDate? from = query.from;
    final BusinessDate? to = query.to;
    if (from != null && to != null) {
      final BusinessDate start = from.isBefore(first)
          ? first
          : from.isAfter(last)
          ? last
          : from;
      final BusinessDate end = to.isBefore(first)
          ? first
          : to.isAfter(last)
          ? last
          : to;
      initial = DateTimeRange(
        start: DateTime(start.year, start.month, start.day),
        end: DateTime(end.year, end.month, end.day),
      );
    }
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(first.year, first.month, first.day),
      lastDate: DateTime(last.year, last.month, last.day),
      initialDateRange: initial,
    );
    if (picked == null || !context.mounted) return;
    ref
        .read(adjustmentsControllerProvider.notifier)
        .setPeriod(
          BusinessDate(picked.start.year, picked.start.month, picked.start.day),
          BusinessDate(picked.end.year, picked.end.month, picked.end.day),
        );
  }
}

/// A horizontal row of chips with an "all" option.
final class _FilterChips<T> extends StatelessWidget {
  const _FilterChips({
    required this.prefix,
    required this.values,
    required this.selected,
    required this.wireName,
    required this.label,
    required this.onSelected,
    required this.bottom,
  });

  final String prefix;
  final List<T> values;
  final T? selected;
  final String Function(T) wireName;
  final String Function(AppLocalizations, T) label;
  final ValueChanged<T?> onSelected;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.fromLTRB(BkdSpacing.md, BkdSpacing.xxs, BkdSpacing.md, bottom),
      child: Row(
        children: <Widget>[
          ChoiceChip(
            key: Key('${prefix}_ALL'),
            label: Text(l10n.payroll_allStatuses),
            selected: selected == null,
            onSelected: (_) => onSelected(null),
          ),
          for (final value in values) ...<Widget>[
            const SizedBox(width: BkdSpacing.xxs),
            ChoiceChip(
              key: Key('${prefix}_${wireName(value)}'),
              label: Text(label(l10n, value)),
              selected: selected == value,
              onSelected: (_) => onSelected(value),
            ),
          ],
        ],
      ),
    );
  }
}

final class _AdjustmentRow extends ConsumerWidget {
  const _AdjustmentRow({required this.adjustment, this.workerName});

  final WageAdjustment adjustment;
  final String? workerName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
      child: BkdCard(
        padding: EdgeInsets.zero,
        child: BkdListTile(
          key: Key('adjustment_row_${adjustment.adjustmentId}'),
          title: workerName ?? adjustment.workerId,
          subtitle:
              '${adjustmentKindLabel(l10n, adjustment.kind)} · '
              '${adjustment.businessDate.iso8601} · '
              '${formatAmountWithCurrency(ref, adjustment.amount, adjustment.currency)}',
          trailing: BkdStatusChip(
            label: adjustmentStatusLabel(l10n, adjustment.status),
            tone: adjustmentStatusTone(adjustment.status),
          ),
          onTap: () => showAdjustmentSheet(context, adjustment: adjustment, workerName: workerName),
        ),
      ),
    );
  }
}
