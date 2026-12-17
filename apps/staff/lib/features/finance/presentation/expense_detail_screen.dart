import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../sales/application/sales_config.dart';
import '../../sales/presentation/amount_text.dart';
import '../application/accounts_controller.dart';
import '../application/expenses_controller.dart';
import '../domain/account.dart';
import '../domain/expense.dart';
import 'finance_labels.dart';

/// One expense (S8.2): the recorded snapshot with its category, account,
/// amount, currency, base amount, rate, date, note and nullable extras.
class ExpenseDetailScreen extends ConsumerWidget {
  const ExpenseDetailScreen({super.key, required this.expenseId});

  final String expenseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final AsyncValue<Expense> expense = ref.watch(expenseProvider(expenseId));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.finance_expenseDetailTitle)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: switch (expense) {
              AsyncData<Expense>(:final value) => _ExpenseDetailBody(expense: value),
              AsyncError<Expense>(:final error) => Padding(
                padding: const EdgeInsets.all(BkdSpacing.lg),
                child: BkdAsyncView<Expense>(
                  state: error is ForbiddenFailure
                      ? const BkdAsyncForbidden<Expense>()
                      : BkdAsyncFailure<Expense>(
                          error is AppFailure ? error : const UnknownFailure(),
                          onRetry: () => ref.invalidate(expenseProvider(expenseId)),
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

final class _ExpenseDetailBody extends ConsumerWidget {
  const _ExpenseDetailBody({required this.expense});

  final Expense expense;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ExpenseCategory? category = switch (ref.watch(expenseCategoriesProvider)) {
      AsyncData<List<ExpenseCategory>>(:final value) =>
        value.where((item) => item.categoryId == expense.categoryId).firstOrNull,
      _ => null,
    };
    final String accountLabel =
        switch (ref.watch(accountsProvider)) {
          AsyncData<List<FinanceAccount>>(:final value) =>
            value
                .where((account) => account.accountId == expense.accountId)
                .map((account) => account.label)
                .firstOrNull,
          _ => null,
        } ??
        expense.accountId;
    final SalesConfig? config = ref.watch(salesConfigProvider);
    final List<String> currencies = salesCurrencies(ref);
    final String baseCurrency = config?.baseCurrency ?? currencies.first;
    final String categoryName = financeCategoryName(context, category, expense.categoryId);

    return ListView(
      padding: const EdgeInsets.all(BkdSpacing.md),
      children: <Widget>[
        BkdCard(
          key: Key('expense_detail_${expense.expenseId}'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(child: Text(expense.docNo, style: theme.textTheme.titleMedium)),
                  BkdStatusChip(
                    label: financeExpenseStatusLabel(l10n, expense.status),
                    tone: financeExpenseStatusTone(expense.status),
                  ),
                ],
              ),
              const SizedBox(height: BkdSpacing.sm),
              BkdKeyValueRow(
                key: const Key('expense_detail_category'),
                label: l10n.finance_expenseCategory,
                value: categoryName,
              ),
              BkdKeyValueRow(
                key: const Key('expense_detail_account'),
                label: l10n.finance_expenseAccount,
                value: accountLabel,
              ),
              BkdKeyValueRow(
                key: const Key('expense_detail_date'),
                label: l10n.finance_expenseDate,
                value: expense.expenseDate.iso8601,
              ),
              BkdKeyValueRow(
                key: const Key('expense_detail_amount'),
                label: l10n.finance_expenseAmount,
                value: formatAmountWithCurrency(ref, expense.amount, expense.currency),
                emphasized: true,
              ),
              BkdKeyValueRow(
                key: const Key('expense_detail_fx_rate'),
                label: l10n.finance_expenseFxRate,
                value: expense.fxRate,
              ),
              BkdKeyValueRow(
                key: const Key('expense_detail_amount_base'),
                label: l10n.finance_expenseAmountBase,
                value: formatAmountWithCurrency(ref, expense.amountBase, baseCurrency),
              ),
              BkdKeyValueRow(
                key: const Key('expense_detail_note'),
                label: l10n.finance_expenseNote,
                value: expense.description,
              ),
              if (expense.payee case final String payee)
                BkdKeyValueRow(
                  key: const Key('expense_detail_payee'),
                  label: l10n.finance_expensePayee,
                  value: payee,
                ),
              if (expense.reference case final String reference)
                BkdKeyValueRow(
                  key: const Key('expense_detail_reference'),
                  label: l10n.finance_expenseReference,
                  value: reference,
                ),
              if (expense.equipmentId case final String equipmentId)
                BkdKeyValueRow(
                  key: const Key('expense_detail_equipment'),
                  label: l10n.finance_expenseEquipment,
                  value: equipmentId,
                ),
              if (expense.voidedAt case final String voidedAt)
                BkdKeyValueRow(
                  key: const Key('expense_detail_voided_at'),
                  label: l10n.finance_expenseVoidedAt,
                  value: voidedAt,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
