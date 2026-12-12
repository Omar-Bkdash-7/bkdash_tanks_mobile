import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/routes.dart';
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
import 'payment_labels.dart';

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
        body: _ResultBody(result: result, onReopen: () => setState(() => _result = null)),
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
                Row(
                  children: <Widget>[
                    Expanded(
                      child: BkdTextField(
                        key: const Key('payment_customer_search'),
                        controller: _customerSearch,
                        label: l10n.payments_customerHint,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => _findCustomers(),
                      ),
                    ),
                    const SizedBox(width: BkdSpacing.xs),
                    BkdButton(
                      label: l10n.common_searchHint,
                      icon: Icons.search,
                      variant: BkdButtonVariant.secondary,
                      onPressed: _findCustomers,
                    ),
                  ],
                ),
                if (_searching) const LinearProgressIndicator(),
                if (_searchError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: BkdSpacing.xs),
                    child: Text(_searchError!, style: TextStyle(color: theme.colorScheme.error)),
                  ),
                if (_customer != null)
                  Padding(
                    padding: const EdgeInsets.only(top: BkdSpacing.sm),
                    child: BkdCard(child: Text('${_customer!.name} · ${_customer!.code}')),
                  ),
                for (final customer in _customers)
                  Padding(
                    padding: const EdgeInsets.only(top: BkdSpacing.xxs),
                    child: BkdCard(
                      key: Key('payment_customer_${customer.customerId}'),
                      padding: EdgeInsets.zero,
                      child: BkdListTile(
                        title: customer.name,
                        subtitle: customer.subtitle,
                        onTap: () => _selectCustomer(customer),
                      ),
                    ),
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
                _CurrencyPicker(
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
                _CurrencyPicker(
                  label: l10n.payments_settleCurrency,
                  currencies: currencies,
                  selected: settleCurrency,
                  onChanged: (value) => setState(() {
                    _settleCurrency = value;
                    _ratePrefilled = false;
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
                else ...<Widget>[
                  if (_loadingInvoices) const LinearProgressIndicator(),
                  if (_invoicesError != null)
                    Text(_invoicesError!, style: TextStyle(color: theme.colorScheme.error)),
                  if (!_loadingInvoices && _invoicesError == null && _invoices.isEmpty)
                    Text(
                      l10n.payments_noInvoices,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  for (final invoice in _invoices)
                    Padding(
                      padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
                      child: BkdCard(
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(invoice.invoiceNo, style: theme.textTheme.titleSmall),
                                  Text(
                                    '${invoice.invoiceDate.iso8601} · '
                                    '${formatAmountWithCurrency(ref, invoice.total, invoice.currency)}'
                                    ' · ${formatAmountWithCurrency(ref, invoice.paidAmount, invoice.currency)}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: 120,
                              child: BkdTextField(
                                key: Key('payment_allocation_${invoice.invoiceId}'),
                                controller: _allocationAmounts[invoice.invoiceId],
                                label: l10n.payments_amount,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                inputFormatters: <TextInputFormatter>[
                                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                                  LengthLimitingTextInputFormatter(19),
                                ],
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
                const SizedBox(height: BkdSpacing.lg),
                _Preview(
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

/// A currency picker that wraps into a segmented switch for the pair and a
/// menu for a deployment with more codes.
final class _CurrencyPicker extends StatelessWidget {
  const _CurrencyPicker({
    required this.label,
    required this.currencies,
    required this.selected,
    required this.onChanged,
  });

  final String label;
  final List<String> currencies;
  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: BkdSpacing.xxs),
        BkdSegmentedSwitch<String>(
          segments: <BkdSegment<String>>[
            for (final code in currencies) BkdSegment<String>(value: code, label: code),
          ],
          selected: selected,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

/// The tender, settlement, rate and unallocated remainder, before the write.
final class _Preview extends ConsumerWidget {
  const _Preview({
    required this.tenderCurrency,
    required this.tenderAmount,
    required this.settleCurrency,
    required this.settleAmount,
    required this.rate,
    required this.allocated,
  });

  final String tenderCurrency;
  final String tenderAmount;
  final String settleCurrency;
  final String? settleAmount;
  final String rate;
  final Money? allocated;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final Money? remaining = _remaining(ref);
    return BkdCard(
      child: Column(
        children: <Widget>[
          BkdKeyValueRow(
            label: l10n.payments_previewTender,
            value: formatAmountWithCurrency(
              ref,
              tenderAmount.isEmpty ? null : tenderAmount,
              tenderCurrency,
            ),
          ),
          BkdKeyValueRow(
            label: l10n.payments_previewSettle,
            value: formatAmountWithCurrency(ref, settleAmount, settleCurrency),
            emphasized: true,
          ),
          BkdKeyValueRow(label: l10n.payments_previewRate, value: rate.isEmpty ? '—' : rate),
          BkdKeyValueRow(
            label: l10n.payments_previewUnallocated,
            value: remaining == null ? '—' : MoneyFormatter().format(remaining),
          ),
        ],
      ),
    );
  }

  /// Settlement minus the manual allocations; null while either is unknown.
  Money? _remaining(WidgetRef ref) {
    final Money? settle = _settleMoney(ref);
    if (settle == null || allocated == null) return null;
    try {
      return settle.subtract(allocated!);
    } on MoneyException {
      return null;
    }
  }

  Money? _settleMoney(WidgetRef ref) {
    final String? raw = settleAmount;
    if (raw == null || raw.isEmpty) return null;
    final MoneyScale? scale = moneyScaleOf(ref);
    if (scale == null) return null;
    try {
      return Money.parse(raw, settleCurrency, scale);
    } on MoneyException {
      return null;
    } on FormatException {
      return null;
    }
  }
}

/// The answer of S3.1: the server's allocations and its deviation warning.
final class _ResultBody extends ConsumerWidget {
  const _ResultBody({required this.result, required this.onReopen});

  final PaymentResult result;
  final VoidCallback onReopen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final Payment payment = result.payment;
    final String? warning = result.deviationWarning;

    return ListView(
      padding: const EdgeInsets.all(BkdSpacing.md),
      children: <Widget>[
        Text(payment.receiptNo, style: theme.textTheme.headlineSmall),
        const SizedBox(height: BkdSpacing.xs),
        BkdKeyValueRow(
          label: l10n.payments_settleAmount,
          value: formatAmountWithCurrency(ref, payment.settleAmount, payment.settleCurrency),
          emphasized: true,
        ),
        BkdKeyValueRow(
          label: l10n.payments_unallocated,
          value: formatAmountWithCurrency(ref, payment.unallocated, payment.settleCurrency),
        ),
        if (warning != null) ...<Widget>[
          const SizedBox(height: BkdSpacing.sm),
          _WarningBar(message: warning),
        ],
        const SizedBox(height: BkdSpacing.lg),
        BkdSectionHeader(title: l10n.payments_allocations),
        const SizedBox(height: BkdSpacing.xs),
        if (payment.allocations.isEmpty)
          Text(
            l10n.payments_unallocated,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          )
        else
          for (final allocation in payment.allocations)
            Padding(
              padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
              child: BkdCard(
                padding: EdgeInsets.zero,
                child: BkdListTile(
                  title: allocation.invoiceNo,
                  trailing: Text(
                    formatAmountWithCurrency(ref, allocation.amount, payment.settleCurrency),
                  ),
                  onTap: () => context.push(AppRoutes.invoice(allocation.invoiceId)),
                ),
              ),
            ),
        const SizedBox(height: BkdSpacing.lg),
        BkdButton(
          key: const Key('payment_open_receipt'),
          label: l10n.payments_detailTitle,
          icon: Icons.receipt_long_outlined,
          expand: true,
          onPressed: () => context.go(AppRoutes.payment(payment.paymentId)),
        ),
        const SizedBox(height: BkdSpacing.sm),
        BkdButton(
          label: l10n.payments_new,
          variant: BkdButtonVariant.secondary,
          expand: true,
          onPressed: onReopen,
        ),
      ],
    );
  }
}

/// The server's own `X-Rate-Deviation-Warning` sentence.
final class _WarningBar extends StatelessWidget {
  const _WarningBar({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = BkdColors.of(context);
    return Container(
      padding: const EdgeInsets.all(BkdSpacing.sm),
      decoration: BoxDecoration(
        color: colors.warningContainer,
        borderRadius: BkdRadii.mdAll,
        border: Border.all(color: colors.warning.withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.warning_amber_rounded, size: 20, color: colors.onWarningContainer),
          const SizedBox(width: BkdSpacing.xs),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(color: colors.onWarningContainer),
            ),
          ),
        ],
      ),
    );
  }
}

/// The form failed its own check; the button must not look completed.
final class _InvalidPayment implements Exception {
  const _InvalidPayment();
}
