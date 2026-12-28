import 'package:bkdash_api_client/bkdash_api_client.dart' show SystemConfig;
import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/bootstrap.dart';
import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../../finance/application/accounts_controller.dart';
import '../../finance/domain/account.dart';
import '../../permissions/application/permissions_controller.dart';
import '../../sales/application/official_rates.dart';
import '../../sales/domain/official_rates.dart';
import '../application/supplier_payments_controller.dart';
import '../application/suppliers_controller.dart';
import '../domain/supplier.dart';
import '../domain/supplier_payment.dart';
import 'purchase_labels.dart';
import 'supplier_payment_allocations.dart';
import 'supplier_payment_form_controller.dart';
import 'supplier_picker_sheet.dart';

/// The supplier payment form of S5.3.
///
/// Tender is what was handed over, settle is the debt it clears, and the rate
/// sits between them. Without a per-invoice amount the server settles the
/// oldest open invoice first and keeps any surplus as a credit, so the form
/// sends `allocations` only for the lines the user filled in.
class SupplierPaymentFormScreen extends ConsumerStatefulWidget {
  const SupplierPaymentFormScreen({super.key, this.supplierId, this.invoiceId});

  final String? supplierId;

  /// The invoice a link carried; it starts the one allocation line.
  final String? invoiceId;

  @override
  ConsumerState<SupplierPaymentFormScreen> createState() => _SupplierPaymentFormScreenState();
}

/// A form that failed its own validators; the button must not look completed.
final class _InvalidForm implements Exception {
  const _InvalidForm();
}

class _SupplierPaymentFormScreenState extends ConsumerState<SupplierPaymentFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final SupplierPaymentFormController _controller;

  @override
  void initState() {
    super.initState();
    _controller = SupplierPaymentFormController(
      supplierId: widget.supplierId,
      invoiceId: widget.invoiceId,
    );
    Future<void>.microtask(() async {
      if (!mounted) return;
      setState(() {
        _controller.date = BusinessDate.fromDateTime(ref.read(clockProvider).now()).asUtcInstant;
      });
      final String? supplierId = _controller.supplierId;
      if (supplierId == null) return;
      try {
        final Supplier supplier = await ref.read(supplierProvider(supplierId).future);
        if (!mounted) return;
        setState(() => _controller.supplierName = supplier.name);
      } on Object {
        // The id stays on screen; the write answers with the server's copy.
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final bool canPay = permissions?.can(Permission.procurementPay) ?? false;
    final SystemConfig? config = switch (ref.watch(systemConfigProvider)) {
      AsyncData<SystemConfig>(:final value) => value,
      _ => null,
    };
    final List<String> currencies = config == null
        ? const <String>['SYP']
        : <String>[config.baseCurrency, config.secondaryCurrency];
    final String baseCurrency = config?.baseCurrency ?? currencies.first;
    final String tender = _controller.resolveTender(currencies, baseCurrency);
    final String settle = _controller.resolveSettle(currencies, tender);
    final OfficialRates rates = officialRatesValue(ref.watch(officialRatesProvider));
    final String? officialRate = tender == baseCurrency ? '1' : rates.rateOf(tender);
    // The rate is base units per tender unit: 1 for a base tender, the current
    // official rate for a secondary one. A typed rate is never overwritten.
    _controller.syncOfficialRate(tender: tender, officialRate: officialRate);
    final List<FinanceAccount> accounts = switch (ref.watch(accountsProvider)) {
      AsyncData<List<FinanceAccount>>(:final value) => value.where((a) => a.isActive).toList(),
      _ => const <FinanceAccount>[],
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.supplierPayments_new)),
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
                        ListTile(
                          key: const Key('supplier_payment_supplier'),
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.purchase_supplier),
                          subtitle: Text(
                            _controller.supplierName ??
                                _controller.supplierId ??
                                l10n.supplierPayments_needSupplier,
                          ),
                          onTap: _pickSupplier,
                          trailing: IconButton(
                            key: const Key('supplier_payment_pick_supplier'),
                            icon: const Icon(Icons.search),
                            tooltip: l10n.purchase_supplier,
                            onPressed: _pickSupplier,
                          ),
                        ),
                        if (_controller.date case final DateTime date)
                          BkdKeyValueRow(
                            label: l10n.supplierPayments_date,
                            value: date.toIso8601String().substring(0, 10),
                          ),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton.icon(
                            key: const Key('supplier_payment_date'),
                            onPressed: _pickDate,
                            icon: const Icon(Icons.event_outlined),
                            label: Text(l10n.supplierPayments_date),
                          ),
                        ),
                        if (accounts.isEmpty)
                          BkdKeyValueRow(
                            label: l10n.supplierPayments_account,
                            value: l10n.supplierPayments_noAccount,
                          )
                        else
                          DropdownButtonFormField<String>(
                            key: const Key('supplier_payment_account'),
                            initialValue: _controller.accountId,
                            decoration: InputDecoration(labelText: l10n.supplierPayments_account),
                            items: <DropdownMenuItem<String>>[
                              for (final account in accounts)
                                DropdownMenuItem<String>(
                                  value: account.accountId,
                                  child: Text('${account.label} (${account.currency})'),
                                ),
                            ],
                            onChanged: (value) => setState(() => _controller.accountId = value),
                            validator: (value) =>
                                value == null ? l10n.supplierPayments_needAccount : null,
                          ),
                      ],
                    ),
                  ),
                  BkdSectionHeader(title: l10n.supplierPayments_method),
                  BkdSegmentedSwitch<SupplierPaymentMethod>(
                    segments: <BkdSegment<SupplierPaymentMethod>>[
                      for (final method in SupplierPaymentMethod.values)
                        BkdSegment<SupplierPaymentMethod>(
                          value: method,
                          label: supplierPaymentMethodLabel(l10n, method),
                        ),
                    ],
                    selected: _controller.method,
                    onChanged: (value) => setState(() => _controller.method = value),
                  ),
                  const SizedBox(height: BkdSpacing.md),
                  BkdSectionHeader(title: l10n.supplierPayments_tender),
                  BkdCurrencySwitch(
                    key: const Key('supplier_payment_tender_currency'),
                    currencies: currencies,
                    selected: tender,
                    onChanged: (value) => _onTenderChanged(value, baseCurrency),
                  ),
                  const SizedBox(height: BkdSpacing.sm),
                  BkdTextField(
                    key: const Key('supplier_payment_amount'),
                    controller: _controller.tenderAmount,
                    label: '${l10n.supplierPayments_tender} ($tender)',
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                      LengthLimitingTextInputFormatter(19),
                    ],
                    validator: (value) =>
                        _controller.validateAmount(l10n.supplierPayments_needAmount, value),
                  ),
                  const SizedBox(height: BkdSpacing.md),
                  BkdSectionHeader(title: l10n.supplierPayments_settle),
                  BkdCurrencySwitch(
                    key: const Key('supplier_payment_settle_currency'),
                    currencies: currencies,
                    selected: settle,
                    onChanged: (value) => setState(() => _controller.settleCurrency = value),
                  ),
                  const SizedBox(height: BkdSpacing.sm),
                  BkdTextField(
                    key: const Key('supplier_payment_settle_amount'),
                    controller: _controller.settleAmount,
                    label: '${l10n.supplierPayments_settle} ($settle)',
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                      LengthLimitingTextInputFormatter(19),
                    ],
                    validator: (value) =>
                        _controller.validateOptionalAmount(l10n.purchase_fieldCost, value),
                  ),
                  const SizedBox(height: BkdSpacing.sm),
                  BkdTextField(
                    key: const Key('supplier_payment_fx'),
                    controller: _controller.fxRate,
                    label: l10n.purchase_fxRate,
                    helperText: officialRate == null
                        ? null
                        : l10n.invoices_officialRate(officialRate),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                      LengthLimitingTextInputFormatter(20),
                    ],
                    validator: (value) => _controller.validateFx(
                      l10n.purchase_fieldFx,
                      value,
                      tender: _controller.tenderCurrency ?? baseCurrency,
                      baseCurrency: baseCurrency,
                    ),
                  ),
                  const SizedBox(height: BkdSpacing.sm),
                  BkdCard(
                    child: Column(
                      children: <Widget>[
                        BkdTextField(
                          key: const Key('supplier_payment_reference'),
                          controller: _controller.reference,
                          label: l10n.supplierPayments_reference,
                          inputFormatters: <TextInputFormatter>[
                            LengthLimitingTextInputFormatter(80),
                          ],
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          key: const Key('supplier_payment_note'),
                          controller: _controller.note,
                          label: l10n.purchase_note,
                          maxLines: 2,
                          minLines: 1,
                          inputFormatters: <TextInputFormatter>[
                            LengthLimitingTextInputFormatter(500),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SwitchListTile(
                    key: const Key('supplier_payment_allocate'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.supplierPayments_allocate),
                    subtitle: Text(l10n.supplierPayments_autoAllocate),
                    value: _controller.allocate,
                    onChanged: (value) => setState(() => _controller.allocate = value),
                  ),
                  if (_controller.allocate)
                    SupplierPaymentAllocations(
                      supplierId: _controller.supplierId,
                      controller: _controller,
                      message: l10n.supplierPayments_needAmount,
                    ),
                  const SizedBox(height: BkdSpacing.lg),
                  BkdIdempotentButton(
                    key: const Key('supplier_payment_save'),
                    label: l10n.supplierPayments_save,
                    icon: Icons.check,
                    expand: true,
                    onSubmit: canPay ? _save : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _onTenderChanged(String value, String baseCurrency) {
    final OfficialRates rates = officialRatesValue(ref.read(officialRatesProvider));
    final String? official = value == baseCurrency ? '1' : rates.rateOf(value);
    setState(() => _controller.selectTender(value, officialRate: official));
  }

  Future<void> _pickDate() async {
    final DateTime now = ref.read(clockProvider).now();
    final DateTime? picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year, now.month, now.day),
      initialDate: _controller.date ?? now,
    );
    if (picked == null || !mounted) return;
    setState(() => _controller.date = DateTime.utc(picked.year, picked.month, picked.day));
  }

  Future<void> _pickSupplier() async {
    final Supplier? picked = await showSupplierPicker(context);
    if (picked == null || !mounted) return;
    late List<TextEditingController> retired;
    setState(() => retired = _controller.selectSupplier(picked.supplierId, picked.name));
    for (final TextEditingController controller in retired) {
      controller.dispose();
    }
  }

  Future<void> _save(String idempotencyKey) async {
    final l10n = AppLocalizations.of(context);
    if (!(_formKey.currentState?.validate() ?? false)) throw const _InvalidForm();
    final String? supplierId = _controller.supplierId;
    if (supplierId == null) {
      BkdSnackBars.error(context, l10n.supplierPayments_needSupplier);
      throw const _InvalidForm();
    }
    if (_controller.hasInvalidAllocation(l10n.supplierPayments_needAmount)) {
      BkdSnackBars.error(context, l10n.supplierPayments_needAmount);
      throw const _InvalidForm();
    }

    final SystemConfig? config = switch (ref.read(systemConfigProvider)) {
      AsyncData<SystemConfig>(:final value) => value,
      _ => null,
    };
    // The form's own fallback, not a hard-coded currency: a deployment whose
    // base currency is not SYP must send what the switch shows. A value the
    // current configuration no longer offers falls back the same way build does.
    final List<String> currencies = config == null
        ? const <String>['SYP']
        : <String>[config.baseCurrency, config.secondaryCurrency];
    final String baseCurrency = config?.baseCurrency ?? currencies.first;
    final String tenderCurrency = _controller.resolveTender(currencies, baseCurrency);
    final String settleCurrency = _controller.resolveSettle(currencies, tenderCurrency);

    try {
      final SupplierPayment payment = await ref
          .read(supplierPaymentWritesProvider)
          .create(
            _controller.buildWrite(
              supplierId: supplierId,
              tenderCurrency: tenderCurrency,
              settleCurrency: settleCurrency,
            ),
            idempotencyKey: idempotencyKey,
          );
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.supplierPayments_saved);
      context.pushReplacement(AppRoutes.supplierPayment(payment.paymentId));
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
