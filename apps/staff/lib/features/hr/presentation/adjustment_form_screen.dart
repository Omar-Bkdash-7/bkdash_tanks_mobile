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
import '../../finance/application/accounts_controller.dart';
import '../../finance/domain/account.dart';
import '../../permissions/application/permissions_controller.dart';
import '../../sales/application/invoices_controller.dart';
import '../../sales/application/sales_config.dart';
import '../../sales/data/exchange_rates_repository.dart';
import '../application/adjustments_controller.dart';
import '../domain/wage_adjustment.dart';
import '../domain/worker.dart';
import 'hr_form_support.dart';
import 'hr_labels.dart';
import 'worker_picker_sheet.dart';

/// The wage adjustment create form of S7.3: worker, kind, amount, fx rate,
/// date, reason, and for an advance the method and optional account.
class AdjustmentFormScreen extends ConsumerStatefulWidget {
  const AdjustmentFormScreen({super.key});

  @override
  ConsumerState<AdjustmentFormScreen> createState() => _AdjustmentFormScreenState();
}

/// A form that failed its own validators; the button must not look completed.
final class _InvalidForm implements Exception {
  const _InvalidForm();
}

class _AdjustmentFormScreenState extends ConsumerState<AdjustmentFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _fxRate = TextEditingController(text: '1');
  final TextEditingController _reason = TextEditingController();

  Worker? _worker;
  WageAdjustmentKind _kind = WageAdjustmentKind.advance;
  WagePaymentMethod _method = WagePaymentMethod.cash;
  String? _currency;
  String? _prefilledFor;
  String _accountId = '';
  late BusinessDate _date = currentBusinessDate(ref.read(clockProvider).now());

  @override
  void dispose() {
    _amount.dispose();
    _fxRate.dispose();
    _reason.dispose();
    super.dispose();
  }

  String _selectedCurrency(List<String> currencies, String baseCurrency) {
    return _currency != null && currencies.contains(_currency) ? _currency! : baseCurrency;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final bool canWrite = permissions?.can(Permission.hrWrite) ?? false;
    final SalesConfig? config = ref.watch(salesConfigProvider);
    final List<String> currencies = hrCurrencies(ref);
    final String baseCurrency = config?.baseCurrency ?? currencies.first;
    final String currency = _selectedCurrency(currencies, baseCurrency);
    final OfficialRates rates = switch (ref.watch(officialRatesProvider)) {
      AsyncData<OfficialRates>(:final value) => value,
      _ => OfficialRates.empty,
    };
    final String? officialRate = currency == baseCurrency ? null : rates.rateOf(currency);
    if (currency != baseCurrency &&
        _prefilledFor != currency &&
        officialRate != null &&
        _fxRate.text.trim().isEmpty) {
      _fxRate.text = officialRate;
      _prefilledFor = currency;
    }
    final List<FinanceAccount> accounts = switch (ref.watch(accountsProvider)) {
      AsyncData<List<FinanceAccount>>(:final value) =>
        value
            .where((account) => account.isActive && account.currency == currency)
            .toList(growable: false),
      _ => const <FinanceAccount>[],
    };
    final String accountId = accounts.any((account) => account.accountId == _accountId)
        ? _accountId
        : '';
    final Worker? worker = _worker;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.adjustments_new)),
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
                        ListTile(
                          key: const Key('adjustment_worker'),
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.adjustments_worker),
                          subtitle: Text(worker?.fullName ?? l10n.adjustments_pickWorker),
                          trailing: IconButton(
                            key: const Key('adjustment_pick_worker'),
                            tooltip: l10n.adjustments_pickWorker,
                            icon: const Icon(Icons.search),
                            onPressed: _pickWorker,
                          ),
                          onTap: _pickWorker,
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        Text(l10n.adjustments_kind, style: Theme.of(context).textTheme.titleSmall),
                        const SizedBox(height: BkdSpacing.xs),
                        Wrap(
                          spacing: BkdSpacing.xxs,
                          runSpacing: BkdSpacing.xxs,
                          children: <Widget>[
                            for (final kind in WageAdjustmentKind.values)
                              ChoiceChip(
                                key: Key('adjustment_kind_${kind.wireName}'),
                                label: Text(adjustmentKindLabel(l10n, kind)),
                                selected: _kind == kind,
                                onSelected: (_) => setState(() => _kind = kind),
                              ),
                          ],
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        Text(
                          l10n.adjustments_currency,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: BkdSpacing.xs),
                        KeyedSubtree(
                          key: const Key('adjustment_currency'),
                          child: BkdCurrencySwitch(
                            currencies: currencies,
                            selected: currency,
                            onChanged: _onCurrency,
                          ),
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdNumericField(
                          key: const Key('adjustment_amount'),
                          controller: _amount,
                          label: '${l10n.adjustments_amount} ($currency)',
                          kind: BkdNumericKind.money,
                          validator: _validateAmount,
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          key: const Key('adjustment_fx_rate'),
                          controller: _fxRate,
                          label: l10n.adjustments_fxRate,
                          helperText: officialRate == null
                              ? l10n.adjustments_fxRateHint
                              : l10n.invoices_officialRate(officialRate),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: <TextInputFormatter>[
                            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                            LengthLimitingTextInputFormatter(20),
                          ],
                          validator: _validateFx,
                        ),
                        HrDateTile(
                          label: l10n.adjustments_businessDate,
                          date: _date,
                          emptyText: _date.iso8601,
                          pickKey: const Key('adjustment_date'),
                          pickTooltip: l10n.adjustments_businessDate,
                          onPick: _pickDate,
                        ),
                        if (_kind == WageAdjustmentKind.advance) ...<Widget>[
                          const SizedBox(height: BkdSpacing.xs),
                          Text(
                            l10n.adjustments_method,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: BkdSpacing.xs),
                          Wrap(
                            spacing: BkdSpacing.xxs,
                            runSpacing: BkdSpacing.xxs,
                            children: <Widget>[
                              for (final method in WagePaymentMethod.values)
                                ChoiceChip(
                                  key: Key('adjustment_method_${method.wireName}'),
                                  label: Text(paymentMethodLabel(l10n, method)),
                                  selected: _method == method,
                                  onSelected: (_) => setState(() => _method = method),
                                ),
                            ],
                          ),
                          const SizedBox(height: BkdSpacing.xs),
                          Text(
                            l10n.adjustments_advanceOnly,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: BkdSpacing.sm),
                          if (accounts.isEmpty)
                            BkdKeyValueRow(
                              label: l10n.adjustments_account,
                              value: l10n.adjustments_noAccounts,
                            )
                          else
                            KeyedSubtree(
                              key: const Key('adjustment_account'),
                              child: DropdownButtonFormField<String>(
                                // The form field keeps its own selection state;
                                // re-key it whenever the currency or the
                                // filtered account list changes.
                                key: ValueKey<String>(
                                  'adjustment_account_${currency}_'
                                  '${accounts.map((account) => account.accountId).join(',')}_$accountId',
                                ),
                                initialValue: accountId,
                                decoration: InputDecoration(labelText: l10n.adjustments_account),
                                items: <DropdownMenuItem<String>>[
                                  DropdownMenuItem<String>(
                                    value: '',
                                    child: Text(l10n.adjustments_noAccount),
                                  ),
                                  for (final account in accounts)
                                    DropdownMenuItem<String>(
                                      value: account.accountId,
                                      child: Text('${account.label} (${account.currency})'),
                                    ),
                                ],
                                onChanged: (value) => setState(() => _accountId = value ?? ''),
                              ),
                            ),
                        ],
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          key: const Key('adjustment_reason'),
                          controller: _reason,
                          label: l10n.adjustments_reason,
                          maxLines: 3,
                          minLines: 2,
                          inputFormatters: <TextInputFormatter>[
                            LengthLimitingTextInputFormatter(2000),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: BkdSpacing.lg),
                  BkdIdempotentButton(
                    key: const Key('adjustment_save'),
                    label: l10n.adjustments_save,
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

  void _onCurrency(String next) {
    final SalesConfig? config = ref.read(salesConfigProvider);
    final String base = config?.baseCurrency ?? 'SYP';
    setState(() {
      _currency = next;
      _accountId = '';
      _prefilledFor = null;
      if (next == base) {
        _fxRate.text = '1';
        _prefilledFor = next;
      } else {
        _fxRate.clear();
      }
    });
  }

  Future<void> _pickWorker() async {
    final Worker? picked = await showWorkerPicker(context, selectedId: _worker?.workerId);
    if (picked == null || !mounted) return;
    setState(() => _worker = picked);
  }

  Future<void> _pickDate() async {
    final BusinessDate today = currentBusinessDate(ref.read(clockProvider).now());
    final BusinessDate? picked = await pickHrDate(
      context,
      initialDate: _date,
      firstDate: BusinessDate(2020, 1, 1),
      lastDate: today,
      today: today,
    );
    if (picked == null || !mounted) return;
    setState(() => _date = picked);
  }

  String? _validateAmount(String? value) {
    final l10n = AppLocalizations.of(context);
    final String text = value?.trim() ?? '';
    if (text.isEmpty) return l10n.adjustments_needAmount;
    if (!WageAdjustmentWrite.amountPattern.hasMatch(text) || double.tryParse(text) == 0) {
      return l10n.adjustments_needAmount;
    }
    return null;
  }

  String? _validateFx(String? value) {
    final l10n = AppLocalizations.of(context);
    final String text = value?.trim() ?? '';
    if (text.isEmpty) return l10n.adjustments_needFx;
    if (!WageAdjustmentWrite.fxRatePattern.hasMatch(text)) return l10n.adjustments_fxInvalid;
    if (double.tryParse(text) == 0) return l10n.adjustments_needFx;
    return null;
  }

  Future<void> _save(String idempotencyKey) async {
    final l10n = AppLocalizations.of(context);
    if (!(_formKey.currentState?.validate() ?? false)) throw const _InvalidForm();
    final Worker? worker = _worker;
    if (worker == null) {
      BkdSnackBars.error(context, l10n.adjustments_needWorker);
      throw const _InvalidForm();
    }
    final SalesConfig? config = ref.read(salesConfigProvider);
    final List<String> currencies = hrCurrenciesFrom(config);
    final String base = config?.baseCurrency ?? currencies.first;
    final String currency = _selectedCurrency(currencies, base);
    final String reason = _reason.text.trim();
    final List<FinanceAccount> accounts = switch (ref.read(accountsProvider)) {
      AsyncData<List<FinanceAccount>>(:final value) => value,
      _ => const <FinanceAccount>[],
    };
    final bool validAccount =
        _kind == WageAdjustmentKind.advance &&
        _accountId.isNotEmpty &&
        accounts.any(
          (account) =>
              account.isActive && account.currency == currency && account.accountId == _accountId,
        );
    final WageAdjustmentWrite write = WageAdjustmentWrite(
      workerId: worker.workerId,
      kind: _kind,
      amount: _amount.text.trim(),
      currency: currency,
      fxRate: _fxRate.text.trim(),
      businessDate: _date,
      method: _kind == WageAdjustmentKind.advance ? _method : null,
      accountId: validAccount ? _accountId : null,
      reason: reason.isEmpty ? null : reason,
    );
    try {
      await ref.read(wageAdjustmentWritesProvider).create(write, idempotencyKey: idempotencyKey);
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.adjustments_saved);
      context.go(AppRoutes.wageAdjustments);
    } on Object catch (failure) {
      if (!mounted) return;
      BkdSnackBars.error(context, hrFailureMessage(l10n, failure));
      rethrow;
    }
  }
}
