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
import '../../inventory/application/inventory_providers.dart';
import '../../inventory/domain/item.dart';
import '../../permissions/application/permissions_controller.dart';
import '../../sales/application/invoices_controller.dart';
import '../../sales/data/exchange_rates_repository.dart';
import '../application/purchase_invoices_controller.dart';
import '../application/suppliers_controller.dart';
import '../domain/purchase_invoice.dart';
import '../domain/supplier.dart';
import 'supplier_picker_sheet.dart';

/// The draft create and edit form of S5.2.
///
/// The supplier of a draft does not change, so the edit form keeps it as it is;
/// the update body carries no supplier at all. The line unit cost is the
/// supplier's price of one unit and is part of every line, so the form always
/// asks for it, and `costs:read` only governs the cost *columns* the server
/// sends back.
class PurchaseInvoiceFormScreen extends ConsumerWidget {
  const PurchaseInvoiceFormScreen({super.key, this.invoiceId, this.supplierId});

  /// The draft to edit; null on the create route.
  final String? invoiceId;

  /// The supplier a purchase list carried into the create form.
  final String? supplierId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final String? id = invoiceId;
    if (id == null) return _Form(initialSupplierId: supplierId);

    final AsyncValue<PurchaseInvoice> invoice = ref.watch(purchaseInvoiceProvider(id));
    return switch (invoice) {
      AsyncData<PurchaseInvoice>(:final value) => _Form(invoice: value),
      AsyncError<PurchaseInvoice>(:final error) => Scaffold(
        appBar: AppBar(title: Text(l10n.purchase_edit)),
        body: Padding(
          padding: const EdgeInsets.all(BkdSpacing.lg),
          child: BkdAsyncView<PurchaseInvoice>(
            state: error is ForbiddenFailure
                ? const BkdAsyncForbidden<PurchaseInvoice>()
                : BkdAsyncFailure<PurchaseInvoice>(
                    error is AppFailure ? error : const UnknownFailure(),
                    onRetry: () => ref.invalidate(purchaseInvoiceProvider(id)),
                  ),
            builder: (context, value) => const SizedBox.shrink(),
          ),
        ),
      ),
      _ => Scaffold(
        appBar: AppBar(title: Text(l10n.purchase_edit)),
        body: const BkdSkeletonList(itemCount: 6),
      ),
    };
  }
}

/// One editable line: an item, a quantity and the unit cost.
final class _LineDraft {
  _LineDraft({
    required this.itemId,
    required this.itemName,
    required this.unitCode,
    String quantity = '1',
    String unitCost = '',
  }) : quantity = TextEditingController(text: quantity),
       unitCost = TextEditingController(text: unitCost);

  factory _LineDraft.of(PurchaseInvoiceLine line) => _LineDraft(
    itemId: line.itemId,
    itemName: line.itemName,
    unitCode: line.unitCode,
    quantity: line.quantity.toApiString(),
    unitCost: line.unitCost,
  );

  final String itemId;
  final String itemName;
  final String unitCode;
  final TextEditingController quantity;
  final TextEditingController unitCost;

  void dispose() {
    quantity.dispose();
    unitCost.dispose();
  }
}

/// A form that failed its own validators; the button must not look completed.
final class _InvalidForm implements Exception {
  const _InvalidForm();
}

final class _Form extends ConsumerStatefulWidget {
  const _Form({this.invoice, this.initialSupplierId});

  final PurchaseInvoice? invoice;
  final String? initialSupplierId;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final List<_LineDraft> _lines = <_LineDraft>[
    for (final line in widget.invoice?.lines ?? const <PurchaseInvoiceLine>[]) _LineDraft.of(line),
  ];

  late final TextEditingController _supplierInvoiceNo = TextEditingController(
    text: widget.invoice?.supplierInvoiceNo,
  );
  late final TextEditingController _fxRate = TextEditingController(
    text: widget.invoice?.fxRate ?? '',
  );
  late final TextEditingController _tax = TextEditingController(text: widget.invoice?.taxAmount);
  late final TextEditingController _note = TextEditingController(text: widget.invoice?.note);

  String? _currency;
  String? _rateCurrency;
  String? _supplierId;
  String? _supplierName;
  late DateTime _date = widget.invoice == null
      ? DateTime.now()
      : widget.invoice!.invoiceDate.asUtcInstant;
  DateTime? _due;

  bool get _isEdit => widget.invoice != null;

  @override
  void initState() {
    super.initState();
    _supplierId = widget.invoice?.supplierId ?? widget.initialSupplierId;
    _currency = widget.invoice?.currency;
    _due = widget.invoice?.dueDate?.asUtcInstant;
    if (widget.invoice == null) {
      // The clock is a provider, so the date is settled after the first frame.
      Future<void>.microtask(() {
        if (!mounted) return;
        setState(
          () => _date = BusinessDate.fromDateTime(ref.read(clockProvider).now()).asUtcInstant,
        );
      });
    }
  }

  @override
  void dispose() {
    for (final line in _lines) {
      line.dispose();
    }
    _supplierInvoiceNo.dispose();
    _fxRate.dispose();
    _tax.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final bool canWrite = permissions?.can(Permission.procurementWrite) ?? false;
    final SystemConfig? config = switch (ref.watch(systemConfigProvider)) {
      AsyncData<SystemConfig>(:final value) => value,
      _ => null,
    };
    final List<String> currencies = config == null
        ? const <String>['SYP']
        : <String>[config.baseCurrency, config.secondaryCurrency];
    // A create form follows the deployment's base currency until the person
    // picks another one; an edit keeps the invoice's own currency.
    final String currency = currencies.contains(_currency)
        ? _currency!
        : config?.baseCurrency ?? currencies.first;
    final String baseCurrency = config?.baseCurrency ?? currencies.first;
    final OfficialRates rates = switch (ref.watch(officialRatesProvider)) {
      AsyncData<OfficialRates>(:final value) => value,
      _ => OfficialRates.empty,
    };
    final String? officialRate = currency == baseCurrency ? '1' : rates.rateOf(currency);
    // Prefill once per currency, and again if the official rates arrive after
    // the currency was picked. A typed rate is never overwritten.
    if (_rateCurrency != currency && officialRate != null && _fxRate.text.trim().isEmpty) {
      _fxRate.text = officialRate;
      _rateCurrency = currency;
    }

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? l10n.purchase_edit : l10n.purchase_new)),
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
                          key: const Key('purchase_supplier'),
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.purchase_supplier),
                          subtitle: _supplierName == null
                              ? Text(_supplierId ?? l10n.purchase_needSupplier)
                              : Text(_supplierName!),
                          trailing: IconButton(
                            icon: const Icon(Icons.search),
                            tooltip: l10n.purchase_supplier,
                            onPressed: _isEdit ? null : _pickSupplier,
                          ),
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          key: const Key('purchase_supplier_invoice_no'),
                          controller: _supplierInvoiceNo,
                          label: l10n.purchase_supplierInvoiceNo,
                          inputFormatters: <TextInputFormatter>[
                            LengthLimitingTextInputFormatter(60),
                          ],
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdKeyValueRow(
                          label: l10n.purchase_date,
                          value: _date.toIso8601String().substring(0, 10),
                        ),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton.icon(
                            key: const Key('purchase_date'),
                            onPressed: _isEdit ? null : () => _pickDate(due: false),
                            icon: const Icon(Icons.event_outlined),
                            label: Text(l10n.purchase_date),
                          ),
                        ),
                        if (_due case final DateTime due)
                          BkdKeyValueRow(
                            label: l10n.purchase_dueDate,
                            value: due.toIso8601String().substring(0, 10),
                          ),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton.icon(
                            key: const Key('purchase_due_date'),
                            onPressed: _isEdit ? null : () => _pickDate(due: true),
                            icon: const Icon(Icons.event_available_outlined),
                            label: Text(l10n.purchase_dueDate),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: BkdSpacing.sm),
                  BkdCurrencySwitch(
                    currencies: currencies,
                    selected: currency,
                    onChanged: (value) => _onCurrencyChanged(value, baseCurrency),
                  ),
                  const SizedBox(height: BkdSpacing.sm),
                  BkdCard(
                    child: Column(
                      children: <Widget>[
                        BkdTextField(
                          key: const Key('purchase_fx_rate'),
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
                          validator: (value) => _validateDecimal(
                            l10n.purchase_fieldFx,
                            value,
                            integerDigits: 10,
                            decimals: 6,
                          ),
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          key: const Key('purchase_tax'),
                          controller: _tax,
                          label: l10n.purchase_tax,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: <TextInputFormatter>[
                            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                            LengthLimitingTextInputFormatter(19),
                          ],
                          validator: (value) =>
                              _validateOptionalAmount(l10n.purchase_fieldCost, value, decimals: 2),
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          key: const Key('purchase_note'),
                          controller: _note,
                          label: l10n.purchase_note,
                          maxLines: 2,
                          minLines: 1,
                          inputFormatters: <TextInputFormatter>[
                            LengthLimitingTextInputFormatter(1000),
                          ],
                        ),
                      ],
                    ),
                  ),
                  BkdSectionHeader(title: l10n.purchase_lines),
                  for (final _LineDraft line in _lines)
                    _LineTile(line: line, onRemove: () => _remove(line)),
                  const SizedBox(height: BkdSpacing.xs),
                  BkdButton(
                    key: const Key('purchase_add_line'),
                    label: l10n.purchase_addLine,
                    icon: Icons.add,
                    variant: BkdButtonVariant.secondary,
                    onPressed: _isEdit ? null : _addLine,
                  ),
                  const SizedBox(height: BkdSpacing.lg),
                  BkdIdempotentButton(
                    key: const Key('purchase_save'),
                    label: l10n.purchase_save,
                    icon: Icons.check,
                    expand: true,
                    onSubmit: canWrite ? _save : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _onCurrencyChanged(String value, String baseCurrency) {
    if (value == _currency) return;
    setState(() {
      _currency = value;
      _rateCurrency = null;
      _fxRate.text = value == baseCurrency ? '1' : '';
      if (value == baseCurrency) _rateCurrency = value;
    });
  }

  Future<void> _pickDate({required bool due}) async {
    final DateTime now = ref.read(clockProvider).now();
    final DateTime? picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 1, now.month, now.day),
      initialDate: due ? (_due ?? _date) : _date,
    );
    if (picked == null || !mounted) return;
    setState(() {
      final DateTime value = DateTime.utc(picked.year, picked.month, picked.day);
      if (due) {
        _due = value;
      } else {
        _date = value;
      }
    });
  }

  Future<void> _pickSupplier() async {
    final Supplier? picked = await showSupplierPicker(context);
    if (picked == null || !mounted) return;
    setState(() {
      _supplierId = picked.supplierId;
      _supplierName = picked.name;
    });
  }

  Future<void> _addLine() async {
    final Item? item = await showModalBottomSheet<Item>(
      context: context,
      isScrollControlled: true,
      builder: (context) => const _ItemPicker(),
    );
    if (item == null || !mounted) return;
    setState(() {
      _lines.add(_LineDraft(itemId: item.itemId, itemName: item.name, unitCode: item.unitCode));
    });
  }

  void _remove(_LineDraft line) {
    setState(() => _lines.remove(line));
    line.dispose();
  }

  String? _validateDecimal(
    String message,
    String? value, {
    required int integerDigits,
    required int decimals,
    bool allowZero = false,
  }) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) return message;
    if (text.startsWith('-')) return message;
    final RegExp pattern = RegExp('^\\d{1,$integerDigits}(\\.\\d{1,$decimals})?\$');
    if (!pattern.hasMatch(text)) return message;
    if (!allowZero && double.tryParse(text) == 0) return message;
    return null;
  }

  String? _validateOptionalAmount(String message, String? value, {required int decimals}) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final RegExp pattern = RegExp('^\\d{1,15}(\\.\\d{1,$decimals})?\$');
    return pattern.hasMatch(text) ? null : message;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_supplierName != null || _supplierId == null) return;
    final String id = _supplierId!;
    Future<void>.microtask(() async {
      if (!mounted) return;
      try {
        final Supplier supplier = await ref.read(suppliersRepositoryProvider).get(id);
        if (!mounted) return;
        setState(() => _supplierName = supplier.name);
      } on Object {
        // The id stays on screen; the save answers with the server's own copy.
      }
    });
  }

  /// Builds the draft the form currently holds.
  PurchaseInvoiceWrite _write(String currency) {
    final String tax = _tax.text.trim();
    return PurchaseInvoiceWrite(
      supplierId: _supplierId!,
      invoiceDate: BusinessDate.fromDateTime(_date),
      dueDate: _due == null ? null : BusinessDate.fromDateTime(_due!),
      currency: currency,
      fxRate: _fxRate.text.trim(),
      taxAmount: tax.isEmpty ? null : tax,
      note: _note.text.trim().isEmpty ? null : _note.text.trim(),
      supplierInvoiceNo: _supplierInvoiceNo.text.trim().isEmpty
          ? null
          : _supplierInvoiceNo.text.trim(),
      lines: <PurchaseInvoiceLineInput>[
        for (final line in _lines)
          PurchaseInvoiceLineInput(
            itemId: line.itemId,
            quantity: line.quantity.text.trim(),
            unitCost: line.unitCost.text.trim(),
          ),
      ],
    );
  }

  Future<void> _save(String idempotencyKey) async {
    final l10n = AppLocalizations.of(context);
    if (!(_formKey.currentState?.validate() ?? false)) throw const _InvalidForm();
    if (_supplierId == null) {
      BkdSnackBars.error(context, l10n.purchase_needSupplier);
      throw const _InvalidForm();
    }
    if (_lines.isEmpty) {
      BkdSnackBars.error(context, l10n.purchase_needLines);
      throw const _InvalidForm();
    }
    for (final _LineDraft line in _lines) {
      if (_validateDecimal(
                l10n.purchase_fieldQuantity,
                line.quantity.text,
                integerDigits: 15,
                decimals: 3,
              ) !=
              null ||
          _validateDecimal(
                l10n.purchase_fieldCost,
                line.unitCost.text,
                integerDigits: 10,
                decimals: 6,
                // The contract allows a zero unit price; a free line is a line.
                allowZero: true,
              ) !=
              null) {
        BkdSnackBars.error(context, l10n.purchase_needLines);
        throw const _InvalidForm();
      }
    }

    final PurchaseInvoiceWrites writes = ref.read(purchaseInvoiceWritesProvider);
    final SystemConfig? config = switch (ref.read(systemConfigProvider)) {
      AsyncData<SystemConfig>(:final value) => value,
      _ => null,
    };
    // The same value the switch shows, so a create never falls back to a
    // hard-coded currency when the deployment's base is another one.
    final String currency;
    if (config == null) {
      currency = _currency ?? 'SYP';
    } else {
      final List<String> currencies = <String>[config.baseCurrency, config.secondaryCurrency];
      currency = currencies.contains(_currency) ? _currency! : config.baseCurrency;
    }
    try {
      final PurchaseInvoice saved = _isEdit
          ? await writes.update(
              widget.invoice!.invoiceId,
              _write(currency),
              expectedVersion: widget.invoice!.version,
              idempotencyKey: idempotencyKey,
            )
          : await writes.create(_write(currency), idempotencyKey: idempotencyKey);
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.purchase_saved);
      if (_isEdit) {
        context.pop();
      } else {
        context.pushReplacement(AppRoutes.purchaseInvoice(saved.invoiceId));
      }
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

/// One line of the form: the item, its quantity and its unit cost.
final class _LineTile extends StatelessWidget {
  const _LineTile({required this.line, required this.onRemove});

  final _LineDraft line;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.sm),
      child: BkdCard(
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    line.itemName,
                    style: Theme.of(context).textTheme.bodyMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  tooltip: l10n.purchase_removeLine,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: onRemove,
                ),
              ],
            ),
            Row(
              children: <Widget>[
                Expanded(
                  child: BkdTextField(
                    key: Key('purchase_qty_${line.itemId}'),
                    controller: line.quantity,
                    label: '${l10n.purchase_quantity} (${line.unitCode})',
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                      LengthLimitingTextInputFormatter(19),
                    ],
                  ),
                ),
                const SizedBox(width: BkdSpacing.sm),
                Expanded(
                  child: BkdTextField(
                    key: Key('purchase_cost_${line.itemId}'),
                    controller: line.unitCost,
                    label: l10n.purchase_unitCost,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                      LengthLimitingTextInputFormatter(19),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The item picker: one search field over the inventory list.
final class _ItemPicker extends ConsumerStatefulWidget {
  const _ItemPicker();

  @override
  ConsumerState<_ItemPicker> createState() => _ItemPickerState();
}

class _ItemPickerState extends ConsumerState<_ItemPicker> {
  final TextEditingController _search = TextEditingController();
  List<Item> _rows = const <Item>[];
  bool _loading = true;

  /// A later search replaces an earlier one; an answer that is no longer the
  /// current search cannot repaint the list.
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(_load);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final int generation = ++_generation;
    setState(() => _loading = true);
    try {
      final ItemPage page = await ref
          .read(itemsRepositoryProvider)
          .list(search: _search.text.trim(), limit: 20);
      if (!mounted || generation != _generation) return;
      setState(() {
        _rows = page.items;
        _loading = false;
      });
    } on Object {
      if (!mounted || generation != _generation) return;
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SizedBox(
          height: 420,
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(BkdSpacing.md),
                child: BkdTextField(
                  key: const Key('purchase_item_search'),
                  controller: _search,
                  label: l10n.purchase_pickItem,
                  onChanged: (_) => _load(),
                ),
              ),
              if (_loading) const LinearProgressIndicator(),
              Expanded(
                child: _rows.isEmpty && !_loading
                    ? Padding(
                        padding: const EdgeInsets.all(BkdSpacing.lg),
                        child: Text(l10n.purchase_noItems),
                      )
                    : ListView(
                        children: <Widget>[
                          for (final item in _rows)
                            BkdListTile(
                              key: Key('purchase_item_${item.itemId}'),
                              title: item.label,
                              subtitle: '${item.sku} · ${item.unitCode}',
                              onTap: () => Navigator.of(context).pop(item),
                            ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
