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
import '../application/payroll_controller.dart';
import '../domain/payroll.dart';
import 'hr_labels.dart';

/// The payroll periods list of S7.4, with a status filter and the create
/// action behind `hr:write`.
class PayrollPeriodsScreen extends ConsumerWidget {
  const PayrollPeriodsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final PagedState<PayrollPeriod, PayrollQuery> state = ref.watch(payrollControllerProvider);
    final PayrollController controller = ref.read(payrollControllerProvider.notifier);
    final bool canRead = permissions?.can(Permission.hrRead) ?? false;
    final bool canWrite = permissions?.can(Permission.hrWrite) ?? false;
    final PayrollStatus? status = state.query.status;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.payroll_title)),
      floatingActionButton: canWrite
          ? FloatingActionButton.extended(
              key: const Key('payroll_new'),
              onPressed: () => context.push(AppRoutes.payrollNew),
              icon: const Icon(Icons.add),
              label: Text(l10n.payroll_new),
            )
          : null,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: <Widget>[
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(
                    BkdSpacing.md,
                    BkdSpacing.xs,
                    BkdSpacing.md,
                    BkdSpacing.xxs,
                  ),
                  child: Row(
                    children: <Widget>[
                      ChoiceChip(
                        key: const Key('payroll_filter_ALL'),
                        label: Text(l10n.payroll_allStatuses),
                        selected: status == null,
                        onSelected: (_) => controller.setStatus(null),
                      ),
                      for (final option in PayrollStatus.values) ...<Widget>[
                        const SizedBox(width: BkdSpacing.xxs),
                        ChoiceChip(
                          key: Key('payroll_filter_${option.wireName}'),
                          label: Text(payrollStatusLabel(l10n, option)),
                          selected: status == option,
                          onSelected: (_) => controller.setStatus(option),
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: BkdPagedList<PayrollPeriod>(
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
                      title: l10n.payroll_empty,
                      message: l10n.payroll_emptyBody,
                      icon: Icons.account_balance_wallet_outlined,
                    ),
                    itemBuilder: (context, period) => _PayrollRow(period: period),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class _PayrollRow extends StatelessWidget {
  const _PayrollRow({required this.period});

  final PayrollPeriod period;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
      child: BkdCard(
        padding: EdgeInsets.zero,
        child: BkdListTile(
          key: Key('payroll_row_${period.periodId}'),
          title: period.docNo,
          subtitle: '${period.name} · ${period.startDate.iso8601} – ${period.endDate.iso8601}',
          trailing: BkdStatusChip(
            label: payrollStatusLabel(l10n, period.status),
            tone: payrollStatusTone(period.status),
          ),
          onTap: () => context.go(AppRoutes.payrollPeriod(period.periodId)),
        ),
      ),
    );
  }
}
