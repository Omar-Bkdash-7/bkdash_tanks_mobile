import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../sales/application/invoices_controller.dart';
import '../../sales/data/exchange_rates_repository.dart';
import '../../sales/presentation/amount_text.dart';
import '../domain/payroll.dart';
import 'hr_labels.dart';

/// One payroll item with its rate, components and net in the item currency.
final class PayrollItemCard extends ConsumerWidget {
  const PayrollItemCard({
    super.key,
    required this.item,
    required this.workerName,
    this.onPay,
    this.onReceipt,
  });

  final PayrollItem item;
  final String workerName;
  final VoidCallback? onPay;
  final VoidCallback? onReceipt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final String money = formatAmountWithCurrency(ref, item.rate, item.currency);
    String amount(String raw) => formatAmountWithCurrency(ref, raw, item.currency);

    return BkdCard(
      key: Key('payroll_item_${item.itemId}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(child: Text(workerName, style: Theme.of(context).textTheme.titleSmall)),
              BkdStatusChip(
                label: payrollItemStatusLabel(l10n, item.status),
                tone: payrollItemStatusTone(item.status),
              ),
            ],
          ),
          const SizedBox(height: BkdSpacing.xs),
          BkdKeyValueRow(label: l10n.payroll_payType, value: payTypeLabel(l10n, item.payType)),
          BkdKeyValueRow(label: l10n.payroll_rate, value: money),
          BkdKeyValueRow(label: l10n.payroll_fxUsed, value: item.fxRate),
          BkdKeyValueRow(label: l10n.payroll_daysWorked, value: item.daysWorked),
          BkdKeyValueRow(label: l10n.payroll_gross, value: amount(item.grossAmount)),
          BkdKeyValueRow(label: l10n.payroll_overtime, value: amount(item.overtimeAmount)),
          BkdKeyValueRow(label: l10n.payroll_bonus, value: amount(item.bonusAmount)),
          BkdKeyValueRow(label: l10n.payroll_deduction, value: amount(item.deductionAmount)),
          BkdKeyValueRow(label: l10n.payroll_advance, value: amount(item.advanceRecovered)),
          BkdKeyValueRow(label: l10n.payroll_net, value: amount(item.netAmount), emphasized: true),
          BkdKeyValueRow(label: l10n.payroll_netBase, value: formatBaseAmount(ref, item.netBase)),
          if (item.status == PayrollItemStatus.pending && onPay != null) ...<Widget>[
            const SizedBox(height: BkdSpacing.sm),
            BkdButton(
              key: Key('payroll_pay_${item.itemId}'),
              label: l10n.payroll_pay,
              icon: Icons.payments_outlined,
              expand: true,
              onPressed: onPay,
            ),
          ],
          if (item.status == PayrollItemStatus.paid && onReceipt != null) ...<Widget>[
            const SizedBox(height: BkdSpacing.sm),
            BkdButton(
              key: Key('payroll_receipt_${item.itemId}'),
              label: l10n.payroll_receiptOpen,
              icon: Icons.receipt_long_outlined,
              variant: BkdButtonVariant.secondary,
              expand: true,
              onPressed: onReceipt,
            ),
          ],
        ],
      ),
    );
  }
}

/// Collects the base-currency rate for every currency the active workers are
/// paid in; the base currency itself is implicit (rate 1).
final class PayrollCalculateSheet extends ConsumerStatefulWidget {
  const PayrollCalculateSheet({super.key, required this.currencies, required this.baseCurrency});

  final List<String> currencies;
  final String baseCurrency;

  @override
  ConsumerState<PayrollCalculateSheet> createState() => _PayrollCalculateSheetState();
}

class _PayrollCalculateSheetState extends ConsumerState<PayrollCalculateSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final Set<String> _prefilled = <String>{};
  late final Map<String, TextEditingController> _rates = <String, TextEditingController>{
    for (final currency in widget.currencies) currency: TextEditingController(),
  };

  @override
  void dispose() {
    for (final controller in _rates.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final OfficialRates officialRates = switch (ref.watch(officialRatesProvider)) {
      AsyncData<OfficialRates>(:final value) => value,
      _ => OfficialRates.empty,
    };
    for (final currency in widget.currencies) {
      final String? official = officialRates.rateOf(currency);
      if (official != null &&
          !_prefilled.contains(currency) &&
          _rates[currency]!.text.trim().isEmpty) {
        _prefilled.add(currency);
        _rates[currency]!.text = official;
      }
    }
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
              BkdSectionHeader(title: l10n.payroll_fxTitle),
              const SizedBox(height: BkdSpacing.xs),
              Text(l10n.payroll_fxBaseNote(widget.baseCurrency)),
              const SizedBox(height: BkdSpacing.xs),
              if (widget.currencies.isEmpty)
                Text(l10n.payroll_noFx, key: const Key('payroll_no_fx'))
              else ...<Widget>[
                Text(l10n.payroll_fxBody),
                const SizedBox(height: BkdSpacing.sm),
                for (final currency in widget.currencies) ...<Widget>[
                  BkdTextField(
                    key: Key('payroll_fx_$currency'),
                    controller: _rates[currency],
                    label: l10n.payroll_fxRate(currency),
                    helperText: officialRates.rateOf(currency) == null
                        ? null
                        : l10n.invoices_officialRate(officialRates.rateOf(currency)!),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                      LengthLimitingTextInputFormatter(20),
                    ],
                    validator: _validateRate,
                  ),
                  const SizedBox(height: BkdSpacing.sm),
                ],
              ],
              const SizedBox(height: BkdSpacing.md),
              BkdButton(
                key: const Key('payroll_calculate_confirm'),
                label: l10n.payroll_calculate,
                icon: Icons.calculate_outlined,
                expand: true,
                onPressed: _submit,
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

  String? _validateRate(String? value) {
    final l10n = AppLocalizations.of(context);
    final String text = value?.trim() ?? '';
    if (!RegExp(r'^\d{1,12}(\.\d{1,6})?$').hasMatch(text) || double.tryParse(text) == 0) {
      return l10n.payroll_fxRateInvalid;
    }
    return null;
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(<String, String>{
      for (final currency in widget.currencies) currency: _rates[currency]!.text.trim(),
    });
  }
}
