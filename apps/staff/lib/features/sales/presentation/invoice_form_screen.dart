import 'package:bkdash_api_client/bkdash_api_client.dart' show SystemConfig;
import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/bootstrap.dart';
import '../../../app/routes.dart';
import '../../permissions/application/permissions_controller.dart';
import '../application/customers_controller.dart';
import '../application/invoices_controller.dart';
import '../application/orders_controller.dart';
import '../data/exchange_rates_repository.dart';
import '../domain/catalogue_item.dart';
import '../domain/customer.dart';
import '../domain/invoice.dart';
import '../domain/sales_order.dart';
import 'customer_labels.dart';
import 'order_form_screen.dart' show showItemPickerSheet;
import 'order_labels.dart';

/// One line the user is building.
final class _Line {
  _Line(this.item, {String quantity = '1'})
    : quantity = TextEditingController(text: quantity),
      price = TextEditingController();

  final CatalogueItem item;
  final TextEditingController quantity;

  /// Present only when the user typed a manual price.
  final TextEditingController price;

  void dispose() {
    quantity.dispose();
    price.dispose();
  }
}

/// The invoice create form (S2.5): direct, or from an order.
///
/// The server prices every line from the customer's list, so the form sends no
/// price unless the user holds `sales:override-price` and typed one. The rate is
/// prefilled from the deployment's official rate when the account may read it
/// (`finance:read`); otherwise the user types it.
class InvoiceFormScreen extends ConsumerStatefulWidget {
  const InvoiceFormScreen({super.key, this.orderId});

  /// The order this invoice is raised from, when it is not a direct sale.
  final String? orderId;

  @override
  ConsumerState<InvoiceFormScreen> createState() => _InvoiceFormScreenState();
}

class _InvoiceFormScreenState extends ConsumerState<InvoiceFormScreen> {
  final TextEditingController _customerSearch = TextEditingController();
  final TextEditingController _fxRate = TextEditingController();
  final TextEditingController _discount = TextEditingController();
  final TextEditingController _tax = TextEditingController();
  final TextEditingController _deliveryFee = TextEditingController();
  final TextEditingController _note = TextEditingController();
  final TextEditingController _priceReason = TextEditingController();

  final List<_Line> _lines = <_Line>[];

  Customer? _customer;
  List<Customer> _customers = const <Customer>[];
  bool _searching = false;
  String? _searchError;
  DeliveryMethod _delivery = DeliveryMethod.pickup;
  String? _currency;
  bool _prefilledFromOrder = false;
  bool _ratePrefilled = false;

  bool get _fromOrder => widget.orderId != null;

  @override
  void dispose() {
    for (final controller in <TextEditingController>[
      _customerSearch,
      _fxRate,
      _discount,
      _tax,
      _deliveryFee,
      _note,
      _priceReason,
    ]) {
      controller.dispose();
    }
    for (final line in _lines) {
      line.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final bool canWrite = permissions?.can(Permission.salesWrite) ?? false;
    final bool canOverridePrice = permissions?.can(Permission.salesOverridePrice) ?? false;
    final List<String> currencies = _currencies(ref);
    final String currency = _currency ?? currencies.first;

    if (_fromOrder) _prefillFromOrder();

    final OfficialRates rates = switch (ref.watch(officialRatesProvider)) {
      AsyncData<OfficialRates>(:final value) => value,
      _ => OfficialRates.empty,
    };
    final String? officialRate = rates.rateOf(currency);
    if (!_ratePrefilled && officialRate != null && _fxRate.text.isEmpty) {
      _ratePrefilled = true;
      _fxRate.text = officialRate;
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.invoices_new)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(BkdSpacing.md),
              children: <Widget>[
                if (_fromOrder)
                  BkdCard(
                    child: Text(
                      '${l10n.invoices_fromOrder}: ${widget.orderId}',
                      style: theme.textTheme.bodyMedium,
                    ),
                  )
                else ...<Widget>[
                  BkdSectionHeader(title: l10n.invoices_customer),
                  const SizedBox(height: BkdSpacing.xs),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: BkdTextField(
                          key: const Key('invoice_customer_search'),
                          controller: _customerSearch,
                          label: l10n.orders_customerHint,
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
                      child: BkdCard(
                        child: Text(
                          '${_customer!.name} · ${_customer!.code}'
                          ' · ${customerTypeLabel(l10n, _customer!.type)}',
                        ),
                      ),
                    ),
                  for (final customer in _customers)
                    Padding(
                      padding: const EdgeInsets.only(top: BkdSpacing.xxs),
                      child: BkdCard(
                        key: Key('invoice_customer_${customer.customerId}'),
                        padding: EdgeInsets.zero,
                        child: BkdListTile(
                          title: customer.name,
                          subtitle: customer.subtitle,
                          onTap: () => setState(() {
                            _customer = customer;
                            _customers = const <Customer>[];
                          }),
                        ),
                      ),
                    ),
                ],
                const SizedBox(height: BkdSpacing.lg),
                BkdSectionHeader(title: l10n.invoices_currency),
                const SizedBox(height: BkdSpacing.xs),
                BkdSegmentedSwitch<String>(
                  segments: <BkdSegment<String>>[
                    for (final code in currencies) BkdSegment<String>(value: code, label: code),
                  ],
                  selected: currency,
                  onChanged: (value) => setState(() {
                    _currency = value;
                    _ratePrefilled = false;
                  }),
                ),
                const SizedBox(height: BkdSpacing.sm),
                BkdTextField(
                  key: const Key('invoice_fx_rate'),
                  controller: _fxRate,
                  label: l10n.invoices_rate,
                  helperText: officialRate == null
                      ? l10n.invoices_rateHint
                      : l10n.invoices_officialRate(officialRate),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                    LengthLimitingTextInputFormatter(19),
                  ],
                ),
                const SizedBox(height: BkdSpacing.md),
                BkdSectionHeader(title: l10n.invoices_deliveryMethod),
                const SizedBox(height: BkdSpacing.xs),
                BkdSegmentedSwitch<DeliveryMethod>(
                  segments: <BkdSegment<DeliveryMethod>>[
                    for (final method in DeliveryMethod.values)
                      BkdSegment<DeliveryMethod>(
                        value: method,
                        label: deliveryMethodLabel(l10n, method),
                      ),
                  ],
                  selected: _delivery,
                  onChanged: (value) => setState(() => _delivery = value),
                ),
                const SizedBox(height: BkdSpacing.lg),
                BkdSectionHeader(title: l10n.invoices_lines),
                const SizedBox(height: BkdSpacing.xs),
                for (final line in _lines)
                  Padding(
                    padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
                    child: BkdCard(
                      child: Column(
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(line.item.label, style: theme.textTheme.titleSmall),
                                    Text(
                                      line.item.sku,
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(
                                width: 96,
                                child: BkdTextField(
                                  controller: line.quantity,
                                  label: l10n.orders_quantity,
                                  keyboardType: const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  inputFormatters: <TextInputFormatter>[
                                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                                    LengthLimitingTextInputFormatter(19),
                                  ],
                                ),
                              ),
                              if (!_fromOrder)
                                IconButton(
                                  icon: const Icon(Icons.close),
                                  onPressed: () => setState(() {
                                    _lines.remove(line);
                                    line.dispose();
                                  }),
                                ),
                            ],
                          ),
                          if (canOverridePrice)
                            Padding(
                              padding: const EdgeInsets.only(top: BkdSpacing.xs),
                              child: BkdTextField(
                                key: Key('invoice_price_${line.item.itemId}'),
                                controller: line.price,
                                label: l10n.invoices_manualPrice,
                                helperText: l10n.invoices_manualPriceHint,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                inputFormatters: <TextInputFormatter>[
                                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                                  LengthLimitingTextInputFormatter(19),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                if (!_fromOrder)
                  BkdButton(
                    key: const Key('invoice_add_line'),
                    label: l10n.orders_addLine,
                    icon: Icons.add,
                    variant: BkdButtonVariant.secondary,
                    onPressed: _addLine,
                  ),
                if (canOverridePrice && _hasManualPrice) ...<Widget>[
                  const SizedBox(height: BkdSpacing.sm),
                  BkdTextField(
                    key: const Key('invoice_price_reason'),
                    controller: _priceReason,
                    label: l10n.invoices_manualPriceReason,
                    maxLines: 2,
                    minLines: 1,
                    inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(4000)],
                  ),
                ],
                const SizedBox(height: BkdSpacing.lg),
                BkdSectionHeader(title: l10n.invoices_totals),
                const SizedBox(height: BkdSpacing.xs),
                BkdTextField(
                  key: const Key('invoice_discount'),
                  controller: _discount,
                  label: l10n.invoices_discount,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                    LengthLimitingTextInputFormatter(19),
                  ],
                ),
                const SizedBox(height: BkdSpacing.sm),
                BkdTextField(
                  key: const Key('invoice_tax'),
                  controller: _tax,
                  label: l10n.invoices_tax,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                    LengthLimitingTextInputFormatter(19),
                  ],
                ),
                const SizedBox(height: BkdSpacing.sm),
                BkdTextField(
                  key: const Key('invoice_delivery_fee'),
                  controller: _deliveryFee,
                  label: l10n.invoices_deliveryFee,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                    LengthLimitingTextInputFormatter(19),
                  ],
                ),
                const SizedBox(height: BkdSpacing.md),
                BkdTextField(
                  key: const Key('invoice_note'),
                  controller: _note,
                  label: l10n.invoices_note,
                  maxLines: 3,
                  minLines: 2,
                  inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(4000)],
                ),
                const SizedBox(height: BkdSpacing.lg),
                BkdIdempotentButton(
                  key: const Key('invoice_save'),
                  label: l10n.invoices_create,
                  icon: Icons.check,
                  expand: true,
                  onSubmit: canWrite
                      ? (key) => _save(key, currency: currency, canOverridePrice: canOverridePrice)
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool get _hasManualPrice => _lines.any((line) => line.price.text.trim().isNotEmpty);

  List<String> _currencies(WidgetRef ref) {
    final SystemConfig? config = switch (ref.watch(systemConfigProvider)) {
      AsyncData<SystemConfig>(:final value) => value,
      _ => null,
    };
    final List<String> currencies = config?.currencies ?? const <String>['SYP', 'USD'];
    return currencies.isEmpty ? const <String>['SYP'] : currencies;
  }

  /// Fills the form from the order once: its customer, currency, delivery and
  /// lines. The prices stay the server's job.
  void _prefillFromOrder() {
    if (_prefilledFromOrder) return;
    final AsyncValue<SalesOrder> order = ref.watch(orderProvider(widget.orderId!));
    final SalesOrder? value = switch (order) {
      AsyncData<SalesOrder>(:final value) => value,
      _ => null,
    };
    if (value == null) return;
    _prefilledFromOrder = true;
    _currency = value.currency;
    _delivery = value.deliveryMethod;
    for (final line in value.lines) {
      _lines.add(
        _Line(
          CatalogueItem(
            itemId: line.itemId,
            sku: line.itemSku,
            name: line.itemName,
            unitCode: line.unitCode,
            isActive: true,
          ),
          quantity: line.quantity.toApiString(),
        ),
      );
    }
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
        _searchError = _customers.isEmpty ? l10n.orders_noCustomer : null;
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

  Future<void> _addLine() async {
    final CatalogueItem? item = await showItemPickerSheet(context);
    if (item == null || !mounted) return;
    setState(() => _lines.add(_Line(item)));
  }

  Future<void> _save(
    String idempotencyKey, {
    required String currency,
    required bool canOverridePrice,
  }) async {
    final l10n = AppLocalizations.of(context);
    if (!_fromOrder && _customer == null) {
      BkdSnackBars.error(context, l10n.orders_noCustomer);
      throw const _InvalidInvoice();
    }
    if (_lines.isEmpty) {
      BkdSnackBars.error(context, l10n.orders_noLines);
      throw const _InvalidInvoice();
    }
    if (_hasManualPrice && _priceReason.text.trim().isEmpty) {
      BkdSnackBars.error(context, l10n.invoices_manualPriceReasonRequired);
      throw const _InvalidInvoice();
    }

    final List<InvoiceLineInput> lines = <InvoiceLineInput>[];
    for (final line in _lines) {
      final String raw = line.quantity.text.trim();
      if (!RegExp(r'^\d{1,15}(\.\d{1,3})?$').hasMatch(raw)) {
        BkdSnackBars.error(context, l10n.orders_fieldQty);
        throw const _InvalidInvoice();
      }
      final String price = line.price.text.trim();
      if (price.isNotEmpty && !RegExp(r'^\d{1,12}(\.\d{1,6})?$').hasMatch(price)) {
        BkdSnackBars.error(context, l10n.priceLists_fieldPrice);
        throw const _InvalidInvoice();
      }
      lines.add(
        InvoiceLineInput(
          itemId: line.item.itemId,
          quantity: Quantity.parse(raw),
          unitPrice: price.isEmpty || !canOverridePrice ? null : UnitPrice.parse(price, currency),
        ),
      );
    }

    try {
      final Invoice invoice = await ref
          .read(invoiceWritesProvider)
          .create(
            InvoiceDraft(
              orderId: widget.orderId,
              customerId: _fromOrder ? null : _customer?.customerId,
              currency: currency,
              fxRate: _fxRate.text.trim().isEmpty ? null : _fxRate.text.trim(),
              deliveryMethod: _delivery,
              deliveryFee: _optional(_deliveryFee),
              discountAmount: _optional(_discount),
              taxAmount: _optional(_tax),
              note: _optional(_note),
              lines: lines,
            ),
            idempotencyKey: idempotencyKey,
          );
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.invoices_created);
      context.pushReplacement(AppRoutes.invoice(invoice.invoiceId));
    } on Object catch (error) {
      if (!mounted) return;
      BkdSnackBars.error(
        context,
        error is AppFailure && error.message != null ? error.message! : l10n.error_unexpected,
      );
      rethrow;
    }
  }

  static String? _optional(TextEditingController controller) {
    final String value = controller.text.trim();
    return value.isEmpty ? null : value;
  }
}

/// The form failed its own check; the button must not look completed.
final class _InvalidInvoice implements Exception {
  const _InvalidInvoice();
}
