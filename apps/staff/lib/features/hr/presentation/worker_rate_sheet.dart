import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../sales/application/sales_config.dart';
import '../application/workers_controller.dart';
import '../domain/worker.dart';
import 'hr_form_support.dart';

/// A rate that failed its own validators; the button must not look completed.
final class _RateInvalid implements Exception {
  const _RateInvalid();
}

/// Adds a new effective-dated rate period to a worker.
final class WorkerRateSheet extends ConsumerStatefulWidget {
  const WorkerRateSheet({super.key, required this.worker});

  final Worker worker;

  @override
  ConsumerState<WorkerRateSheet> createState() => _WorkerRateSheetState();
}

class _WorkerRateSheetState extends ConsumerState<WorkerRateSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _rate = TextEditingController();

  late BusinessDate _from = currentBusinessDate(ref.read(clockProvider).now());
  BusinessDate? _to;
  String? _currency;
  String? _error;

  @override
  void dispose() {
    _rate.dispose();
    super.dispose();
  }

  List<String> _currencies() {
    return hrCurrenciesFrom(ref.read(salesConfigProvider), include: widget.worker.payCurrency);
  }

  String _selectedCurrency(List<String> currencies) {
    return _currency != null && currencies.contains(_currency)
        ? _currency!
        : widget.worker.payCurrency;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final List<String> currencies = hrCurrencies(ref, include: widget.worker.payCurrency);
    final String selectedCurrency = _selectedCurrency(currencies);
    final String? error = _error;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(BkdSpacing.md),
            children: <Widget>[
              BkdSectionHeader(title: l10n.workers_addRate),
              const SizedBox(height: BkdSpacing.sm),
              BkdNumericField(
                key: const Key('worker_rate_value'),
                controller: _rate,
                label: l10n.workers_rate,
                kind: BkdNumericKind.money,
                validator: _validateRate,
              ),
              const SizedBox(height: BkdSpacing.sm),
              DropdownButtonFormField<String>(
                key: const Key('worker_rate_currency'),
                initialValue: selectedCurrency,
                decoration: InputDecoration(labelText: l10n.workers_rateCurrency),
                items: <DropdownMenuItem<String>>[
                  for (final currency in currencies)
                    DropdownMenuItem<String>(value: currency, child: Text(currency)),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _currency = value);
                },
              ),
              const SizedBox(height: BkdSpacing.sm),
              HrDateTile(
                label: l10n.workers_effectiveFrom,
                date: _from,
                emptyText: l10n.workers_noDate,
                pickKey: const Key('worker_rate_from'),
                onPick: () => _pickDate(from: true),
              ),
              const SizedBox(height: BkdSpacing.xs),
              HrDateTile(
                label: l10n.workers_effectiveTo,
                date: _to,
                emptyText: l10n.workers_rateOpenEnded,
                pickKey: const Key('worker_rate_to'),
                clearKey: const Key('worker_rate_to_clear'),
                onPick: () => _pickDate(from: false),
                onClear: () => setState(() => _to = null),
              ),
              if (error != null) ...<Widget>[
                const SizedBox(height: BkdSpacing.xs),
                Text(
                  error,
                  key: const Key('worker_rate_error'),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: BkdSpacing.md),
              BkdIdempotentButton(
                key: const Key('worker_rate_save'),
                label: l10n.common_actionSave,
                icon: Icons.check,
                expand: true,
                onSubmit: _submit,
              ),
              const SizedBox(height: BkdSpacing.xs),
              BkdButton(
                label: l10n.common_actionCancel,
                variant: BkdButtonVariant.secondary,
                expand: true,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate({required bool from}) async {
    final BusinessDate today = currentBusinessDate(ref.read(clockProvider).now());
    final BusinessDate? current = from ? _from : _to;
    final BusinessDate? picked = await pickHrDate(
      context,
      initialDate: current,
      firstDate: BusinessDate(1980, 1, 1),
      lastDate: BusinessDate(today.year + 5, 1, 1),
      today: today,
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (from) {
        _from = picked;
      } else {
        _to = picked;
      }
    });
  }

  String? _validateRate(String? value) {
    final l10n = AppLocalizations.of(context);
    final String text = value?.trim() ?? '';
    if (text.isEmpty) return l10n.workers_fieldRequired;
    if (!WorkerWrite.amountPattern.hasMatch(text) || double.tryParse(text) == 0) {
      return l10n.workers_rateInvalid;
    }
    return null;
  }

  Future<void> _submit(String idempotencyKey) async {
    final l10n = AppLocalizations.of(context);
    if (!(_formKey.currentState?.validate() ?? false)) throw const _RateInvalid();
    if (_to != null && _to!.iso8601.compareTo(_from.iso8601) < 0) {
      setState(() => _error = l10n.workers_rateInvalidPeriod);
      throw const _RateInvalid();
    }
    final String currency = _selectedCurrency(_currencies());
    setState(() => _error = null);
    try {
      await ref
          .read(workerWritesProvider)
          .addRate(
            widget.worker.workerId,
            WorkerRateWrite(
              rate: _rate.text.trim(),
              currency: currency,
              effectiveFrom: _from,
              effectiveTo: _to,
            ),
            idempotencyKey: idempotencyKey,
          );
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.workers_rateSaved);
      Navigator.of(context).pop();
    } on BusinessFailure catch (failure) {
      if (!mounted) return;
      final String message = switch (failure.businessCode) {
        'duplicate_period' => l10n.workers_rateOverlap,
        'invalid_period' => l10n.workers_rateInvalidPeriod,
        _ => ErrorMessageResolver(l10n).forFailure(failure, includeSupportCode: false),
      };
      setState(() => _error = message);
      rethrow;
    } on Object catch (failure) {
      if (!mounted) return;
      setState(() => _error = hrFailureMessage(l10n, failure));
      rethrow;
    }
  }
}
