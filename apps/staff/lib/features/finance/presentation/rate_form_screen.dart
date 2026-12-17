import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../../permissions/application/permissions_controller.dart';
import '../../sales/application/invoices_controller.dart';
import '../../sales/application/sales_config.dart';
import '../../sales/data/exchange_rates_repository.dart';
import '../application/rates_controller.dart';
import '../domain/exchange_rate.dart';

/// The record-exchange-rate form of S8.4.
///
/// Only `rates:write` may save. The rate field is prefilled from the current
/// official rate when one exists, and the currency can only be a non-base
/// currency because the contract refuses the base currency with `base_currency`.
/// Saving asks for confirmation, because the new rate prices every new document
/// from its effective date.
class RateFormScreen extends ConsumerStatefulWidget {
  const RateFormScreen({super.key});

  @override
  ConsumerState<RateFormScreen> createState() => _RateFormScreenState();
}

/// A form that failed its own validators; the button must not look completed.
final class _InvalidForm implements Exception {
  const _InvalidForm();
}

/// The confirmation was dismissed; the button returns to normal.
final class _RateCancelled implements Exception {
  const _RateCancelled();
}

class _RateFormScreenState extends ConsumerState<RateFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _rate = TextEditingController();

  String? _currency;
  String? _prefilledFor;
  late BusinessDate _date = currentBusinessDate(ref.read(clockProvider).now());

  @override
  void dispose() {
    _rate.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final bool canWrite = permissions?.can(Permission.ratesWrite) ?? false;
    if (!canWrite) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.finance_rateCreateTitle)),
        body: const SafeArea(child: BkdForbiddenState()),
      );
    }

    final SalesConfig? config = ref.watch(salesConfigProvider);
    final String base = config?.baseCurrency ?? 'SYP';
    final List<String> configured = config == null
        ? const <String>['SYP', 'USD']
        : config.currencies.isNotEmpty
        ? config.currencies
        : <String>[
            config.baseCurrency,
            if (config.secondaryCurrency.isNotEmpty &&
                config.secondaryCurrency != config.baseCurrency)
              config.secondaryCurrency,
          ];
    final List<String> choices = <String>[];
    for (final currency in configured) {
      if (currency != base && !choices.contains(currency)) choices.add(currency);
    }
    final String currency = _currency != null && choices.contains(_currency)
        ? _currency!
        : choices.firstOrNull ?? '';
    final OfficialRates rates = switch (ref.watch(officialRatesProvider)) {
      AsyncData<OfficialRates>(:final value) => value,
      _ => OfficialRates.empty,
    };
    final String? officialRate = currency.isEmpty ? null : rates.rateOf(currency);
    if (currency.isNotEmpty &&
        _prefilledFor != currency &&
        officialRate != null &&
        _rate.text.trim().isEmpty) {
      _rate.text = officialRate;
      _prefilledFor = currency;
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.finance_rateCreateTitle)),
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
                        if (choices.isEmpty)
                          Text(
                            l10n.finance_rateNoCurrencies,
                            key: const Key('finance_rate_no_currencies'),
                          )
                        else
                          KeyedSubtree(
                            key: const Key('finance_rate_currency'),
                            child: DropdownButtonFormField<String>(
                              key: ValueKey<String>(
                                'finance_rate_currency_${currency}_${choices.join(',')}',
                              ),
                              initialValue: currency.isEmpty ? null : currency,
                              isExpanded: true,
                              decoration: InputDecoration(labelText: l10n.finance_rateCurrency),
                              items: <DropdownMenuItem<String>>[
                                for (final choice in choices)
                                  DropdownMenuItem<String>(value: choice, child: Text(choice)),
                              ],
                              validator: (value) => value == null || !choices.contains(value)
                                  ? l10n.finance_fieldRequired
                                  : null,
                              onChanged: (value) {
                                if (value == null) return;
                                setState(() {
                                  _currency = value;
                                  _prefilledFor = null;
                                  _rate.clear();
                                });
                              },
                            ),
                          ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdNumericField(
                          key: const Key('finance_rate_value'),
                          controller: _rate,
                          label: l10n.finance_rateLabel,
                          kind: BkdNumericKind.rate,
                          enabled: choices.isNotEmpty,
                          helperText: officialRate == null
                              ? l10n.finance_rateNoCurrentHint
                              : l10n.finance_rateCurrentHint(officialRate),
                          validator: _validateRate,
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton.icon(
                            key: const Key('finance_rate_effective_date'),
                            onPressed: choices.isEmpty ? null : _pickDate,
                            icon: const Icon(Icons.event_outlined),
                            label: Text('${l10n.finance_rateEffectiveDate}: ${_date.iso8601}'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: BkdSpacing.lg),
                  BkdIdempotentButton(
                    key: const Key('finance_rate_save'),
                    label: l10n.finance_rateSave,
                    icon: Icons.check,
                    expand: true,
                    onSubmit: choices.isNotEmpty ? _save : null,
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
    final BusinessDate today = currentBusinessDate(ref.read(clockProvider).now());
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(_date.year, _date.month, _date.day),
      firstDate: DateTime(2020),
      lastDate: DateTime(today.year + 1, 12, 31),
    );
    if (picked == null || !mounted) return;
    setState(() => _date = currentBusinessDate(picked));
  }

  String? _validateRate(String? value) {
    final l10n = AppLocalizations.of(context);
    final String text = value?.trim() ?? '';
    if (text.isEmpty) return l10n.finance_rateRequired;
    if (!RateWrite.ratePattern.hasMatch(text)) return l10n.finance_rateInvalid;
    try {
      if (Decimal.parse(text) <= Decimal.zero) return l10n.finance_rateInvalid;
    } on FormatException {
      return l10n.finance_rateInvalid;
    }
    return null;
  }

  Future<void> _save(String idempotencyKey) async {
    final l10n = AppLocalizations.of(context);
    if (!(_formKey.currentState?.validate() ?? false)) throw const _InvalidForm();
    final SalesConfig? config = ref.read(salesConfigProvider);
    final String base = config?.baseCurrency ?? 'SYP';
    final List<String> configured = config == null
        ? const <String>['SYP', 'USD']
        : config.currencies.isNotEmpty
        ? config.currencies
        : <String>[config.baseCurrency, config.secondaryCurrency];
    final List<String> choices = <String>[
      for (final currency in configured)
        if (currency != base && currency.isNotEmpty) currency,
    ];
    final String currency = _currency != null && choices.contains(_currency)
        ? _currency!
        : choices.firstOrNull ?? '';
    if (currency.isEmpty) {
      BkdSnackBars.error(context, l10n.finance_rateNoCurrencies);
      throw const _InvalidForm();
    }

    final String rate = _rate.text.trim();
    final BusinessDate today = currentBusinessDate(ref.read(clockProvider).now());
    final DateTime? effectiveAt = _date.iso8601 == today.iso8601
        ? null
        : DateTime(_date.year, _date.month, _date.day).toUtc();
    final RateWrite write = RateWrite(currency: currency, rate: rate, effectiveAt: effectiveAt);

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.finance_rateConfirmTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(l10n.finance_rateValue(currency, rate, base)),
            const SizedBox(height: BkdSpacing.sm),
            Text(l10n.finance_rateConfirmBody),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.common_actionCancel),
          ),
          TextButton(
            key: const Key('finance_rate_confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.finance_rateConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) throw const _RateCancelled();

    try {
      await ref.read(rateWritesProvider).create(write, idempotencyKey: idempotencyKey);
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.finance_rateCreated);
      context.go(AppRoutes.rates);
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
