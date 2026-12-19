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
import '../application/price_lists_controller.dart';
import '../application/sales_config.dart';
import '../data/cash_sale_preferences.dart';
import '../data/exchange_rates_repository.dart';
import '../data/payments_repository.dart';
import '../domain/cash_sale.dart';
import '../domain/catalogue_item.dart';
import '../domain/customer.dart';
import '../domain/payment.dart';
import '../domain/price_list.dart';
import 'amount_text.dart';
import 'cash_sale_draft_line.dart';
import 'cash_sale_items_section.dart';
import 'cash_sale_result_body.dart';
import 'cash_sale_totals_section.dart';
import 'sales_customer_picker.dart';

/// The counter flow of design/03 (S3.3): scan/search → quantities → dual total
/// → tender → change → confirm → receipt.
///
/// The screen is built for speed: one search field that adds on tap, a walk-in
/// customer preselected, the last tender currency remembered, haptic feedback
/// on every add, and no dialog between the first item and the final button. The
/// server prices the lines from the customer's list; the screen reads the same
/// list only to show the total and the change before the write.
class CashSaleScreen extends ConsumerStatefulWidget {
  const CashSaleScreen({super.key});

  @override
  ConsumerState<CashSaleScreen> createState() => _CashSaleScreenState();
}

class _CashSaleScreenState extends ConsumerState<CashSaleScreen> {
  final TextEditingController _customerSearch = TextEditingController();
  final TextEditingController _itemSearch = TextEditingController();
  final TextEditingController _tenderAmount = TextEditingController();

  final List<CashSaleDraftLine> _lines = <CashSaleDraftLine>[];

  Customer? _customer;
  List<Customer> _customers = const <Customer>[];
  bool _searchingCustomers = false;
  String? _customerError;

  List<CatalogueItem> _items = const <CatalogueItem>[];
  bool _searchingItems = false;
  String? _itemError;

  PriceListDetail? _prices;
  String? _pricesError;

  String? _currency;
  String? _tenderCurrency;
  bool _tenderCurrencyTouched = false;
  String? _formError;

  CashSaleResult? _result;
  Money? _change;
  Money? _received;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(_loadDefaults);
  }

  @override
  void dispose() {
    _customerSearch.dispose();
    _itemSearch.dispose();
    _tenderAmount.dispose();
    for (final line in _lines) {
      line.dispose();
    }
    super.dispose();
  }

  /// The walk-in customer and the last tender currency, so the first item can
  /// be scanned without a setup step.
  Future<void> _loadDefaults() async {
    final String? last = await ref.read(cashSalePreferencesProvider).lastCurrency();
    if (mounted && last != null) {
      setState(() => _tenderCurrency = last);
    }
    try {
      final CustomerPage page = await ref
          .read(customersRepositoryProvider)
          .list(type: CustomerType.walkIn, status: CustomerStatus.active, limit: 1);
      if (!mounted || page.customers.isEmpty) return;
      setState(() => _customer = page.customers.first);
      await _loadPrices();
    } on Object {
      // A walk-in lookup is a convenience; the clerk can still search.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final bool canSell =
        (permissions?.can(Permission.salesPay) ?? false) &&
        (permissions?.can(Permission.salesWrite) ?? false);
    final List<String> currencies = salesCurrencies(ref);
    final String base = ref.watch(salesConfigProvider)?.baseCurrency ?? currencies.first;
    final String currency = _currency ?? base;
    final String tenderCurrency = _tenderCurrency ?? currency;

    final CashSaleResult? result = _result;
    if (result != null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.cashSale_posted)),
        body: CashSaleResultBody(
          result: result,
          change: _change,
          received: _received,
          onNewSale: () => setState(() {
            _result = null;
            _change = null;
            _received = null;
            _tenderAmount.clear();
            for (final line in _lines) {
              line.dispose();
            }
            _lines.clear();
          }),
        ),
      );
    }

    final OfficialRates rates = switch (ref.watch(officialRatesProvider)) {
      AsyncData<OfficialRates>(:final value) => value,
      _ => OfficialRates.empty,
    };
    final String? saleRate = PaymentRules.sameCurrency(currency, base)
        ? '1'
        : rates.rateOf(currency);
    final Money? total = _total(currency);
    final Money? change = _changeFor(total, tenderCurrency, currency);
    final bool showRate = saleRate != null && !PaymentRules.sameCurrency(currency, base);
    final String totalText = total == null
        ? '—'
        : formatAmountWithCurrency(ref, total.toApiString(), currency);
    final String baseTotalText = total == null || saleRate == null
        ? '—'
        : formatBaseAmount(ref, _baseOf(total, saleRate, base));
    final String changeText = change == null
        ? '—'
        : formatAmountWithCurrency(ref, change.toApiString(), tenderCurrency);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.cashSale_title)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(BkdSpacing.md),
              children: <Widget>[
                SalesCustomerPicker(
                  search: _customerSearch,
                  searchKey: const Key('cash_sale_customer_search'),
                  resultKeyPrefix: 'cash_sale_customer',
                  label: l10n.cashSale_customer,
                  hint: l10n.payments_customerHint,
                  selectedLabel: _customer == null
                      ? null
                      : '${_customer!.name} · ${_customer!.code}',
                  results: _customers,
                  searching: _searchingCustomers,
                  error: _customerError,
                  onSearch: _findCustomers,
                  onSelect: _selectCustomer,
                ),
                const SizedBox(height: BkdSpacing.md),
                CashSaleItemsSection(
                  search: _itemSearch,
                  searching: _searchingItems,
                  error: _itemError,
                  results: _items,
                  onSearch: _findItems,
                  onAdd: _addItem,
                  lines: _lines,
                  amountOf: (line) => _lineAmount(line, currency),
                  onQuantityChanged: () => setState(() {}),
                  onRemove: (line) => setState(() {
                    _lines.remove(line);
                    line.dispose();
                  }),
                ),
                const SizedBox(height: BkdSpacing.md),
                CashSaleTotalsSection(
                  currencies: currencies,
                  currency: currency,
                  onCurrencyChanged: (value) => setState(() {
                    _currency = value;
                    if (!_tenderCurrencyTouched) _tenderCurrency = value;
                  }),
                  saleRate: showRate ? saleRate : null,
                  totalText: totalText,
                  baseTotalText: baseTotalText,
                  tenderCurrency: tenderCurrency,
                  onTenderCurrencyChanged: (value) => setState(() {
                    _tenderCurrency = value;
                    _tenderCurrencyTouched = true;
                  }),
                  tender: _tenderAmount,
                  onTenderChanged: () => setState(() {}),
                  changeText: changeText,
                ),
                if (_formError != null) ...<Widget>[
                  const SizedBox(height: BkdSpacing.sm),
                  Text(_formError!, style: TextStyle(color: theme.colorScheme.error)),
                ],
                const SizedBox(height: BkdSpacing.lg),
                BkdIdempotentButton(
                  key: const Key('cash_sale_confirm'),
                  label: l10n.cashSale_confirm,
                  icon: Icons.point_of_sale_outlined,
                  expand: true,
                  onSubmit: canSell
                      ? (key) => _post(
                          key,
                          currency: currency,
                          tenderCurrency: tenderCurrency,
                          saleRate: saleRate,
                          total: total,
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

  /// The price of one line from the customer's list, or null when the list has
  /// no tier for this item in the sale currency.
  UnitPrice? _priceOf(CashSaleDraftLine line, String currency) {
    final PriceListDetail? prices = _prices;
    if (prices == null) return null;
    final Quantity? quantity = _quantityOf(line);
    if (quantity == null) return null;
    return prices.priceAt(line.item.itemId, currency, quantity)?.unitPrice;
  }

  Quantity? _quantityOf(CashSaleDraftLine line) {
    final String raw = line.quantity.text.trim();
    if (!RegExp(r'^\d{1,15}(\.\d{1,3})?$').hasMatch(raw)) return null;
    try {
      return Quantity.parse(raw);
    } on FormatException {
      return null;
    }
  }

  String _lineAmount(CashSaleDraftLine line, String currency) {
    final MoneyScale? scale = moneyScaleOf(ref);
    final Quantity? quantity = _quantityOf(line);
    final UnitPrice? price = _priceOf(line, currency);
    if (scale == null || quantity == null || price == null) return '—';
    return formatAmountWithCurrency(ref, lineTotal(quantity, price, scale).toApiString(), currency);
  }

  /// The sum of the priced lines; null while any line has no price.
  Money? _total(String currency) {
    final MoneyScale? scale = moneyScaleOf(ref);
    if (scale == null || _lines.isEmpty) return null;
    Money total = Money.zero(currency, scale);
    for (final line in _lines) {
      final Quantity? quantity = _quantityOf(line);
      final UnitPrice? price = _priceOf(line, currency);
      if (quantity == null || price == null) return null;
      total = total.add(lineTotal(quantity, price, scale));
    }
    return total;
  }

  String _baseOf(Money total, String rate, String base) {
    final MoneyScale? scale = moneyScaleOf(ref);
    if (scale == null) return total.toApiString();
    try {
      return toBase(total, Rate.parse(rate), base, scale).toApiString();
    } on MoneyException {
      return total.toApiString();
    } on FormatException {
      return total.toApiString();
    }
  }

  /// Change is only exact inside one currency; a cross-currency tender shows
  /// the amount received and leaves the change to the server's receipt.
  Money? _changeFor(Money? total, String tenderCurrency, String currency) {
    if (total == null || !PaymentRules.sameCurrency(tenderCurrency, currency)) return null;
    final MoneyScale? scale = moneyScaleOf(ref);
    final String raw = _tenderAmount.text.trim();
    if (scale == null || !PaymentRules.amount.hasMatch(raw)) return null;
    try {
      return Money.parse(raw, tenderCurrency, scale).subtract(total);
    } on MoneyException {
      return null;
    }
  }

  Future<void> _findCustomers() async {
    final String term = _customerSearch.text.trim();
    if (term.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _searchingCustomers = true;
      _customerError = null;
    });
    try {
      final CustomerPage page = await ref
          .read(customersRepositoryProvider)
          .list(search: term, limit: 10);
      if (!mounted) return;
      setState(() {
        _searchingCustomers = false;
        _customers = <Customer>[
          for (final row in page.customers)
            if (row.status != CustomerStatus.merged) row,
        ];
        _customerError = _customers.isEmpty ? l10n.payments_noCustomer : null;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _searchingCustomers = false;
        _customerError = error is AppFailure && error.message != null
            ? error.message!
            : l10n.error_unexpected;
      });
    }
  }

  void _selectCustomer(Customer customer) {
    setState(() {
      _customer = customer;
      _customers = const <Customer>[];
    });
    _loadPrices();
  }

  /// Reads the customer's price list once, so every line total and the change
  /// use the same prices the server will.
  Future<void> _loadPrices() async {
    final l10n = AppLocalizations.of(context);
    final String? priceListId = _customer?.priceListId;
    if (priceListId == null) {
      setState(() {
        _prices = null;
        _pricesError = null;
      });
      return;
    }
    try {
      final PriceListDetail detail = await ref.read(priceListsRepositoryProvider).get(priceListId);
      if (!mounted) return;
      setState(() {
        _prices = detail;
        _pricesError = null;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _prices = null;
        _pricesError = error is AppFailure && error.message != null
            ? error.message!
            : l10n.error_unexpected;
      });
    }
  }

  Future<void> _findItems() async {
    final String term = _itemSearch.text.trim();
    if (term.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _searchingItems = true;
      _itemError = null;
    });
    try {
      final CataloguePage page = await ref
          .read(catalogueRepositoryProvider)
          .list(search: term, limit: 20);
      if (!mounted) return;
      setState(() {
        _searchingItems = false;
        _items = page.items;
        _itemError = page.items.isEmpty ? l10n.cashSale_itemNotFound : null;
      });
    } on ForbiddenFailure {
      if (!mounted) return;
      setState(() {
        _searchingItems = false;
        _itemError = l10n.priceLists_catalogueForbidden;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _searchingItems = false;
        _itemError = error is AppFailure && error.message != null
            ? error.message!
            : l10n.error_unexpected;
      });
    }
  }

  /// Adds the item, or raises the quantity of the line it is already on: a
  /// double scan must not become two lines.
  void _addItem(CatalogueItem item) {
    HapticFeedback.mediumImpact();
    setState(() {
      final int index = _lines.indexWhere((line) => line.item.itemId == item.itemId);
      if (index >= 0) {
        final CashSaleDraftLine line = _lines[index];
        final Quantity? current = _quantityOf(line);
        final Quantity next = Quantity((current?.value ?? Decimal.zero) + Decimal.one);
        line.quantity.text = next.toApiString();
      } else {
        _lines.add(CashSaleDraftLine(item));
      }
      _items = const <CatalogueItem>[];
      _itemSearch.clear();
    });
  }

  Future<void> _post(
    String idempotencyKey, {
    required String currency,
    required String tenderCurrency,
    required String? saleRate,
    required Money? total,
  }) async {
    final l10n = AppLocalizations.of(context);
    final Customer? customer = _customer;
    if (customer == null) {
      _fail(l10n.cashSale_customerRequired);
      return;
    }
    if (_lines.isEmpty) {
      _fail(l10n.cashSale_emptyItems);
      return;
    }
    if (total == null) {
      _fail(_pricesError ?? l10n.cashSale_noPrice);
      return;
    }
    final String tender = _tenderAmount.text.trim();
    if (!PaymentRules.amount.hasMatch(tender)) {
      _fail(l10n.payments_amountInvalid);
      return;
    }
    if (!PaymentRules.sameCurrency(
          currency,
          ref.read(salesConfigProvider)?.baseCurrency ?? currency,
        ) &&
        saleRate == null) {
      _fail(l10n.payments_rateInvalid);
      return;
    }

    // The server records the settle side as the tender when both currencies
    // match (ADR-048), so a full payment sends the sale total and the change
    // from the cash received stays a counter calculation. A different tender
    // currency sends its own amount and the server settles the sale total.
    final bool sameCurrency = PaymentRules.sameCurrency(tenderCurrency, currency);
    final Money received = Money.parse(tender, tenderCurrency, moneyScaleOf(ref)!);
    if (sameCurrency && received.amount < total.amount) {
      _fail(l10n.cashSale_changeShort);
      return;
    }
    final String settledTender = sameCurrency ? total.toApiString() : tender;

    final List<CashSaleLine> lines = <CashSaleLine>[];
    for (final line in _lines) {
      final Quantity? quantity = _quantityOf(line);
      if (quantity == null) {
        _fail(l10n.cashSale_quantityInvalid);
        return;
      }
      lines.add(CashSaleLine(itemId: line.item.itemId, quantity: quantity));
    }

    final String base = ref.read(salesConfigProvider)?.baseCurrency ?? currency;
    final String? tenderRate = PaymentRules.sameCurrency(tenderCurrency, base)
        ? '1'
        : PaymentRules.sameCurrency(tenderCurrency, currency)
        ? saleRate
        : null;

    try {
      final CashSaleResult result = await ref
          .read(paymentWritesProvider)
          .cashSale(
            CashSaleDraft(
              customerId: customer.customerId,
              customerName: customer.name,
              customerPhone: customer.phone,
              currency: currency,
              fxRate: saleRate,
              invoiceDate: todayFor(ref.read(clockProvider)),
              lines: lines,
              tenderCurrency: tenderCurrency,
              tenderAmount: settledTender,
              tenderFxRate: tenderRate,
              method: PaymentMethod.cash,
            ),
            idempotencyKey: idempotencyKey,
          );
      await ref.read(cashSalePreferencesProvider).saveLastCurrency(tenderCurrency);
      if (!mounted) return;
      setState(() {
        _result = result;
        _change = _changeFor(total, tenderCurrency, currency);
        _received = received;
        _formError = null;
      });
      BkdSnackBars.success(context, l10n.cashSale_posted);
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
    throw const _InvalidCashSale();
  }
}

/// The form failed its own check; the button must not look completed.
final class _InvalidCashSale implements Exception {
  const _InvalidCashSale();
}
