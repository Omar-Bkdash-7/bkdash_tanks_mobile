import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../permissions/application/permissions_controller.dart';
import '../application/customers_controller.dart';
import '../application/invoices_controller.dart';
import '../application/payments_controller.dart';
import '../application/sales_config.dart';
import '../data/exchange_rates_repository.dart';
import '../data/payments_repository.dart';
import '../domain/customer.dart';
import '../domain/invoice.dart';
import '../domain/payment.dart';
import 'amount_text.dart';
import 'payment_allocation_section.dart';
import 'payment_labels.dart';
import 'payment_preview.dart';
import 'payment_result_body.dart';
import 'sales_currency_switch.dart';
import 'sales_customer_picker.dart';

/// The record-payment form of design/03 (S3.1).
///
/// The contract allocates automatically when `allocations` is absent and by
/// hand when it is present, so the form offers both and sends exactly one.
/// The preview always shows the tender, the settlement and the rate before the
/// request leaves; the answer adds the allocations and, when the gateway sent
/// one, its rate-deviation warning.
class PaymentFormScreen extends ConsumerStatefulWidget {
  const PaymentFormScreen({super.key});

  @override
  ConsumerState<PaymentFormScreen> createState() => _PaymentFormScreenState();
}

class _PaymentFormScreenState extends ConsumerState<PaymentFormScreen> {
  final TextEditingController _customerSearch = TextEditingController();
  final TextEditingController _tenderAmount = TextEditingController();
  final TextEditingController _settleAmount = TextEditingController();
  final TextEditingController _fxRate = TextEditingController();
  final TextEditingController _reference = TextEditingController();
  final TextEditingController _note = TextEditingController();
  final Map<String, TextEditingController> _allocationAmounts = <String, TextEditingController>{};

  Customer? _customer;
  List<Customer> _customers = const <Customer>[];
  bool _searching = false;
  String? _searchError;

  PaymentMethod _method = PaymentMethod.cash;
  String? _tenderCurrency;
  String? _settleCurrency;
  BusinessDate? _date;
  bool _manualAllocation = false;
  bool _ratePrefilled = false;

  List<Invoice> _invoices = const <Invoice>[];
  bool _loadingInvoices = false;
  String? _invoicesError;

  PaymentResult? _result;
  String? _formError;

  @override
  void dispose() {
    for (final controller in <TextEditingController>[
      _customerSearch,
      _tenderAmount,
      _settleAmount,
      _fxRate,
      _reference,
      _note,
    ]) {
      controller.dispose();
    }
    for (final controller in _allocationAmounts.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final bool canPay = permissions?.can(Permission.salesPay) ?? false;
    final List<String> currencies = salesCurrencies(ref);
    final String base = ref.watch(salesConfigProvider)?.baseCurrency ?? currencies.first;
    final String tenderCurrency = _tenderCurrency ?? base;
    final String settleCurrency = _settleCurrency ?? base;
    final BusinessDate date = _date ?? todayFor(ref.read(clockProvider));

    final PaymentResult? result = _result;
    if (result != null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.payments_recorded)),
        body: PaymentResultBody(result: result, onReopen: () => setState(() => _result = null)),
      );
    }

    final OfficialRates rates = switch (ref.watch(officialRatesProvider)) {
      AsyncData<OfficialRates>(:final value) => value,
      _ => OfficialRates.empty,
    };
    final String? officialRate = PaymentRules.sameCurrency(settleCurrency, base)
        ? '1'
        : rates.rateOf(settleCurrency);
    if (!_ratePrefilled && officialRate != null && _fxRate.text.isEmpty) {
      _ratePrefilled = true;
      _fxRate.text = officialRate;
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.payments_new)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(BkdSpacing.md),
              children: <Widget>[
                BkdSectionHeader(title: l10n.payments_customer),
                const SizedBox(height: BkdSpacing.xs),
                SalesCustomerPicker(
                  search: _customerSearch,
                  searchKey: const Key('payment_customer_search'),
                  resultKeyPrefix: 'payment_customer',
                  label: l10n.payments_customerHint,
                  selectedLabel: _customer == null
                      ? null
                      : '${_customer!.name} · ${_customer!.code}',
                  results: _customers,
                  searching: _searching,
                  error: _searchError,
                  onSearch: _findCustomers,
                  onSelect: _selectCustomer,
                ),
                const SizedBox(height: BkdSpacing.lg),
                BkdSectionHeader(title: l10n.payments_method),
                const SizedBox(height: BkdSpacing.xs),
                BkdSegmentedSwitch<PaymentMethod>(
                  segments: <BkdSegment<PaymentMethod>>[
                    for (final method in PaymentMethod.values)
                      BkdSegment<PaymentMethod>(
                        value: method,
                        label: paymentMethodLabel(l10n, method),
                      ),
                  ],
                  selected: _method,
                  onChanged: (value) => setState(() => _method = value),
                ),
                const SizedBox(height: BkdSpacing.sm),
                BkdButton(
                  key: const Key('payment_date'),
                  label: '${l10n.payments_date}: ${date.iso8601}',
                  icon: Icons.event_outlined,
                  variant: BkdButtonVariant.secondary,
                  onPressed: _pickDate,
                ),
                const SizedBox(height: BkdSpacing.lg),
                BkdSectionHeader(title: l10n.payments_tenderTitle),
                const SizedBox(height: BkdSpacing.xs),
                SalesCurrencySwitch(
                  key: const Key('payment_tender_currency_switch'),
                  label: l10n.payments_tenderCurrency,
                  currencies: currencies,
                  selected: tenderCurrency,
                  onChanged: (value) => setState(() => _tenderCurrency = value),
                ),
                const SizedBox(height: BkdSpacing.sm),
                BkdTextField(
                  key: const Key('payment_tender_amount'),
                  controller: _tenderAmount,
                  label: l10n.payments_tenderAmount,
                  suffixText: tenderCurrency,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                    LengthLimitingTextInputFormatter(19),
                  ],
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: BkdSpacing.md),
                BkdSectionHeader(title: l10n.payments_settleAmount),
                const SizedBox(height: BkdSpacing.xs),
                SalesCurrencySwitch(
                  key: const Key('payment_settle_currency_switch'),
                  label: l10n.payments_settleCurrency,
                  currencies: currencies,
                  selected: settleCurrency,
                  onChanged: (value) => setState(() {
                    _settleCurrency = value;
                    _ratePrefilled = false;
                    // The rate belongs to the old settlement currency; clear
                    // it so the new currency prefills its own rate.
                    _fxRate.clear();
                  }),
                ),
                const SizedBox(height: BkdSpacing.sm),
                BkdTextField(
                  key: const Key('payment_settle_amount'),
                  controller: _settleAmount,
                  label: l10n.payments_settleAmount,
                  helperText: l10n.payments_settleAmountHint,
                  suffixText: settleCurrency,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                    LengthLimitingTextInputFormatter(19),
                  ],
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: BkdSpacing.sm),
                BkdTextField(
                  key: const Key('payment_fx_rate'),
                  controller: _fxRate,
                  label: l10n.payments_rate,
                  helperText: officialRate == null
                      ? l10n.payments_rateHint
                      : l10n.invoices_officialRate(officialRate),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                    LengthLimitingTextInputFormatter(19),
                  ],
                ),
                const SizedBox(height: BkdSpacing.lg),
                BkdSectionHeader(title: l10n.payments_allocation),
                const SizedBox(height: BkdSpacing.xs),
                BkdSegmentedSwitch<bool>(
                  segments: <BkdSegment<bool>>[
                    BkdSegment<bool>(value: false, label: l10n.payments_allocationAuto),
                    BkdSegment<bool>(value: true, label: l10n.payments_allocationManual),
                  ],
                  selected: _manualAllocation,
                  onChanged: (value) {
                    setState(() => _manualAllocation = value);
                    if (value) _loadInvoices();
                  },
                ),
                const SizedBox(height: BkdSpacing.xs),
                if (!_manualAllocation)
                  Text(
                    l10n.payments_allocationAutoHint,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  )
                else
                  PaymentAllocationSection(
                    invoices: _invoices,
                    loading: _loadingInvoices,
                    error: _invoicesError,
                    amounts: _allocationAmounts,
                    onChanged: () => setState(() {}),
                  ),
                const SizedBox(height: BkdSpacing.lg),
                PaymentPreview(
                  tenderCurrency: tenderCurrency,
                  tenderAmount: _tenderAmount.text.trim(),
                  settleCurrency: settleCurrency,
                  settleAmount: _settleAmountText(settleCurrency, tenderCurrency),
                  rate: _fxRate.text.trim(),
                  allocated: _allocatedTotal(settleCurrency),
                ),
                const SizedBox(height: BkdSpacing.md),
                BkdTextField(
                  key: const Key('payment_reference'),
                  controller: _reference,
                  label: l10n.payments_reference,
                  inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(120)],
                ),
                const SizedBox(height: BkdSpacing.sm),
                BkdTextField(
                  key: const Key('payment_note'),
                  controller: _note,
                  label: l10n.payments_note,
                  maxLines: 3,
                  minLines: 2,
                  inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(4000)],
                ),
                if (_formError != null) ...<Widget>[
                  const SizedBox(height: BkdSpacing.sm),
                  Text(_formError!, style: TextStyle(color: theme.colorScheme.error)),
                ],
                const SizedBox(height: BkdSpacing.lg),
                BkdIdempotentButton(
                  key: const Key('payment_save'),
                  label: l10n.payments_record,
                  icon: Icons.payments_outlined,
                  expand: true,
                  onSubmit: canPay
                      ? (key) => _save(
                          key,
                          date: date,
                          tenderCurrency: tenderCurrency,
                          settleCurrency: settleCurrency,
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The settlement the server would post: the typed amount, or the tender
  /// amount when both codes name the same currency.
  String? _settleAmountText(String settleCurrency, String tenderCurrency) {
    final String typed = _settleAmount.text.trim();
    if (typed.isNotEmpty) return typed;
    final String tender = _tenderAmount.text.trim();
    if (tender.isEmpty) return null;
    return PaymentRules.sameCurrency(tenderCurrency, settleCurrency) ? tender : null;
  }

  /// The sum of the manual allocation fields, or null when one is not a number.
  Money? _allocatedTotal(String currency) {
    final MoneyScale? scale = moneyScaleOf(ref);
    if (scale == null) return null;
    Money total = Money.zero(currency, scale);
    try {
      for (final invoice in _invoices) {
        final String raw = _allocationAmounts[invoice.invoiceId]?.text.trim() ?? '';
        if (raw.isEmpty) continue;
        total = total.add(Money.parse(raw, currency, scale));
      }
      return total;
    } on MoneyException {
      return null;
    } on FormatException {
      return null;
    }
  }

  Future<void> _pickDate() async {
    final BusinessDate today = _date ?? todayFor(ref.read(clockProvider));
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(today.year, today.month, today.day),
      firstDate: DateTime(2000),
      lastDate: DateTime(today.year + 1, 12, 31),
    );
    if (picked == null || !mounted) return;
    setState(() => _date = currentBusinessDate(picked));
  }

  Future<void> _findCustomers() async {
    final String term = _customerSearch.text.trim();
    if (term.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _searching = true;
      _searchError = null;
    });
    try {
      final CustomerPage page = await ref
          .read(customersRepositoryProvider)
          .list(search: term, limit: 10);
      if (!mounted) return;
      setState(() {
        _searching = false;
        _customers = <Customer>[
          for (final row in page.customers)
            if (row.status != CustomerStatus.merged) row,
        ];
        _searchError = _customers.isEmpty ? l10n.payments_noCustomer : null;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _searching = false;
        _searchError = error is AppFailure && error.message != null
            ? error.message!
            : l10n.error_unexpected;
      });
    }
  }

  void _selectCustomer(Customer customer) {
    setState(() {
      _customer = customer;
      _customers = const <Customer>[];
      _invoices = const <Invoice>[];
      _clearAllocations();
    });
    if (_manualAllocation) _loadInvoices();
  }

  void _clearAllocations() {
    for (final controller in _allocationAmounts.values) {
      controller.dispose();
    }
    _allocationAmounts.clear();
  }

  /// The open invoices a manual allocation can settle: confirmed and not fully
  /// paid. The list route has one payment-status filter, so the paid rows are
  /// dropped here.
  Future<void> _loadInvoices() async {
    final Customer? customer = _customer;
    if (customer == null) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _loadingInvoices = true;
      _invoicesError = null;
    });
    try {
      final InvoicePage page = await ref
          .read(invoicesRepositoryProvider)
          .list(customerId: customer.customerId, status: InvoiceStatus.confirmed, limit: 50);
      if (!mounted) return;
      setState(() {
        _loadingInvoices = false;
        _invoices = <Invoice>[
          for (final invoice in page.invoices)
            if (invoice.paymentStatus != InvoicePaymentStatus.paid) invoice,
        ];
        for (final invoice in _invoices) {
          _allocationAmounts.putIfAbsent(invoice.invoiceId, TextEditingController.new);
        }
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _loadingInvoices = false;
        _invoicesError = error is AppFailure && error.message != null
            ? error.message!
            : l10n.error_unexpected;
      });
    }
  }

  Future<void> _save(
    String idempotencyKey, {
    required BusinessDate date,
    required String tenderCurrency,
    required String settleCurrency,
  }) async {
    final l10n = AppLocalizations.of(context);
    final Customer? customer = _customer;
    if (customer == null) {
      _fail(l10n.payments_noCustomer);
      return;
    }

    final String tender = _tenderAmount.text.trim();
    if (!PaymentRules.amount.hasMatch(tender)) {
      _fail(l10n.payments_amountInvalid);
      return;
    }

    final String typedSettle = _settleAmount.text.trim();
    if (typedSettle.isNotEmpty && !PaymentRules.amount.hasMatch(typedSettle)) {
      _fail(l10n.payments_amountInvalid);
      return;
    }
    final String rate = _fxRate.text.trim();
    if (rate.isNotEmpty && !PaymentRules.rate.hasMatch(rate)) {
      _fail(l10n.payments_rateInvalid);
      return;
    }

    List<AllocationInput>? allocations;
    if (_manualAllocation) {
      allocations = <AllocationInput>[];
      for (final invoice in _invoices) {
        final String raw = _allocationAmounts[invoice.invoiceId]?.text.trim() ?? '';
        if (raw.isEmpty) continue;
        if (!PaymentRules.amount.hasMatch(raw)) {
          _fail(l10n.payments_amountInvalid);
          return;
        }
        allocations.add(AllocationInput(invoiceId: invoice.invoiceId, amount: raw));
      }
      if (allocations.isEmpty) {
        _fail(l10n.payments_noInvoices);
        return;
      }
    }

    final PaymentDraft draft = PaymentDraft(
      customerId: customer.customerId,
      paymentDate: date,
      tenderCurrency: tenderCurrency,
      tenderAmount: tender,
      fxRate: rate.isEmpty ? null : rate,
      settleCurrency: settleCurrency,
      settleAmount: typedSettle.isEmpty ? null : typedSettle,
      method: _method,
      reference: _optional(_reference),
      note: _optional(_note),
      allocations: allocations,
    );

    try {
      final PaymentResult result = await ref
          .read(paymentWritesProvider)
          .create(draft, idempotencyKey: idempotencyKey);
      if (!mounted) return;
      setState(() {
        _result = result;
        _formError = null;
      });
      BkdSnackBars.success(context, l10n.payments_recorded);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _formError = error is AppFailure
            ? ErrorMessageResolver(l10n).forFailure(error)
            : l10n.error_unexpected;
      });
      rethrow;
    }
  }

  void _fail(String message) {
    setState(() => _formError = message);
    throw const _InvalidPayment();
  }

  static String? _optional(TextEditingController controller) {
    final String value = controller.text.trim();
    return value.isEmpty ? null : value;
  }
}

/// The form failed its own check; the button must not look completed.
final class _InvalidPayment implements Exception {
  const _InvalidPayment();
}
