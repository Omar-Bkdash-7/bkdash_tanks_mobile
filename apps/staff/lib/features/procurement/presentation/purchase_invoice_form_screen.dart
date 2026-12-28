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
import '../../inventory/domain/item.dart';
import '../../permissions/application/permissions_controller.dart';
import '../../sales/application/official_rates.dart';
import '../../sales/domain/official_rates.dart';
import '../application/purchase_invoices_controller.dart';
import '../application/suppliers_controller.dart';
import '../domain/purchase_invoice.dart';
import '../domain/supplier.dart';
import 'purchase_invoice_form_controller.dart';
import 'purchase_invoice_form_parts.dart';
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
  late final PurchaseInvoiceFormController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PurchaseInvoiceFormController(
      invoice: widget.invoice,
      initialSupplierId: widget.initialSupplierId,
    );
    if (widget.invoice == null) {
      // The clock is a provider, so the date is settled after the first frame.
      Future<void>.microtask(() {
        if (!mounted) return;
        setState(
          () =>
              _controller.date = BusinessDate.fromDateTime(ref.read(clockProvider).now())
                  .asUtcInstant,
        );
      });
    }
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
    final String currency = currencies.contains(_controller.currency)
        ? _controller.currency!
        : config?.baseCurrency ?? currencies.first;
    final String baseCurrency = config?.baseCurrency ?? currencies.first;
    final OfficialRates rates = officialRatesValue(ref.watch(officialRatesProvider));
    final String? officialRate = currency == baseCurrency ? '1' : rates.rateOf(currency);
    _controller.syncOfficialRate(currency: currency, officialRate: officialRate);

    return Scaffold(
      appBar: AppBar(title: Text(_controller.isEdit ? l10n.purchase_edit : l10n.purchase_new)),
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
                          subtitle: _controller.supplierName == null
                              ? Text(_controller.supplierId ?? l10n.purchase_needSupplier)
                              : Text(_controller.supplierName!),
                          onTap: _controller.isEdit ? null : _pickSupplier,
                          trailing: IconButton(
                            icon: const Icon(Icons.search),
                            tooltip: l10n.purchase_supplier,
                            onPressed: _controller.isEdit ? null : _pickSupplier,
                          ),
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          key: const Key('purchase_supplier_invoice_no'),
                          controller: _controller.supplierInvoiceNo,
                          label: l10n.purchase_supplierInvoiceNo,
                          inputFormatters: <TextInputFormatter>[
                            LengthLimitingTextInputFormatter(60),
                          ],
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdKeyValueRow(
                          label: l10n.purchase_date,
                          value: _controller.date.toIso8601String().substring(0, 10),
                        ),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton.icon(
                            key: const Key('purchase_date'),
                            onPressed: _controller.isEdit ? null : () => _pickDate(due: false),
                            icon: const Icon(Icons.event_outlined),
                            label: Text(l10n.purchase_date),
                          ),
                        ),
                        if (_controller.due case final DateTime due)
                          BkdKeyValueRow(
                            label: l10n.purchase_dueDate,
                            value: due.toIso8601String().substring(0, 10),
                          ),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton.icon(
                            key: const Key('purchase_due_date'),
                            onPressed: _controller.isEdit ? null : () => _pickDate(due: true),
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
                          validator: (value) =>
                              _controller.validateFxRate(l10n.purchase_fieldFx, value),
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          key: const Key('purchase_tax'),
                          controller: _controller.tax,
                          label: l10n.purchase_tax,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: <TextInputFormatter>[
                            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                            LengthLimitingTextInputFormatter(19),
                          ],
                          validator: (value) =>
                              _controller.validateTax(l10n.purchase_fieldCost, value),
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          key: const Key('purchase_note'),
                          controller: _controller.note,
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
                  for (final PurchaseInvoiceLineDraft line in _controller.lines)
                    PurchaseInvoiceLineTile(line: line, onRemove: () => _remove(line)),
                  const SizedBox(height: BkdSpacing.xs),
                  BkdButton(
                    key: const Key('purchase_add_line'),
                    label: l10n.purchase_addLine,
                    icon: Icons.add,
                    variant: BkdButtonVariant.secondary,
                    onPressed: _controller.isEdit ? null : _addLine,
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
    setState(() => _controller.selectCurrency(value, baseCurrency));
  }

  Future<void> _pickDate({required bool due}) async {
    final DateTime now = ref.read(clockProvider).now();
    final DateTime? picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 1, now.month, now.day),
      initialDate: due ? (_controller.due ?? _controller.date) : _controller.date,
    );
    if (picked == null || !mounted) return;
    setState(() {
      final DateTime value = DateTime.utc(picked.year, picked.month, picked.day);
      if (due) {
        _controller.due = value;
      } else {
        _controller.date = value;
      }
    });
  }

  Future<void> _pickSupplier() async {
    final Supplier? picked = await showSupplierPicker(context);
    if (picked == null || !mounted) return;
    setState(() => _controller.setSupplier(picked.supplierId, picked.name));
  }

  Future<void> _addLine() async {
    final Item? item = await showModalBottomSheet<Item>(
      context: context,
      isScrollControlled: true,
      builder: (context) => const PurchaseInvoiceItemPicker(),
    );
    if (item == null || !mounted) return;
    setState(() => _controller.addItem(item));
  }

  void _remove(PurchaseInvoiceLineDraft line) {
    setState(() => _controller.removeLine(line));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.supplierName != null || _controller.supplierId == null) return;
    final String id = _controller.supplierId!;
    Future<void>.microtask(() async {
      if (!mounted) return;
      try {
        final Supplier supplier = await ref.read(supplierProvider(id).future);
        if (!mounted) return;
        setState(() => _controller.supplierName = supplier.name);
      } on Object {
        // The id stays on screen; the save answers with the server's own copy.
      }
    });
  }

  Future<void> _save(String idempotencyKey) async {
    final l10n = AppLocalizations.of(context);
    if (!(_formKey.currentState?.validate() ?? false)) throw const _InvalidForm();
    if (_controller.supplierId == null) {
      BkdSnackBars.error(context, l10n.purchase_needSupplier);
      throw const _InvalidForm();
    }
    if (_controller.lines.isEmpty) {
      BkdSnackBars.error(context, l10n.purchase_needLines);
      throw const _InvalidForm();
    }
    if (!_controller.hasValidLines(
      quantityMessage: l10n.purchase_fieldQuantity,
      costMessage: l10n.purchase_fieldCost,
    )) {
      BkdSnackBars.error(context, l10n.purchase_needLines);
      throw const _InvalidForm();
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
      currency = _controller.currency ?? 'SYP';
    } else {
      final List<String> currencies = <String>[config.baseCurrency, config.secondaryCurrency];
      currency = currencies.contains(_controller.currency)
          ? _controller.currency!
          : config.baseCurrency;
    }
    try {
      final PurchaseInvoice? invoice = _controller.invoice;
      final PurchaseInvoice saved = invoice != null
          ? await writes.update(
              invoice.invoiceId,
              _controller.buildWrite(currency: currency),
              expectedVersion: invoice.version,
              idempotencyKey: idempotencyKey,
            )
          : await writes.create(
              _controller.buildWrite(currency: currency),
              idempotencyKey: idempotencyKey,
            );
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.purchase_saved);
      if (invoice != null) {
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
