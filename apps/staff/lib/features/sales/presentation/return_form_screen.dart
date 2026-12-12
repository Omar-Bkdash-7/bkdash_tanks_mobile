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
import '../application/invoices_controller.dart';
import '../application/returns_controller.dart';
import '../application/sales_config.dart';
import '../domain/invoice.dart';
import '../domain/sales_return.dart';
import 'amount_text.dart';
import 'return_labels.dart';

/// The create-return form of design/03 (S3.4): pick a confirmed invoice, the
/// lines and quantities, a condition per line and one reason.
///
/// The server refuses a quantity above what is left on the invoice
/// (`exceeds_sold_quantity`); the form checks the same rule first so the clerk
/// sees the field, not a round trip.
class ReturnFormScreen extends ConsumerStatefulWidget {
  const ReturnFormScreen({super.key, this.invoiceId});

  /// An invoice a deep link named; the form opens on it.
  final String? invoiceId;

  @override
  ConsumerState<ReturnFormScreen> createState() => _ReturnFormScreenState();
}

class _ReturnFormScreenState extends ConsumerState<ReturnFormScreen> {
  final TextEditingController _invoiceSearch = TextEditingController();
  final TextEditingController _reason = TextEditingController();
  final Map<String, TextEditingController> _quantities = <String, TextEditingController>{};
  final Map<String, ReturnCondition> _conditions = <String, ReturnCondition>{};

  List<Invoice> _invoices = const <Invoice>[];
  bool _searching = false;
  String? _searchError;

  Invoice? _invoice;
  bool _loadingInvoice = false;
  String? _formError;

  @override
  void initState() {
    super.initState();
    if (widget.invoiceId != null) {
      Future<void>.microtask(() => _loadInvoice(widget.invoiceId!));
    }
  }

  @override
  void dispose() {
    _invoiceSearch.dispose();
    _reason.dispose();
    for (final controller in _quantities.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final bool canWrite = permissions?.can(Permission.salesWrite) ?? false;
    final Invoice? invoice = _invoice;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.returns_new)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(BkdSpacing.md),
              children: <Widget>[
                BkdSectionHeader(title: l10n.returns_invoice),
                const SizedBox(height: BkdSpacing.xs),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: BkdTextField(
                        key: const Key('return_invoice_search'),
                        controller: _invoiceSearch,
                        label: l10n.returns_invoiceHint,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => _findInvoices(),
                      ),
                    ),
                    const SizedBox(width: BkdSpacing.xs),
                    BkdButton(
                      label: l10n.common_searchHint,
                      icon: Icons.search,
                      variant: BkdButtonVariant.secondary,
                      onPressed: _findInvoices,
                    ),
                  ],
                ),
                if (_searching || _loadingInvoice) const LinearProgressIndicator(),
                if (_searchError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: BkdSpacing.xs),
                    child: Text(_searchError!, style: TextStyle(color: theme.colorScheme.error)),
                  ),
                if (invoice != null)
                  Padding(
                    padding: const EdgeInsets.only(top: BkdSpacing.sm),
                    child: BkdCard(
                      child: Text(
                        '${invoice.invoiceNo} · ${invoice.customerName}'
                        ' · ${formatAmountWithCurrency(ref, invoice.total, invoice.currency)}',
                      ),
                    ),
                  ),
                for (final row in _invoices)
                  Padding(
                    padding: const EdgeInsets.only(top: BkdSpacing.xxs),
                    child: BkdCard(
                      key: Key('return_invoice_${row.invoiceId}'),
                      padding: EdgeInsets.zero,
                      child: BkdListTile(
                        title: row.invoiceNo,
                        subtitle:
                            '${row.customerName} · ${row.invoiceDate.iso8601}'
                            ' · ${formatAmountWithCurrency(ref, row.total, row.currency)}',
                        onTap: () => _loadInvoice(row.invoiceId),
                      ),
                    ),
                  ),
                if (invoice != null) ...<Widget>[
                  const SizedBox(height: BkdSpacing.lg),
                  BkdSectionHeader(title: l10n.returns_lines),
                  const SizedBox(height: BkdSpacing.xs),
                  for (final line in invoice.lines) _lineRow(l10n, theme, line),
                  const SizedBox(height: BkdSpacing.md),
                  BkdTextField(
                    key: const Key('return_reason'),
                    controller: _reason,
                    label: l10n.returns_reason,
                    hint: l10n.common_reasonHint,
                    maxLines: 3,
                    minLines: 2,
                    inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(4000)],
                    onChanged: (_) => setState(() {}),
                  ),
                  if (_formError != null) ...<Widget>[
                    const SizedBox(height: BkdSpacing.sm),
                    Text(_formError!, style: TextStyle(color: theme.colorScheme.error)),
                  ],
                  const SizedBox(height: BkdSpacing.lg),
                  BkdIdempotentButton(
                    key: const Key('return_save'),
                    label: l10n.returns_create,
                    icon: Icons.assignment_return_outlined,
                    expand: true,
                    onSubmit: canWrite ? _save : null,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _lineRow(AppLocalizations l10n, ThemeData theme, InvoiceLine line) {
    final Quantity returnable = Quantity(line.quantity.value - line.returnedQty.value);
    final bool exhausted = returnable.value <= Decimal.zero;
    final ReturnCondition condition = _conditions[line.lineId] ?? ReturnCondition.restock;

    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
      child: BkdCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(line.itemName, style: theme.textTheme.titleSmall),
                      Text(
                        '${line.itemSku} · ${l10n.returns_remaining(returnable.toApiString())}',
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
                    key: Key('return_qty_${line.lineId}'),
                    controller: _quantities[line.lineId],
                    label: l10n.returns_quantity,
                    enabled: !exhausted,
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
            const SizedBox(height: BkdSpacing.xs),
            BkdSegmentedSwitch<ReturnCondition>(
              segments: <BkdSegment<ReturnCondition>>[
                for (final value in ReturnCondition.values)
                  BkdSegment<ReturnCondition>(
                    value: value,
                    label: returnConditionLabel(l10n, value),
                  ),
              ],
              selected: condition,
              onChanged: (value) => setState(() => _conditions[line.lineId] = value),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _findInvoices() async {
    final String term = _invoiceSearch.text.trim();
    if (term.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _searching = true;
      _searchError = null;
    });
    try {
      final InvoicePage page = await ref
          .read(invoicesRepositoryProvider)
          .list(search: term, status: InvoiceStatus.confirmed, limit: 20);
      if (!mounted) return;
      setState(() {
        _searching = false;
        _invoices = page.invoices;
        _searchError = page.invoices.isEmpty ? l10n.returns_noInvoice : null;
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

  Future<void> _loadInvoice(String invoiceId) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _loadingInvoice = true;
      _searchError = null;
    });
    try {
      final Invoice invoice = await ref.read(invoicesRepositoryProvider).get(invoiceId);
      if (!mounted) return;
      for (final controller in _quantities.values) {
        controller.dispose();
      }
      _quantities.clear();
      _conditions.clear();
      for (final line in invoice.lines) {
        _quantities[line.lineId] = TextEditingController();
        _conditions[line.lineId] = ReturnCondition.restock;
      }
      setState(() {
        _loadingInvoice = false;
        _invoice = invoice;
        _invoices = const <Invoice>[];
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _loadingInvoice = false;
        _searchError = error is AppFailure && error.message != null
            ? error.message!
            : l10n.error_unexpected;
      });
    }
  }

  Future<void> _save(String idempotencyKey) async {
    final l10n = AppLocalizations.of(context);
    final Invoice? invoice = _invoice;
    if (invoice == null) {
      _fail(l10n.returns_noInvoice);
      return;
    }
    final String reason = _reason.text.trim();
    if (reason.length < 3) {
      _fail(l10n.returns_reasonRequired);
      return;
    }

    final List<ReturnDraftLine> lines = <ReturnDraftLine>[];
    for (final line in invoice.lines) {
      final String raw = _quantities[line.lineId]?.text.trim() ?? '';
      if (raw.isEmpty) continue;
      if (!RegExp(r'^\d{1,15}(\.\d{1,3})?$').hasMatch(raw)) {
        _fail(l10n.returns_quantityInvalid);
        return;
      }
      final Quantity quantity = Quantity.parse(raw);
      final Quantity returnable = Quantity(line.quantity.value - line.returnedQty.value);
      if (quantity.value <= Decimal.zero || quantity.compareTo(returnable) > 0) {
        _fail(l10n.returns_quantityInvalid);
        return;
      }
      lines.add(
        ReturnDraftLine(
          invoiceLineId: line.lineId,
          quantity: quantity,
          condition: _conditions[line.lineId] ?? ReturnCondition.restock,
        ),
      );
    }
    if (lines.isEmpty) {
      _fail(l10n.returns_noLines);
      return;
    }

    try {
      final SalesReturn salesReturn = await ref
          .read(returnWritesProvider)
          .create(
            ReturnDraft(
              invoiceId: invoice.invoiceId,
              reason: reason,
              returnDate: todayFor(ref.read(clockProvider)),
              lines: lines,
            ),
            idempotencyKey: idempotencyKey,
          );
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.returns_created);
      context.pushReplacement(AppRoutes.salesReturn(salesReturn.returnId));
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
    throw const _InvalidReturn();
  }
}

/// The form failed its own check; the button must not look completed.
final class _InvalidReturn implements Exception {
  const _InvalidReturn();
}
