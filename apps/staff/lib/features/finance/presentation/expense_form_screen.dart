import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../../permissions/application/permissions_controller.dart';
import '../../sales/application/sales_config.dart';
import '../application/accounts_controller.dart';
import '../application/expenses_controller.dart';
import '../domain/account.dart';
import '../domain/expense.dart';
import 'finance_labels.dart';

/// The record-expense form of S8.2: account, category, amount, currency,
/// expense date and note, saved with an idempotency key.
///
/// The contract requires the currency to equal the chosen account's currency
/// (the server otherwise refuses with `currency_mismatch`), so the account
/// picker only offers active accounts in the selected currency, and the
/// category picker only offers active categories.
class ExpenseFormScreen extends ConsumerStatefulWidget {
  const ExpenseFormScreen({super.key});

  @override
  ConsumerState<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

/// A form that failed its own validators; the button must not look completed.
final class _InvalidForm implements Exception {
  const _InvalidForm();
}

class _ExpenseFormScreenState extends ConsumerState<ExpenseFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _note = TextEditingController();

  String? _currency;
  String _categoryId = '';
  String _accountId = '';
  late BusinessDate _date = currentBusinessDate(ref.read(clockProvider).now());

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  List<String> _currencies(SalesConfig? config) {
    if (config == null) return const <String>['SYP', 'USD'];
    if (config.currencies.isNotEmpty) return config.currencies;
    return <String>[
      config.baseCurrency,
      if (config.secondaryCurrency.isNotEmpty && config.secondaryCurrency != config.baseCurrency)
        config.secondaryCurrency,
    ];
  }

  String _selectedCurrency(SalesConfig? config, List<String> currencies) {
    if (_currency != null && currencies.contains(_currency)) return _currency!;
    return config?.baseCurrency ?? currencies.first;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final bool canWrite = permissions?.can(Permission.financeWrite) ?? false;
    final SalesConfig? config = ref.watch(salesConfigProvider);
    final List<String> currencies = _currencies(config);
    final String currency = _selectedCurrency(config, currencies);
    final List<ExpenseCategory> categories = switch (ref.watch(expenseCategoriesProvider)) {
      AsyncData<List<ExpenseCategory>>(:final value) =>
        value.where((category) => category.isActive).toList(growable: false),
      _ => const <ExpenseCategory>[],
    };
    final List<FinanceAccount> accounts = switch (ref.watch(accountsProvider)) {
      AsyncData<List<FinanceAccount>>(:final value) =>
        value
            .where((account) => account.isActive && account.currency == currency)
            .toList(growable: false),
      _ => const <FinanceAccount>[],
    };
    final String categoryId = categories.any((category) => category.categoryId == _categoryId)
        ? _categoryId
        : '';
    final String accountId = accounts.any((account) => account.accountId == _accountId)
        ? _accountId
        : '';

    return Scaffold(
      appBar: AppBar(title: Text(l10n.finance_expenseCreateTitle)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: ListView(
                padding: const EdgeInsets.all(BkdSpacing.md),
                children: <Widget>[
                  BkdCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        if (accounts.isEmpty)
                          BkdKeyValueRow(
                            label: l10n.finance_expenseAccount,
                            value: l10n.finance_expenseNoAccounts,
                          )
                        else
                          KeyedSubtree(
                            key: const Key('finance_expense_account'),
                            child: DropdownButtonFormField<String>(
                              // The field keeps its own selection; re-key it
                              // when the currency or eligible accounts change.
                              key: ValueKey<String>(
                                'finance_expense_account_${currency}_'
                                '${accounts.map((account) => account.accountId).join(',')}_$accountId',
                              ),
                              initialValue: accountId.isEmpty ? null : accountId,
                              isExpanded: true,
                              decoration: InputDecoration(labelText: l10n.finance_expenseAccount),
                              hint: Text(l10n.finance_expenseChooseAccount),
                              items: <DropdownMenuItem<String>>[
                                for (final account in accounts)
                                  DropdownMenuItem<String>(
                                    value: account.accountId,
                                    child: Text(
                                      '${account.label} (${account.currency})',
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                              ],
                              validator: (value) =>
                                  value == null ||
                                      !accounts.any((account) => account.accountId == value)
                                  ? l10n.finance_fieldRequired
                                  : null,
                              onChanged: (value) => setState(() => _accountId = value ?? ''),
                            ),
                          ),
                        const SizedBox(height: BkdSpacing.sm),
                        if (categories.isEmpty)
                          BkdKeyValueRow(
                            label: l10n.finance_expenseCategory,
                            value: l10n.finance_expenseNoCategories,
                          )
                        else
                          KeyedSubtree(
                            key: const Key('finance_expense_category'),
                            child: DropdownButtonFormField<String>(
                              key: ValueKey<String>(
                                'finance_expense_category_${categoryId}_'
                                '${categories.map((category) => category.categoryId).join(',')}',
                              ),
                              initialValue: categoryId.isEmpty ? null : categoryId,
                              isExpanded: true,
                              decoration: InputDecoration(labelText: l10n.finance_expenseCategory),
                              hint: Text(l10n.finance_expenseChooseCategory),
                              items: <DropdownMenuItem<String>>[
                                for (final category in categories)
                                  DropdownMenuItem<String>(
                                    value: category.categoryId,
                                    child: Text(
                                      financeCategoryName(context, category, category.categoryId),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                              ],
                              validator: (value) =>
                                  value == null ||
                                      !categories.any((category) => category.categoryId == value)
                                  ? l10n.finance_fieldRequired
                                  : null,
                              onChanged: (value) => setState(() => _categoryId = value ?? ''),
                            ),
                          ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdNumericField(
                          key: const Key('finance_expense_amount'),
                          controller: _amount,
                          label: '${l10n.finance_expenseAmount} ($currency)',
                          kind: BkdNumericKind.money,
                          validator: _validateAmount,
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        Text(l10n.finance_currency, style: Theme.of(context).textTheme.titleSmall),
                        const SizedBox(height: BkdSpacing.xs),
                        KeyedSubtree(
                          key: const Key('finance_expense_currency'),
                          child: BkdCurrencySwitch(
                            currencies: currencies,
                            selected: currency,
                            onChanged: (next) => setState(() {
                              _currency = next;
                              _accountId = '';
                            }),
                          ),
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.finance_expenseDate),
                          subtitle: Text(_date.iso8601),
                          onTap: _pickDate,
                          trailing: IconButton(
                            key: const Key('finance_expense_date'),
                            tooltip: l10n.finance_expenseDate,
                            icon: const Icon(Icons.event_outlined),
                            onPressed: _pickDate,
                          ),
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          key: const Key('finance_expense_note'),
                          controller: _note,
                          label: l10n.finance_expenseNote,
                          maxLines: 3,
                          minLines: 2,
                          inputFormatters: <TextInputFormatter>[
                            LengthLimitingTextInputFormatter(
                              ExpenseCreateWrite.descriptionMaxLength,
                            ),
                          ],
                          validator: _validateNote,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: BkdSpacing.lg),
                  BkdIdempotentButton(
                    key: const Key('finance_expense_save'),
                    label: l10n.finance_expenseSave,
                    icon: Icons.check,
                    expand: true,
                    onSubmit: canWrite ? _save : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final DateTime localNow = ref.read(clockProvider).now().toLocal();
    final DateTime? picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(localNow.year + 5, 12, 31),
      initialDate: DateTime(_date.year, _date.month, _date.day),
    );
    if (picked == null || !mounted) return;
    setState(() => _date = currentBusinessDate(picked));
  }

  String? _validateAmount(String? value) {
    final l10n = AppLocalizations.of(context);
    final String text = value?.trim() ?? '';
    if (text.isEmpty) return l10n.finance_fieldRequired;
    if (!ExpenseCreateWrite.amountPattern.hasMatch(text)) {
      return l10n.finance_fieldAmount;
    }
    return null;
  }

  String? _validateNote(String? value) {
    final l10n = AppLocalizations.of(context);
    final String text = value?.trim() ?? '';
    if (text.isEmpty) return l10n.finance_fieldRequired;
    if (text.length > ExpenseCreateWrite.descriptionMaxLength) {
      return l10n.finance_expenseNoteTooLong;
    }
    return null;
  }

  Future<void> _save(String idempotencyKey) async {
    final l10n = AppLocalizations.of(context);
    if (!(_formKey.currentState?.validate() ?? false)) throw const _InvalidForm();
    final SalesConfig? config = ref.read(salesConfigProvider);
    final List<String> currencies = _currencies(config);
    final String currency = _selectedCurrency(config, currencies);
    final List<ExpenseCategory> categories = switch (ref.read(expenseCategoriesProvider)) {
      AsyncData<List<ExpenseCategory>>(:final value) =>
        value.where((category) => category.isActive).toList(growable: false),
      _ => const <ExpenseCategory>[],
    };
    final List<FinanceAccount> accounts = switch (ref.read(accountsProvider)) {
      AsyncData<List<FinanceAccount>>(:final value) =>
        value
            .where((account) => account.isActive && account.currency == currency)
            .toList(growable: false),
      _ => const <FinanceAccount>[],
    };
    if (!categories.any((category) => category.categoryId == _categoryId)) {
      BkdSnackBars.error(context, l10n.finance_expenseNoCategories);
      throw const _InvalidForm();
    }
    if (!accounts.any((account) => account.accountId == _accountId)) {
      BkdSnackBars.error(context, l10n.finance_expenseNoAccounts);
      throw const _InvalidForm();
    }
    final ExpenseCreateWrite write = ExpenseCreateWrite(
      categoryId: _categoryId,
      accountId: _accountId,
      description: _note.text.trim(),
      amount: _amount.text.trim(),
      currency: currency,
      expenseDate: _date,
    );
    try {
      await ref.read(expenseWritesProvider).create(write, idempotencyKey: idempotencyKey);
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.finance_expenseCreated);
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.expenses);
      }
    } on Object catch (failure) {
      if (!mounted) return;
      BkdSnackBars.error(
        context,
        failure is AppFailure
            ? ErrorMessageResolver(l10n).forFailure(failure, includeSupportCode: false)
            : l10n.error_unexpected,
      );
      rethrow;
    }
  }
}
