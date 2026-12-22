import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'invoice_draft_line.dart';

/// The invoice lines, the add action and the manual-price reason.
final class InvoiceLinesSection extends StatelessWidget {
  const InvoiceLinesSection({
    super.key,
    required this.lines,
    required this.fromOrder,
    required this.canOverridePrice,
    required this.priceReason,
    required this.showPriceReason,
    required this.onAdd,
    required this.onRemove,
  });

  final List<InvoiceDraftLine> lines;
  final bool fromOrder;
  final bool canOverridePrice;
  final TextEditingController priceReason;
  final bool showPriceReason;
  final VoidCallback onAdd;
  final ValueChanged<InvoiceDraftLine> onRemove;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        BkdSectionHeader(title: l10n.invoices_lines),
        const SizedBox(height: BkdSpacing.xs),
        for (final InvoiceDraftLine line in lines)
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
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: <TextInputFormatter>[
                            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                            LengthLimitingTextInputFormatter(19),
                          ],
                        ),
                      ),
                      if (!fromOrder)
                        IconButton(
                          tooltip: l10n.common_actionRemove,
                          icon: const Icon(Icons.close),
                          onPressed: () => onRemove(line),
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
        if (!fromOrder)
          BkdButton(
            key: const Key('invoice_add_line'),
            label: l10n.orders_addLine,
            icon: Icons.add,
            variant: BkdButtonVariant.secondary,
            onPressed: onAdd,
          ),
        if (showPriceReason) ...<Widget>[
          const SizedBox(height: BkdSpacing.sm),
          BkdTextField(
            key: const Key('invoice_price_reason'),
            controller: priceReason,
            label: l10n.invoices_manualPriceReason,
            maxLines: 2,
            minLines: 1,
            inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(4000)],
          ),
        ],
      ],
    );
  }
}
