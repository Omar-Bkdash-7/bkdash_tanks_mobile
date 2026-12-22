import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../inventory/application/items_controller.dart';
import '../../inventory/domain/item.dart';
import 'purchase_invoice_form_controller.dart';

/// One line of the form: the item, its quantity and its unit cost.
final class PurchaseInvoiceLineTile extends StatelessWidget {
  const PurchaseInvoiceLineTile({super.key, required this.line, required this.onRemove});

  final PurchaseInvoiceLineDraft line;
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
final class PurchaseInvoiceItemPicker extends ConsumerStatefulWidget {
  const PurchaseInvoiceItemPicker({super.key});

  @override
  ConsumerState<PurchaseInvoiceItemPicker> createState() => _PurchaseInvoiceItemPickerState();
}

class _PurchaseInvoiceItemPickerState extends ConsumerState<PurchaseInvoiceItemPicker> {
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
      final List<Item> items = await ref.read(itemSearchProvider)(_search.text.trim());
      if (!mounted || generation != _generation) return;
      setState(() {
        _rows = items;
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
              if (_loading) LinearProgressIndicator(semanticsLabel: l10n.common_loading),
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
