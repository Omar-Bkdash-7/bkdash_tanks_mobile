import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../finance/application/accounts_controller.dart';
import '../../finance/domain/account.dart';
import '../../sales/application/sales_config.dart';
import '../../sales/presentation/amount_text.dart';
import '../application/payroll_controller.dart';
import '../domain/payroll.dart';
import '../domain/wage_adjustment.dart';
import 'hr_labels.dart';

/// The pay sheet of S7.5: method, optional matching account, reference, date
/// and note, then one final confirmation and one keyed payment.
class PayrollPaySheet extends ConsumerStatefulWidget {
  const PayrollPaySheet({
    super.key,
    required this.item,
    required this.period,
    required this.workerName,
  });

  final PayrollItem item;
  final PayrollPeriod period;
  final String workerName;

  @override
  ConsumerState<PayrollPaySheet> createState() => _PayrollPaySheetState();
}

/// The final confirmation was dismissed; the button returns to normal.
final class _PayCancelled implements Exception {
  const _PayCancelled();
}

class _PayrollPaySheetState extends ConsumerState<PayrollPaySheet> {
  final TextEditingController _reference = TextEditingController();
  final TextEditingController _note = TextEditingController();

  WagePaymentMethod _method = WagePaymentMethod.cash;
  String? _accountId;
  late BusinessDate _date = currentBusinessDate(ref.read(clockProvider).now());

  @override
  void dispose() {
    _reference.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final PayrollItem item = widget.item;
    final List<FinanceAccount> accounts = switch (ref.watch(accountsProvider)) {
      AsyncData<List<FinanceAccount>>(:final value) =>
        value
            .where((account) => account.isActive && account.currency == item.currency)
            .toList(growable: false),
      _ => const <FinanceAccount>[],
    };
    final String accountValue = accounts.any((account) => account.accountId == _accountId)
        ? _accountId!
        : '';

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(BkdSpacing.md),
          children: <Widget>[
            BkdSectionHeader(title: l10n.payroll_pay),
            const SizedBox(height: BkdSpacing.xs),
            BkdCard(
              child: Column(
                children: <Widget>[
                  BkdKeyValueRow(label: l10n.payroll_worker, value: widget.workerName),
                  BkdKeyValueRow(
                    label: l10n.payroll_net,
                    value: formatAmountWithCurrency(ref, item.netAmount, item.currency),
                    emphasized: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: BkdSpacing.sm),
            Text(l10n.payroll_payMethod, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: BkdSpacing.xs),
            Wrap(
              spacing: BkdSpacing.xxs,
              runSpacing: BkdSpacing.xxs,
              children: <Widget>[
                for (final method in WagePaymentMethod.values)
                  ChoiceChip(
                    key: Key('payroll_pay_method_${method.wireName}'),
                    label: Text(paymentMethodLabel(l10n, method)),
                    selected: _method == method,
                    onSelected: (_) => setState(() => _method = method),
                  ),
              ],
            ),
            const SizedBox(height: BkdSpacing.sm),
            if (accounts.isEmpty)
              BkdKeyValueRow(label: l10n.payroll_payAccount, value: l10n.payroll_payNoAccount)
            else
              DropdownButtonFormField<String>(
                key: const Key('payroll_pay_account'),
                initialValue: accountValue,
                decoration: InputDecoration(labelText: l10n.payroll_payAccount),
                items: <DropdownMenuItem<String>>[
                  DropdownMenuItem<String>(value: '', child: Text(l10n.payroll_payNoAccount)),
                  for (final account in accounts)
                    DropdownMenuItem<String>(
                      value: account.accountId,
                      child: Text('${account.label} (${account.currency})'),
                    ),
                ],
                onChanged: (value) =>
                    setState(() => _accountId = value == null || value.isEmpty ? null : value),
              ),
            const SizedBox(height: BkdSpacing.sm),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.payroll_payDate),
              subtitle: Text(_date.iso8601),
              onTap: _pickDate,
              trailing: IconButton(
                key: const Key('payroll_pay_date'),
                tooltip: l10n.payroll_payDate,
                icon: const Icon(Icons.event_outlined),
                onPressed: _pickDate,
              ),
            ),
            const SizedBox(height: BkdSpacing.sm),
            BkdTextField(
              key: const Key('payroll_pay_reference'),
              controller: _reference,
              label: l10n.payroll_payReference,
              inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(80)],
            ),
            const SizedBox(height: BkdSpacing.sm),
            BkdTextField(
              key: const Key('payroll_pay_note'),
              controller: _note,
              label: l10n.payroll_payNote,
              maxLines: 2,
              minLines: 1,
              inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(2000)],
            ),
            const SizedBox(height: BkdSpacing.lg),
            BkdIdempotentButton(
              key: const Key('payroll_pay_submit'),
              label: l10n.payroll_pay,
              icon: Icons.payments_outlined,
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
    );
  }

  Future<void> _pickDate() async {
    final DateTime localNow = ref.read(clockProvider).now().toLocal();
    final DateTime? picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(localNow.year + 1, 12, 31),
      initialDate: DateTime(_date.year, _date.month, _date.day),
    );
    if (picked == null || !mounted) return;
    setState(() => _date = currentBusinessDate(picked));
  }

  Future<void> _submit(String idempotencyKey) async {
    final l10n = AppLocalizations.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.payroll_payTitle),
        content: Text(l10n.payroll_payBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.common_actionCancel),
          ),
          TextButton(
            key: const Key('payroll_pay_confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.payroll_payConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) throw const _PayCancelled();

    final String reference = _reference.text.trim();
    final String note = _note.text.trim();
    final PayrollItemPayWrite write = PayrollItemPayWrite(
      method: _method,
      accountId: _accountId,
      reference: reference.isEmpty ? null : reference,
      businessDate: _date,
      note: note.isEmpty ? null : note,
    );
    try {
      await ref
          .read(payrollWritesProvider)
          .payItem(widget.item.itemId, write, idempotencyKey: idempotencyKey);
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.payroll_paidItem);
      Navigator.of(context).pop(write);
    } on AppFailure catch (failure) {
      if (!mounted) return;
      BkdSnackBars.error(
        context,
        ErrorMessageResolver(l10n).forFailure(failure, includeSupportCode: false),
      );
      ref.invalidate(payrollPeriodProvider(widget.item.periodId));
      final bool stale =
          failure is BusinessFailure &&
          const <String>{
            'already_paid',
            'not_approved',
            'not_found',
          }.contains(failure.businessCode);
      if (stale) Navigator.of(context).pop();
      rethrow;
    }
  }
}
