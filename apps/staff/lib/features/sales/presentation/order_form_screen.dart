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
import '../application/orders_controller.dart';
import '../application/price_lists_controller.dart';
import '../domain/catalogue_item.dart';
import '../domain/customer.dart';
import '../domain/sales_order.dart';
import 'customer_labels.dart';
import 'order_labels.dart';

/// One line the user is building: an item and the quantity asked for.
final class _DraftLine {
  _DraftLine(this.item) : quantity = TextEditingController(text: '1');

  final CatalogueItem item;
  final TextEditingController quantity;

  void dispose() => quantity.dispose();
}

/// The staff create form (S2.4): a customer, a currency, a delivery method and
/// at least one line. The server prices every line from the customer's list and
/// answers a `DRAFT`, so this form never sends a price.
class OrderFormScreen extends ConsumerStatefulWidget {
  const OrderFormScreen({super.key});

  @override
  ConsumerState<OrderFormScreen> createState() => _OrderFormScreenState();
}

class _OrderFormScreenState extends ConsumerState<OrderFormScreen> {
  final TextEditingController _customerSearch = TextEditingController();
  final TextEditingController _note = TextEditingController();

  final List<_DraftLine> _lines = <_DraftLine>[];

  Customer? _customer;
  List<Customer> _customers = const <Customer>[];
  bool _searching = false;
  String? _searchError;
  DeliveryMethod _delivery = DeliveryMethod.pickup;
  String? _currency;

  @override
  void dispose() {
    _customerSearch.dispose();
    _note.dispose();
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
    final List<String> currencies = _currencies(ref);
    final String currency = _currency ?? currencies.first;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.orders_new)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(BkdSpacing.md),
              children: <Widget>[
                BkdSectionHeader(title: l10n.orders_customer),
                const SizedBox(height: BkdSpacing.xs),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: BkdTextField(
                        key: const Key('order_customer_search'),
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
                      key: Key('order_customer_${customer.customerId}'),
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
                const SizedBox(height: BkdSpacing.lg),
                BkdSectionHeader(title: l10n.orders_deliveryMethod),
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
                const SizedBox(height: BkdSpacing.md),
                BkdSectionHeader(title: l10n.orders_currency),
                const SizedBox(height: BkdSpacing.xs),
                BkdSegmentedSwitch<String>(
                  segments: <BkdSegment<String>>[
                    for (final code in currencies) BkdSegment<String>(value: code, label: code),
                  ],
                  selected: currency,
                  onChanged: (value) => setState(() => _currency = value),
                ),
                const SizedBox(height: BkdSpacing.lg),
                BkdSectionHeader(title: l10n.orders_lines),
                const SizedBox(height: BkdSpacing.xs),
                for (final line in _lines)
                  Padding(
                    padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
                    child: BkdCard(
                      child: Row(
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
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              inputFormatters: <TextInputFormatter>[
                                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                                LengthLimitingTextInputFormatter(19),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => setState(() {
                              _lines.remove(line);
                              line.dispose();
                            }),
                          ),
                        ],
                      ),
                    ),
                  ),
                BkdButton(
                  key: const Key('order_add_line'),
                  label: l10n.orders_addLine,
                  icon: Icons.add,
                  variant: BkdButtonVariant.secondary,
                  onPressed: _addLine,
                ),
                const SizedBox(height: BkdSpacing.lg),
                BkdTextField(
                  key: const Key('order_note'),
                  controller: _note,
                  label: l10n.orders_notes,
                  maxLines: 3,
                  minLines: 2,
                  inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(4000)],
                ),
                const SizedBox(height: BkdSpacing.lg),
                BkdIdempotentButton(
                  key: const Key('order_save'),
                  label: l10n.orders_create,
                  icon: Icons.check,
                  expand: true,
                  onSubmit: canWrite ? (key) => _save(key, currency: currency) : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<String> _currencies(WidgetRef ref) {
    final SystemConfig? config = switch (ref.watch(systemConfigProvider)) {
      AsyncData<SystemConfig>(:final value) => value,
      _ => null,
    };
    final List<String> currencies = config?.currencies ?? const <String>['SYP', 'USD'];
    return currencies.isEmpty ? const <String>['SYP'] : currencies;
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
    setState(() => _lines.add(_DraftLine(item)));
  }

  Future<void> _save(String idempotencyKey, {required String currency}) async {
    final l10n = AppLocalizations.of(context);
    final Customer? customer = _customer;
    if (customer == null || _lines.isEmpty) {
      BkdSnackBars.error(context, customer == null ? l10n.orders_noCustomer : l10n.orders_noLines);
      throw const _InvalidOrder();
    }

    final List<OrderLineInput> lines = <OrderLineInput>[];
    for (final line in _lines) {
      final String raw = line.quantity.text.trim();
      if (!RegExp(r'^\d{1,15}(\.\d{1,3})?$').hasMatch(raw) ||
          Quantity.parse(raw).toString() == '0') {
        BkdSnackBars.error(context, l10n.orders_fieldQty);
        throw const _InvalidOrder();
      }
      lines.add(OrderLineInput(itemId: line.item.itemId, quantity: Quantity.parse(raw)));
    }

    try {
      final SalesOrder order = await ref
          .read(orderWritesProvider)
          .create(
            SalesDocumentDraft(
              customerId: customer.customerId,
              currency: currency,
              deliveryMethod: _delivery,
              lines: lines,
              customerNote: _note.text.trim().isEmpty ? null : _note.text.trim(),
            ),
            idempotencyKey: idempotencyKey,
          );
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.orders_created);
      context.pushReplacement(AppRoutes.order(order.orderId));
    } on Object catch (error) {
      if (!mounted) return;
      BkdSnackBars.error(
        context,
        error is AppFailure && error.message != null ? error.message! : l10n.error_unexpected,
      );
      rethrow;
    }
  }
}

/// The create form failed its own check; the button must not look completed.
final class _InvalidOrder implements Exception {
  const _InvalidOrder();
}

/// Finds an item in the catalogue and returns it, or null when the sheet closed.
Future<CatalogueItem?> showItemPickerSheet(BuildContext context) {
  return showBkdBottomSheet<CatalogueItem>(
    context: context,
    builder: (context) => const _ItemPickerSheet(),
  );
}

final class _ItemPickerSheet extends ConsumerStatefulWidget {
  const _ItemPickerSheet();

  @override
  ConsumerState<_ItemPickerSheet> createState() => _ItemPickerSheetState();
}

class _ItemPickerSheetState extends ConsumerState<_ItemPickerSheet> {
  final TextEditingController _search = TextEditingController();
  List<CatalogueItem> _items = const <CatalogueItem>[];
  bool _searching = false;
  String? _error;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(BkdSpacing.md, 0, BkdSpacing.md, BkdSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(l10n.orders_item, style: theme.textTheme.titleLarge),
          const SizedBox(height: BkdSpacing.md),
          Row(
            children: <Widget>[
              Expanded(
                child: BkdTextField(
                  key: const Key('order_item_search'),
                  controller: _search,
                  label: l10n.priceLists_itemHint,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _find(),
                ),
              ),
              const SizedBox(width: BkdSpacing.xs),
              BkdButton(
                label: l10n.common_searchHint,
                icon: Icons.search,
                variant: BkdButtonVariant.secondary,
                onPressed: _find,
              ),
            ],
          ),
          if (_searching)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: BkdSpacing.sm),
              child: LinearProgressIndicator(),
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: BkdSpacing.sm),
              child: Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            ),
          for (final item in _items)
            Padding(
              padding: const EdgeInsets.only(top: BkdSpacing.xxs),
              child: BkdCard(
                key: Key('order_item_${item.itemId}'),
                padding: EdgeInsets.zero,
                child: BkdListTile(
                  title: item.label,
                  subtitle: item.sku,
                  onTap: () => Navigator.of(context).pop(item),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _find() async {
    final String term = _search.text.trim();
    if (term.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _searching = true;
      _error = null;
    });
    try {
      final CataloguePage page = await ref
          .read(catalogueRepositoryProvider)
          .list(search: term, limit: 20);
      if (!mounted) return;
      setState(() {
        _searching = false;
        _items = page.items;
        _error = page.items.isEmpty ? l10n.priceLists_noItem : null;
      });
    } on ForbiddenFailure {
      if (!mounted) return;
      setState(() {
        _searching = false;
        _error = l10n.priceLists_catalogueForbidden;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _searching = false;
        _error = error is AppFailure && error.message != null
            ? error.message!
            : l10n.error_unexpected;
      });
    }
  }
}
