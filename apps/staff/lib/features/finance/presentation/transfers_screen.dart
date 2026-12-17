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
import '../application/accounts_controller.dart';
import '../application/transfers_controller.dart';
import '../domain/account.dart';
import '../domain/transfer.dart';
import 'finance_labels.dart';

/// The transfer list of S8.3 with from-account, to-account, status and date
/// filters.
///
/// Reading needs `finance:read`; recording a transfer needs `finance:write`
/// and opens the form. Each amount is formatted with the shared money helper.
class TransfersScreen extends ConsumerWidget {
  const TransfersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final PagedState<AccountTransfer, TransfersQuery> state = ref.watch(
      transfersControllerProvider,
    );
    final TransfersController controller = ref.read(transfersControllerProvider.notifier);
    final bool canRead = permissions?.can(Permission.financeRead) ?? false;
    final bool canWrite = permissions?.can(Permission.financeWrite) ?? false;
    final List<FinanceAccount> accounts = switch (ref.watch(accountsProvider)) {
      AsyncData<List<FinanceAccount>>(:final value) => value,
      _ => const <FinanceAccount>[],
    };
    final Map<String, FinanceAccount> accountsById = <String, FinanceAccount>{
      for (final account in accounts) account.accountId: account,
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.finance_transfersTitle)),
      floatingActionButton: canRead && canWrite
          ? FloatingActionButton.extended(
              key: const Key('finance_transfer_new'),
              onPressed: () => context.push(AppRoutes.transferNew),
              icon: const Icon(Icons.add),
              label: Text(l10n.finance_newTransfer),
            )
          : null,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: <Widget>[
                if (canRead && !state.forbidden)
                  _TransferFilters(query: state.query, accounts: accounts),
                Expanded(
                  child: BkdPagedList<AccountTransfer>(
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
                      title: l10n.finance_transfersEmpty,
                      message: l10n.finance_transfersEmptyBody,
                      icon: Icons.swap_horiz,
                    ),
                    itemBuilder: (context, transfer) => _TransferRow(
                      transfer: transfer,
                      fromAccount: accountsById[transfer.fromAccountId],
                      toAccount: accountsById[transfer.toAccountId],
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
}

/// The filters the contract's `GET /v1/transfers` accepts: either account,
/// status and an inclusive date range.
final class _TransferFilters extends ConsumerWidget {
  const _TransferFilters({required this.query, required this.accounts});

  final TransfersQuery query;
  final List<FinanceAccount> accounts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final TransfersController controller = ref.read(transfersControllerProvider.notifier);
    final bool hasFilters =
        query.fromAccountId != null ||
        query.toAccountId != null ||
        query.status != null ||
        query.from != null ||
        query.to != null;
    final String selectedFrom = accounts.any((account) => account.accountId == query.fromAccountId)
        ? query.fromAccountId!
        : '';
    final String selectedTo = accounts.any((account) => account.accountId == query.toAccountId)
        ? query.toAccountId!
        : '';
    final String accountKey = accounts.map((account) => account.accountId).join(',');

    return Padding(
      padding: const EdgeInsets.fromLTRB(BkdSpacing.md, BkdSpacing.xs, BkdSpacing.md, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: KeyedSubtree(
                  key: const Key('finance_transfer_filter_from_account'),
                  child: DropdownButtonFormField<String>(
                    key: ValueKey<String>(
                      'transfer_filter_from_${query.fromAccountId ?? ''}_$accountKey',
                    ),
                    initialValue: selectedFrom,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: l10n.finance_transferFromAccount,
                      isDense: true,
                    ),
                    isDense: true,
                    items: <DropdownMenuItem<String>>[
                      DropdownMenuItem<String>(
                        value: '',
                        child: Text(
                          l10n.finance_transferAllAccounts,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      for (final account in accounts)
                        DropdownMenuItem<String>(
                          value: account.accountId,
                          child: Text(account.label, overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: (value) =>
                        controller.setFromAccount(value == null || value.isEmpty ? null : value),
                  ),
                ),
              ),
              const SizedBox(width: BkdSpacing.xs),
              Expanded(
                child: KeyedSubtree(
                  key: const Key('finance_transfer_filter_to_account'),
                  child: DropdownButtonFormField<String>(
                    key: ValueKey<String>(
                      'transfer_filter_to_${query.toAccountId ?? ''}_$accountKey',
                    ),
                    initialValue: selectedTo,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: l10n.finance_transferToAccount,
                      isDense: true,
                    ),
                    isDense: true,
                    items: <DropdownMenuItem<String>>[
                      DropdownMenuItem<String>(
                        value: '',
                        child: Text(
                          l10n.finance_transferAllAccounts,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      for (final account in accounts)
                        DropdownMenuItem<String>(
                          value: account.accountId,
                          child: Text(account.label, overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: (value) =>
                        controller.setToAccount(value == null || value.isEmpty ? null : value),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: BkdSpacing.xs),
          Wrap(
            spacing: BkdSpacing.xs,
            runSpacing: BkdSpacing.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              ChoiceChip(
                key: const Key('finance_transfer_filter_ALL'),
                label: Text(l10n.finance_transferAllStatuses),
                selected: query.status == null,
                onSelected: (_) => controller.setStatus(null),
              ),
              for (final status in TransferStatus.values)
                ChoiceChip(
                  key: Key('finance_transfer_filter_${status.wireName}'),
                  label: Text(financeTransferStatusLabel(l10n, status)),
                  selected: query.status == status,
                  onSelected: (_) => controller.setStatus(status),
                ),
              OutlinedButton.icon(
                key: const Key('finance_transfer_filter_date'),
                onPressed: () => _pickPeriod(context, ref),
                icon: const Icon(Icons.date_range_outlined),
                label: Text(
                  query.from == null && query.to == null
                      ? l10n.finance_transferAnyDate
                      : '${query.from?.iso8601 ?? '…'} – ${query.to?.iso8601 ?? '…'}',
                ),
              ),
              if (hasFilters)
                TextButton(
                  key: const Key('finance_transfer_filter_clear'),
                  onPressed: controller.clearFilters,
                  child: Text(l10n.finance_transferClearFilters),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _pickPeriod(BuildContext context, WidgetRef ref) async {
    final BusinessDate today = currentBusinessDate(ref.read(clockProvider).now());
    final BusinessDate first = BusinessDate(2020, 1, 1);
    final BusinessDate last = BusinessDate(today.year + 1, 12, 31);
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
        .read(transfersControllerProvider.notifier)
        .setPeriod(
          BusinessDate(picked.start.year, picked.start.month, picked.start.day),
          BusinessDate(picked.end.year, picked.end.month, picked.end.day),
        );
  }
}

final class _TransferRow extends ConsumerWidget {
  const _TransferRow({required this.transfer, this.fromAccount, this.toAccount});

  final AccountTransfer transfer;
  final FinanceAccount? fromAccount;
  final FinanceAccount? toAccount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final String fromName = fromAccount?.label ?? transfer.fromAccountId;
    final String toName = toAccount?.label ?? transfer.toAccountId;
    final String fromAmount = formatAmountWithCurrency(
      ref,
      transfer.fromAmount,
      transfer.fromCurrency,
    );
    final String toAmount = formatAmountWithCurrency(ref, transfer.toAmount, transfer.toCurrency);
    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
      child: BkdCard(
        padding: EdgeInsets.zero,
        child: BkdListTile(
          key: Key('transfer_row_${transfer.transferId}'),
          title: transfer.docNo,
          subtitle:
              '$fromName → $toName · ${transfer.transferDate.iso8601}\n'
              '$fromAmount → $toAmount',
          trailing: BkdStatusChip(
            label: financeTransferStatusLabel(l10n, transfer.status),
            tone: financeTransferStatusTone(transfer.status),
          ),
          onTap: () => context.go(AppRoutes.transfer(transfer.transferId)),
        ),
      ),
    );
  }
}
