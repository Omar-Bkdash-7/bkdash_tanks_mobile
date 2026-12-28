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
import '../domain/account.dart';
import 'finance_labels.dart';

/// The account create form of S8.1.
///
/// The contract opens a cashbox or bank with its code, name, currency, opening
/// balance and opening date; choosing it as the currency's default is a flag on
/// the same body.
class AccountFormScreen extends ConsumerStatefulWidget {
  const AccountFormScreen({super.key});

  @override
  ConsumerState<AccountFormScreen> createState() => _AccountFormScreenState();
}

/// A form that failed its own validators; the button must not look completed.
final class _InvalidForm implements Exception {
  const _InvalidForm();
}

class _AccountFormScreenState extends ConsumerState<AccountFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _code = TextEditingController();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _openingBalance = TextEditingController(text: '0');

  FinanceAccountType _type = FinanceAccountType.cash;
  String? _currency;
  bool _isDefault = false;
  late BusinessDate _openingDate = currentBusinessDate(ref.read(clockProvider).now());

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    _openingBalance.dispose();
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
    final String selectedCurrency = _selectedCurrency(config, currencies);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.finance_createTitle)),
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
                      children: <Widget>[
                        BkdTextField(
                          key: const Key('finance_code'),
                          controller: _code,
                          label: l10n.finance_code,
                          textCapitalization: TextCapitalization.characters,
                          inputFormatters: <TextInputFormatter>[
                            LengthLimitingTextInputFormatter(20),
                          ],
                          validator: _validateCode,
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          key: const Key('finance_name'),
                          controller: _name,
                          label: l10n.finance_name,
                          inputFormatters: <TextInputFormatter>[
                            LengthLimitingTextInputFormatter(80),
                          ],
                          validator: _validateName,
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            l10n.finance_accountType,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        const SizedBox(height: BkdSpacing.xs),
                        KeyedSubtree(
                          key: const Key('finance_account_type'),
                          child: BkdSegmentedSwitch<FinanceAccountType>(
                            segments: <BkdSegment<FinanceAccountType>>[
                              for (final type in FinanceAccountType.values)
                                BkdSegment<FinanceAccountType>(
                                  value: type,
                                  label: financeAccountTypeLabel(l10n, type),
                                ),
                            ],
                            selected: _type,
                            onChanged: (value) => setState(() => _type = value),
                          ),
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        DropdownButtonFormField<String>(
                          key: const Key('finance_currency'),
                          initialValue: selectedCurrency,
                          decoration: InputDecoration(labelText: l10n.finance_currency),
                          items: <DropdownMenuItem<String>>[
                            for (final currency in currencies)
                              DropdownMenuItem<String>(value: currency, child: Text(currency)),
                          ],
                          onChanged: (value) {
                            if (value != null) setState(() => _currency = value);
                          },
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdNumericField(
                          key: const Key('finance_opening_balance'),
                          controller: _openingBalance,
                          label: l10n.finance_openingBalance,
                          kind: BkdNumericKind.money,
                          validator: _validateAmount,
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.finance_openingDate),
                          subtitle: Text(_openingDate.iso8601),
                          onTap: _pickDate,
                          trailing: IconButton(
                            key: const Key('finance_opening_date'),
                            tooltip: l10n.finance_openingDate,
                            icon: const Icon(Icons.event_outlined),
                            onPressed: _pickDate,
                          ),
                        ),
                        SwitchListTile(
                          key: const Key('finance_is_default'),
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.finance_isDefault),
                          subtitle: Text(l10n.finance_isDefaultHint),
                          value: _isDefault,
                          onChanged: (value) => setState(() => _isDefault = value),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: BkdSpacing.lg),
                  BkdIdempotentButton(
                    key: const Key('finance_account_save'),
                    label: l10n.finance_save,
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
      initialDate: DateTime(_openingDate.year, _openingDate.month, _openingDate.day),
    );
    if (picked == null || !mounted) return;
    setState(() => _openingDate = currentBusinessDate(picked));
  }

  String? _validateCode(String? value) {
    final l10n = AppLocalizations.of(context);
    final String code = value?.trim() ?? '';
    if (code.isEmpty) return l10n.finance_fieldRequired;
    if (!FinanceAccountCreateWrite.codePattern.hasMatch(code)) return l10n.finance_fieldCode;
    return null;
  }

  String? _validateName(String? value) {
    final l10n = AppLocalizations.of(context);
    final String name = value?.trim() ?? '';
    if (name.isEmpty) return l10n.finance_fieldRequired;
    if (name.length > 80) return l10n.finance_fieldName;
    return null;
  }

  String? _validateAmount(String? value) {
    final l10n = AppLocalizations.of(context);
    final String text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    if (!FinanceAccountCreateWrite.amountPattern.hasMatch(text)) {
      return l10n.finance_fieldAmount;
    }
    return null;
  }

  Future<void> _save(String idempotencyKey) async {
    final l10n = AppLocalizations.of(context);
    if (!(_formKey.currentState?.validate() ?? false)) throw const _InvalidForm();
    final SalesConfig? config = ref.read(salesConfigProvider);
    final List<String> currencies = _currencies(config);
    final String currency = _selectedCurrency(config, currencies);
    final FinanceAccountCreateWrite write = FinanceAccountCreateWrite(
      code: _code.text.trim(),
      name: _name.text.trim(),
      type: _type,
      currency: currency,
      openingBalance: _openingBalance.text.trim(),
      openingDate: _openingDate,
      isDefault: _isDefault,
    );
    try {
      await ref.read(financeAccountWritesProvider).create(write, idempotencyKey: idempotencyKey);
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.finance_created);
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.finance);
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
