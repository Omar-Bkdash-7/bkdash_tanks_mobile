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
import '../../sales/presentation/amount_text.dart';
import '../application/accounts_controller.dart';
import '../domain/account.dart';
import 'finance_labels.dart';

/// The accounts and balances list of S8.1.
///
/// Reading needs `finance:read`; opening an account needs `finance:write`.
/// Every balance stays a decimal string and is formatted with the shared money
/// formatter, and the summary adds them per currency as decimals.
class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final PagedState<FinanceAccount, FinanceAccountsQuery> state = ref.watch(
      financeAccountsControllerProvider,
    );
    final FinanceAccountsController controller = ref.read(
      financeAccountsControllerProvider.notifier,
    );
    final bool canRead = permissions?.can(Permission.financeRead) ?? false;
    final bool canWrite = permissions?.can(Permission.financeWrite) ?? false;
    final bool canReports = permissions?.can(Permission.reportsRead) ?? false;
    final Map<String, String> totals = financeTotalsByCurrency(state.items);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.finance_accountsTitle),
        actions: <Widget>[
          if (canRead) ...<Widget>[
            IconButton(
              key: const Key('finance_expenses_open'),
              tooltip: l10n.finance_expensesTitle,
              icon: const Icon(Icons.receipt_long_outlined),
              onPressed: () => context.push(AppRoutes.expenses),
            ),
            IconButton(
              key: const Key('finance_transfers_open'),
              tooltip: l10n.finance_transfersTitle,
              icon: const Icon(Icons.swap_horiz),
              onPressed: () => context.push(AppRoutes.transfers),
            ),
            IconButton(
              key: const Key('finance_rates_open'),
              tooltip: l10n.finance_ratesTitle,
              icon: const Icon(Icons.currency_exchange),
              onPressed: () => context.push(AppRoutes.rates),
            ),
          ],
          // Reports are their own permission (`reports:read`): an account that
          // may read them but not accounts still needs the entry point.
          if (canReports)
            IconButton(
              key: const Key('finance_reports_open'),
              tooltip: l10n.finance_reportsTitle,
              icon: const Icon(Icons.assessment_outlined),
              onPressed: () => context.push(AppRoutes.financeReports),
            ),
        ],
      ),
      floatingActionButton: canRead && canWrite
          ? FloatingActionButton.extended(
              key: const Key('finance_account_new'),
              onPressed: () => context.push(AppRoutes.accountNew),
              icon: const Icon(Icons.add),
              label: Text(l10n.finance_newAccount),
            )
          : null,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: <Widget>[
                if (canRead && totals.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      BkdSpacing.md,
                      BkdSpacing.md,
                      BkdSpacing.md,
                      0,
                    ),
                    child: BkdCard(
                      key: const Key('finance_totals'),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            l10n.finance_balancesTitle,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: BkdSpacing.xs),
                          for (final entry in totals.entries)
                            BkdKeyValueRow(
                              label: l10n.finance_totalCurrency(entry.key),
                              value: formatAmountWithCurrency(ref, entry.value, entry.key),
                            ),
                        ],
                      ),
                    ),
                  ),
                Expanded(
                  child: BkdPagedList<FinanceAccount>(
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
                      title: l10n.finance_accountsEmpty,
                      message: l10n.finance_accountsEmptyBody,
                      icon: Icons.account_balance_wallet_outlined,
                    ),
                    itemBuilder: (context, account) => _AccountRow(account: account),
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

final class _AccountRow extends ConsumerWidget {
  const _AccountRow({required this.account});

  final FinanceAccount account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final List<String> flags = <String>[
      if (account.isDefault) l10n.finance_default,
      if (!account.isActive) l10n.finance_inactive,
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
      child: BkdCard(
        key: Key('finance_account_${account.accountId}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    '${account.code} · ${account.name}',
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                BkdStatusChip(
                  label: financeAccountTypeLabel(l10n, account.type),
                  tone: financeAccountTypeTone(account.type),
                ),
              ],
            ),
            const SizedBox(height: BkdSpacing.xs),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    <String>[account.currency, ...flags].join(' · '),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Text(
                  formatAmountWithCurrency(ref, account.balance, account.currency),
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
