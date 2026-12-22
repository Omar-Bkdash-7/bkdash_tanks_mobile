import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../domain/catalogue_item.dart';
import 'cash_sale_draft_line.dart';

/// The scan/search field, its hits and the lines already added to the sale.
final class CashSaleItemsSection extends StatelessWidget {
  const CashSaleItemsSection({
    super.key,
    required this.search,
    required this.searching,
    required this.error,
    required this.results,
    required this.onSearch,
    required this.onAdd,
    required this.lines,
    required this.amountOf,
    required this.onQuantityChanged,
    required this.onRemove,
  });

  final TextEditingController search;
  final bool searching;
  final String? error;
  final List<CatalogueItem> results;
  final VoidCallback onSearch;
  final ValueChanged<CatalogueItem> onAdd;
  final List<CashSaleDraftLine> lines;
  final String Function(CashSaleDraftLine line) amountOf;
  final VoidCallback onQuantityChanged;
  final ValueChanged<CashSaleDraftLine> onRemove;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: BkdTextField(
                key: const Key('cash_sale_item_search'),
                controller: search,
                label: l10n.cashSale_scanHint,
                textInputAction: TextInputAction.search,
                autofocus: true,
                onSubmitted: (_) => onSearch(),
              ),
            ),
            const SizedBox(width: BkdSpacing.xs),
            BkdButton(
              label: l10n.cashSale_add,
              icon: Icons.add,
              variant: BkdButtonVariant.secondary,
              onPressed: onSearch,
            ),
          ],
        ),
        if (searching) LinearProgressIndicator(semanticsLabel: l10n.common_loading),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: BkdSpacing.xs),
            child: Text(error!, style: TextStyle(color: theme.colorScheme.error)),
          ),
        for (final CatalogueItem item in results)
          Padding(
            padding: const EdgeInsets.only(top: BkdSpacing.xxs),
            child: BkdCard(
              key: Key('cash_sale_item_${item.itemId}'),
              padding: EdgeInsets.zero,
              child: BkdListTile(
                title: item.label,
                subtitle: item.sku,
                trailing: const Icon(Icons.add_circle_outline),
                onTap: () => onAdd(item),
              ),
            ),
          ),
        const SizedBox(height: BkdSpacing.lg),
        BkdSectionHeader(title: l10n.cashSale_items),
        const SizedBox(height: BkdSpacing.xs),
        if (lines.isEmpty)
          Text(
            l10n.cashSale_emptyItems,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        for (final CashSaleDraftLine line in lines)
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
                    width: 88,
                    child: BkdTextField(
                      key: Key('cash_sale_qty_${line.item.itemId}'),
                      controller: line.quantity,
                      label: l10n.cashSale_quantity,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                        LengthLimitingTextInputFormatter(19),
                      ],
                      onChanged: (_) => onQuantityChanged(),
                    ),
                  ),
                  const SizedBox(width: BkdSpacing.xs),
                  Text(amountOf(line)),
                  IconButton(
                    tooltip: l10n.cashSale_remove,
                    icon: const Icon(Icons.close),
                    onPressed: () => onRemove(line),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
