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
import '../../sales/application/invoices_controller.dart';
import '../../sales/data/exchange_rates_repository.dart';
import '../../sales/presentation/amount_text.dart';
import '../application/purchase_invoices_controller.dart';
import '../application/supplier_payments_controller.dart';
import '../application/suppliers_controller.dart';
import '../domain/purchase_invoice.dart';
import '../domain/supplier.dart';
import '../domain/supplier_payment.dart';
import 'purchase_labels.dart';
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
  final TextEditingController _tenderAmount = TextEditingController();
  final TextEditingController _settleAmount = TextEditingController();
  final TextEditingController _fxRate = TextEditingController();
  final TextEditingController _reference = TextEditingController();
  final TextEditingController _note = TextEditingController();

  String? _supplierId;
  String? _supplierName;
  String? _accountId;
  SupplierPaymentMethod _method = SupplierPaymentMethod.cash;
  String? _tenderCurrency;
  String? _settleCurrency;
  String? _rateCurrency;
  DateTime? _date;

  /// The per-invoice amounts the user typed, by invoice id.
  final Map<String, TextEditingController> _allocations = <String, TextEditingController>{};
  bool _allocate = false;

  @override
  void initState() {
    super.initState();
    _supplierId = widget.supplierId;
    if (widget.invoiceId != null) {
      _allocate = true;
      _allocations[widget.invoiceId!] = TextEditingController();
    }
    Future<void>.microtask(() async {
      if (!mounted) return;
      setState(() {
        _date = BusinessDate.fromDateTime(ref.read(clockProvider).now()).asUtcInstant;
      });
      if (_supplierId == null) return;
      try {
        final Supplier supplier = await ref.read(suppliersRepositoryProvider).get(_supplierId!);
        if (!mounted) return;
        setState(() => _supplierName = supplier.name);
      } on Object {
        // The id stays on screen; the write answers with the server's copy.
      }
    });
  }

  @override
  void dispose() {
    for (final controller in <TextEditingController>[
      _tenderAmount,
      _settleAmount,
      _fxRate,
      _reference,
      _note,
      ..._allocations.values,
    ]) {
      controller.dispose();
    }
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
    final String tender = currencies.contains(_tenderCurrency) ? _tenderCurrency! : baseCurrency;
    final String settle = currencies.contains(_settleCurrency) ? _settleCurrency! : tender;
    final OfficialRates rates = switch (ref.watch(officialRatesProvider)) {
      AsyncData<OfficialRates>(:final value) => value,
      _ => OfficialRates.empty,
    };
    final String? officialRate = tender == baseCurrency ? '1' : rates.rateOf(tender);
    // The rate is base units per tender unit: 1 for a base tender, the current
    // official rate for a secondary one. A typed rate is never overwritten.
    if (_rateCurrency != tender && officialRate != null && _fxRate.text.trim().isEmpty) {
      _fxRate.text = officialRate;
      _rateCurrency = tender;
    }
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
                            _supplierName ?? _supplierId ?? l10n.supplierPayments_needSupplier,
                          ),
                          trailing: IconButton(
                            key: const Key('supplier_payment_pick_supplier'),
                            icon: const Icon(Icons.search),
                            tooltip: l10n.purchase_supplier,
                            onPressed: _pickSupplier,
                          ),
                        ),
                        if (_date case final DateTime date)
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
                            initialValue: _accountId,
                            decoration: InputDecoration(labelText: l10n.supplierPayments_account),
                            items: <DropdownMenuItem<String>>[
                              for (final account in accounts)
                                DropdownMenuItem<String>(
                                  value: account.accountId,
                                  child: Text('${account.label} (${account.currency})'),
                                ),
                            ],
                            onChanged: (value) => setState(() => _accountId = value),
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
                    selected: _method,
                    onChanged: (value) => setState(() => _method = value),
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
                    controller: _tenderAmount,
                    label: '${l10n.supplierPayments_tender} ($tender)',
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                      LengthLimitingTextInputFormatter(19),
                    ],
                    validator: (value) => _validateAmount(l10n, value),
                  ),
                  const SizedBox(height: BkdSpacing.md),
                  BkdSectionHeader(title: l10n.supplierPayments_settle),
                  BkdCurrencySwitch(
                    key: const Key('supplier_payment_settle_currency'),
                    currencies: currencies,
                    selected: settle,
                    onChanged: (value) => setState(() => _settleCurrency = value),
                  ),
                  const SizedBox(height: BkdSpacing.sm),
                  BkdTextField(
                    key: const Key('supplier_payment_settle_amount'),
                    controller: _settleAmount,
                    label: '${l10n.supplierPayments_settle} ($settle)',
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                      LengthLimitingTextInputFormatter(19),
                    ],
                    validator: (value) => _validateOptionalAmount(l10n, value),
                  ),
                  const SizedBox(height: BkdSpacing.sm),
                  BkdTextField(
                    key: const Key('supplier_payment_fx'),
                    controller: _fxRate,
                    label: l10n.purchase_fxRate,
                    helperText: officialRate == null
                        ? null
                        : l10n.invoices_officialRate(officialRate),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                      LengthLimitingTextInputFormatter(20),
                    ],
                    validator: (value) => _validateFx(
                      l10n,
                      value,
                      tender: _tenderCurrency ?? baseCurrency,
                      baseCurrency: baseCurrency,
                    ),
                  ),
                  const SizedBox(height: BkdSpacing.sm),
                  BkdCard(
                    child: Column(
                      children: <Widget>[
                        BkdTextField(
                          key: const Key('supplier_payment_reference'),
                          controller: _reference,
                          label: l10n.supplierPayments_reference,
                          inputFormatters: <TextInputFormatter>[
                            LengthLimitingTextInputFormatter(80),
                          ],
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          key: const Key('supplier_payment_note'),
                          controller: _note,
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
                    value: _allocate,
                    onChanged: (value) => setState(() => _allocate = value),
                  ),
                  if (_allocate)
                    _Allocations(
                      supplierId: _supplierId,
                      amounts: _allocations,
                      validator: (value) => _validateAllocation(l10n, value),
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
    final OfficialRates rates = switch (ref.read(officialRatesProvider)) {
      AsyncData<OfficialRates>(:final value) => value,
      _ => OfficialRates.empty,
    };
    final String? official = value == baseCurrency ? '1' : rates.rateOf(value);
    setState(() {
      _tenderCurrency = value;
      _rateCurrency = official == null ? null : value;
      _fxRate.text = official ?? '';
    });
  }

  Future<void> _pickDate() async {
    final DateTime now = ref.read(clockProvider).now();
    final DateTime? picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year, now.month, now.day),
      initialDate: _date ?? now,
    );
    if (picked == null || !mounted) return;
    setState(() => _date = DateTime.utc(picked.year, picked.month, picked.day));
  }

  Future<void> _pickSupplier() async {
    final Supplier? picked = await showSupplierPicker(context);
    if (picked == null || !mounted) return;
    if (picked.supplierId == _supplierId) {
      setState(() => _supplierName = picked.name);
      return;
    }
    final List<TextEditingController> retired = _allocations.values.toList(growable: false);
    setState(() {
      _supplierId = picked.supplierId;
      _supplierName = picked.name;
      // An allocation names one supplier's invoice, so a different supplier
      // starts with no manually typed amounts.
      _allocations.clear();
    });
    for (final controller in retired) {
      controller.dispose();
    }
  }

  String? _validateAmount(AppLocalizations l10n, String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) return l10n.supplierPayments_needAmount;
    if (!RegExp(r'^\d{1,15}(\.\d{1,2})?$').hasMatch(text)) return l10n.supplierPayments_needAmount;
    if (double.tryParse(text) == 0) return l10n.supplierPayments_needAmount;
    return null;
  }

  String? _validateOptionalAmount(AppLocalizations l10n, String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    if (!RegExp(r'^\d{1,15}(\.\d{1,2})?$').hasMatch(text)) return l10n.purchase_fieldCost;
    // The contract's settle amount, when present, must be greater than zero.
    return double.tryParse(text) == 0 ? l10n.purchase_fieldCost : null;
  }

  String? _validateFx(
    AppLocalizations l10n,
    String? value, {
    required String tender,
    required String baseCurrency,
  }) {
    final String text = value?.trim() ?? '';
    if (tender == baseCurrency) {
      // The contract pins a base tender's rate to 1, or accepts it omitted.
      if (text.isEmpty) return null;
      return text == '1' ? null : l10n.purchase_fieldFx;
    }
    if (text.isEmpty) return l10n.purchase_fieldFx;
    if (!RegExp(r'^\d{1,10}(\.\d{1,6})?$').hasMatch(text)) return l10n.purchase_fieldFx;
    return double.tryParse(text) == 0 ? l10n.purchase_fieldFx : null;
  }

  String? _validateAllocation(AppLocalizations l10n, String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    if (!RegExp(r'^\d{1,15}(\.\d{1,2})?$').hasMatch(text)) {
      return l10n.supplierPayments_needAmount;
    }
    return double.tryParse(text) == 0 ? l10n.supplierPayments_needAmount : null;
  }

  Future<void> _save(String idempotencyKey) async {
    final l10n = AppLocalizations.of(context);
    if (!(_formKey.currentState?.validate() ?? false)) throw const _InvalidForm();
    final String? supplierId = _supplierId;
    if (supplierId == null) {
      BkdSnackBars.error(context, l10n.supplierPayments_needSupplier);
      throw const _InvalidForm();
    }
    if (_allocate) {
      for (final entry in _allocations.entries) {
        if (_validateAllocation(l10n, entry.value.text) != null) {
          BkdSnackBars.error(context, l10n.supplierPayments_needAmount);
          throw const _InvalidForm();
        }
      }
    }

    // The switch is the user's intent: a saved payment sends manual allocations
    // only while it is on, even if amounts from an earlier toggle remain.
    final List<SupplierPaymentAllocationInput> allocations = _allocate
        ? <SupplierPaymentAllocationInput>[
            for (final entry in _allocations.entries)
              if (entry.value.text.trim().isNotEmpty)
                SupplierPaymentAllocationInput(
                  invoiceId: entry.key,
                  amount: entry.value.text.trim(),
                ),
          ]
        : const <SupplierPaymentAllocationInput>[];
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
    final String tenderCurrency = currencies.contains(_tenderCurrency)
        ? _tenderCurrency!
        : config?.baseCurrency ?? currencies.first;
    final String settleCurrency = currencies.contains(_settleCurrency)
        ? _settleCurrency!
        : tenderCurrency;
    final String settleAmount = _settleAmount.text.trim();
    final String fx = _fxRate.text.trim();
    final String reference = _reference.text.trim();
    final String note = _note.text.trim();

    try {
      final SupplierPayment payment = await ref
          .read(supplierPaymentWritesProvider)
          .create(
            SupplierPaymentWrite(
              supplierId: supplierId,
              paymentDate: BusinessDate.fromDateTime(_date ?? DateTime.now()),
              tenderCurrency: tenderCurrency,
              tenderAmount: _tenderAmount.text.trim(),
              settleCurrency: settleCurrency,
              settleAmount: settleAmount.isEmpty ? null : settleAmount,
              fxRate: fx.isEmpty ? null : fx,
              method: _method,
              accountId: _accountId,
              reference: reference.isEmpty ? null : reference,
              note: note.isEmpty ? null : note,
              allocations: allocations.isEmpty ? null : allocations,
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

/// The open invoices of one supplier, each with an optional amount.
final class _Allocations extends ConsumerWidget {
  const _Allocations({required this.supplierId, required this.amounts, this.validator});

  final String? supplierId;
  final Map<String, TextEditingController> amounts;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final String? supplierId = this.supplierId;
    if (supplierId == null) return const SizedBox.shrink();

    final AsyncValue<PurchaseInvoicePage> page = ref.watch(_openInvoicesProvider(supplierId));
    return switch (page) {
      AsyncData<PurchaseInvoicePage>(:final value) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final invoice in value.invoices)
            Padding(
              padding: const EdgeInsets.only(bottom: BkdSpacing.sm),
              child: BkdTextField(
                key: Key('supplier_payment_allocate_${invoice.invoiceId}'),
                controller: amounts.putIfAbsent(invoice.invoiceId, TextEditingController.new),
                label:
                    '${invoice.docNo} · '
                    '${formatAmountWithCurrency(ref, invoice.total, invoice.currency)}',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  LengthLimitingTextInputFormatter(18),
                ],
                validator: validator,
              ),
            ),
        ],
      ),
      AsyncError<PurchaseInvoicePage>() => Padding(
        padding: const EdgeInsets.all(BkdSpacing.sm),
        child: Text(l10n.error_unexpected),
      ),
      _ => const LinearProgressIndicator(),
    };
  }
}

/// The invoices of one supplier that money can still settle.
final _openInvoicesProvider = FutureProvider.autoDispose.family<PurchaseInvoicePage, String>((
  ref,
  supplierId,
) async {
  final PurchaseInvoicePage page = await ref
      .read(purchaseInvoicesRepositoryProvider)
      .list(supplierId: supplierId, limit: 20);
  return PurchaseInvoicePage(
    invoices: page.invoices
        .where(
          (invoice) =>
              invoice.status == PurchaseInvoiceStatus.confirmed &&
              invoice.paymentStatus != PurchasePaymentStatus.paid,
        )
        .toList(growable: false),
    total: page.total,
    limit: page.limit,
    offset: page.offset,
  );
});
