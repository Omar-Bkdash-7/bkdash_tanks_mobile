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
import '../application/expenses_controller.dart';
import '../domain/account.dart';
import '../domain/expense.dart';
import 'finance_labels.dart';

/// The expense list of S8.2 with category, account, status and date filters.
///
/// Reading needs `finance:read`; recording an expense needs `finance:write`
/// and opens the form. Each amount is formatted with the shared money helper.
class ExpensesScreen extends ConsumerWidget {
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final PagedState<Expense, ExpensesQuery> state = ref.watch(expensesControllerProvider);
    final ExpensesController controller = ref.read(expensesControllerProvider.notifier);
    final bool canRead = permissions?.can(Permission.financeRead) ?? false;
    final bool canWrite = permissions?.can(Permission.financeWrite) ?? false;
    final List<ExpenseCategory> categories = switch (ref.watch(expenseCategoriesProvider)) {
      AsyncData<List<ExpenseCategory>>(:final value) => value,
      _ => const <ExpenseCategory>[],
    };
    final List<FinanceAccount> accounts = switch (ref.watch(accountsProvider)) {
      AsyncData<List<FinanceAccount>>(:final value) => value,
      _ => const <FinanceAccount>[],
    };
    final Map<String, ExpenseCategory> categoriesById = <String, ExpenseCategory>{
      for (final category in categories) category.categoryId: category,
    };
    final Map<String, FinanceAccount> accountsById = <String, FinanceAccount>{
      for (final account in accounts) account.accountId: account,
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.finance_expensesTitle)),
      floatingActionButton: canRead && canWrite
          ? FloatingActionButton.extended(
              key: const Key('finance_expense_new'),
              onPressed: () => context.push(AppRoutes.expenseNew),
              icon: const Icon(Icons.add),
              label: Text(l10n.finance_newExpense),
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
                  _ExpenseFilters(query: state.query, categories: categories, accounts: accounts),
                Expanded(
                  child: BkdPagedList<Expense>(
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
                      title: l10n.finance_expensesEmpty,
                      message: l10n.finance_expensesEmptyBody,
                      icon: Icons.receipt_long_outlined,
                    ),
                    itemBuilder: (context, expense) => _ExpenseRow(
                      expense: expense,
                      category: categoriesById[expense.categoryId],
                      account: accountsById[expense.accountId],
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

/// The filters the contract's `GET /v1/expenses` accepts: category, account,
/// status and an inclusive date range.
final class _ExpenseFilters extends ConsumerWidget {
  const _ExpenseFilters({required this.query, required this.categories, required this.accounts});

  final ExpensesQuery query;
  final List<ExpenseCategory> categories;
  final List<FinanceAccount> accounts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final ExpensesController controller = ref.read(expensesControllerProvider.notifier);
    final bool hasFilters =
        query.categoryId != null ||
        query.accountId != null ||
        query.status != null ||
        query.from != null ||
        query.to != null;
    final String selectedCategory =
        categories.any((category) => category.categoryId == query.categoryId)
        ? query.categoryId!
        : '';
    final String selectedAccount = accounts.any((account) => account.accountId == query.accountId)
        ? query.accountId!
        : '';

    return Padding(
      padding: const EdgeInsets.fromLTRB(BkdSpacing.md, BkdSpacing.xs, BkdSpacing.md, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: KeyedSubtree(
                  key: const Key('finance_expense_filter_category'),
                  child: DropdownButtonFormField<String>(
                    key: ValueKey<String>(
                      'expense_filter_category_${query.categoryId ?? ''}_'
                      '${categories.map((category) => category.categoryId).join(',')}',
                    ),
                    initialValue: selectedCategory,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: l10n.finance_expenseCategory,
                      isDense: true,
                    ),
                    isDense: true,
                    items: <DropdownMenuItem<String>>[
                      DropdownMenuItem<String>(
                        value: '',
                        child: Text(
                          l10n.finance_expenseAllCategories,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      for (final category in categories)
                        DropdownMenuItem<String>(
                          value: category.categoryId,
                          child: Text(
                            financeCategoryName(context, category, category.categoryId),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (value) =>
                        controller.setCategory(value == null || value.isEmpty ? null : value),
                  ),
                ),
              ),
              const SizedBox(width: BkdSpacing.xs),
              Expanded(
                child: KeyedSubtree(
                  key: const Key('finance_expense_filter_account'),
                  child: DropdownButtonFormField<String>(
                    key: ValueKey<String>(
                      'expense_filter_account_${query.accountId ?? ''}_'
                      '${accounts.map((account) => account.accountId).join(',')}',
                    ),
                    initialValue: selectedAccount,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: l10n.finance_expenseAccount,
                      isDense: true,
                    ),
                    isDense: true,
                    items: <DropdownMenuItem<String>>[
                      DropdownMenuItem<String>(
                        value: '',
                        child: Text(
                          l10n.finance_expenseAllAccounts,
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
                        controller.setAccount(value == null || value.isEmpty ? null : value),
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
                key: const Key('finance_expense_filter_ALL'),
                label: Text(l10n.finance_expenseAllStatuses),
                selected: query.status == null,
                onSelected: (_) => controller.setStatus(null),
              ),
              for (final status in ExpenseStatus.values)
                ChoiceChip(
                  key: Key('finance_expense_filter_${status.wireName}'),
                  label: Text(financeExpenseStatusLabel(l10n, status)),
                  selected: query.status == status,
                  onSelected: (_) => controller.setStatus(status),
                ),
              OutlinedButton.icon(
                key: const Key('finance_expense_filter_date'),
                onPressed: () => _pickPeriod(context, ref),
                icon: const Icon(Icons.date_range_outlined),
                label: Text(
                  query.from == null && query.to == null
                      ? l10n.finance_expenseAnyDate
                      : '${query.from?.iso8601 ?? '…'} – ${query.to?.iso8601 ?? '…'}',
                ),
              ),
              if (hasFilters)
                TextButton(
                  key: const Key('finance_expense_filter_clear'),
                  onPressed: controller.clearFilters,
                  child: Text(l10n.finance_expenseClearFilters),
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
        .read(expensesControllerProvider.notifier)
        .setPeriod(
          BusinessDate(picked.start.year, picked.start.month, picked.start.day),
          BusinessDate(picked.end.year, picked.end.month, picked.end.day),
        );
  }
}

final class _ExpenseRow extends ConsumerWidget {
  const _ExpenseRow({required this.expense, this.category, this.account});

  final Expense expense;
  final ExpenseCategory? category;
  final FinanceAccount? account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final String categoryName = financeCategoryName(context, category, expense.categoryId);
    final String accountName = account?.label ?? expense.accountId;
    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
      child: BkdCard(
        padding: EdgeInsets.zero,
        child: BkdListTile(
          key: Key('expense_row_${expense.expenseId}'),
          title: expense.description,
          subtitle:
              '$categoryName · $accountName · ${expense.expenseDate.iso8601} · '
              '${formatAmountWithCurrency(ref, expense.amount, expense.currency)}',
          trailing: BkdStatusChip(
            label: financeExpenseStatusLabel(l10n, expense.status),
            tone: financeExpenseStatusTone(expense.status),
          ),
          onTap: () => context.go(AppRoutes.expense(expense.expenseId)),
        ),
      ),
    );
  }
}
