import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';

import '../application/stocktake_controller.dart';
import '../domain/stock_adjustment.dart';
import 'quantity_text.dart';

/// A count field and a note field per line, kept across rebuilds so the text,
/// the cursor and the keyboard stay where the clerk left them.
final class StocktakeLineFields {
  StocktakeLineFields(StocktakeLine line)
    : count = TextEditingController(
        text: line.countedQty == null ? '' : formatQuantity(line.countedQty!),
      ),
      note = TextEditingController(text: line.note ?? '');

  final TextEditingController count;
  final FocusNode countFocus = FocusNode();
  final TextEditingController note;

  /// Rewrites the field after a scan raised the line's count.
  void syncCount(Quantity quantity) {
    if (countFocus.hasFocus) return;
    final String text = formatQuantity(quantity);
    if (count.text != text) count.text = text;
  }

  void dispose() {
    count.dispose();
    countFocus.dispose();
    note.dispose();
  }
}

/// One counted line: the system quantity, the count, the difference and a note.
class StocktakeLineCard extends StatelessWidget {
  const StocktakeLineCard({
    super.key,
    required this.line,
    required this.fields,
    required this.onCounted,
    required this.onNote,
    required this.onRemove,
  });

  final StocktakeLine line;
  final StocktakeLineFields fields;
  final ValueChanged<String> onCounted;
  final ValueChanged<String> onNote;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final Quantity? difference = line.difference;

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
                      Text(line.name, style: theme.textTheme.titleSmall),
                      Text(
                        '${line.sku} · ${l10n.inventory_systemQty}: '
                        '${formatQuantity(line.systemQty)} ${line.unitCode}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  key: Key('stocktake_remove_${line.itemId}'),
                  tooltip: l10n.common_actionRemove,
                  icon: const Icon(Icons.close),
                  onPressed: onRemove,
                ),
              ],
            ),
            Row(
              children: <Widget>[
                SizedBox(
                  width: 140,
                  child: BkdNumericField(
                    key: Key('stocktake_count_${line.itemId}'),
                    controller: fields.count,
                    focusNode: fields.countFocus,
                    label: l10n.inventory_countedQty,
                    kind: BkdNumericKind.quantity,
                    suffixText: line.unitCode,
                    onChanged: onCounted,
                  ),
                ),
                const SizedBox(width: BkdSpacing.sm),
                Expanded(
                  child: difference == null
                      ? Text(
                          l10n.inventory_notCounted,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: <Widget>[
                            Text(
                              '${l10n.inventory_difference}: ',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            SignedQuantityText(difference, emphasized: true),
                          ],
                        ),
                ),
              ],
            ),
            const SizedBox(height: BkdSpacing.xxs),
            BkdTextField(
              key: Key('stocktake_note_${line.itemId}'),
              controller: fields.note,
              label: l10n.inventory_lineNote,
              onChanged: onNote,
            ),
          ],
        ),
      ),
    );
  }
}

/// The resumed-draft notice.
class StocktakeResumedBanner extends StatelessWidget {
  const StocktakeResumedBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.sm),
      child: BkdCard(
        child: Row(
          children: <Widget>[
            const Icon(Icons.restore),
            const SizedBox(width: BkdSpacing.sm),
            Expanded(child: Text(l10n.inventory_stocktakeResumed)),
          ],
        ),
      ),
    );
  }
}

/// The increases and decreases, before anything is applied.
class StocktakeSummary extends StatelessWidget {
  const StocktakeSummary({super.key, required this.state});

  final StocktakeState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BkdCard(
      child: Column(
        children: <Widget>[
          BkdKeyValueRow(label: l10n.inventory_adjustmentLines, value: '${state.countedCount}'),
          BkdKeyValueRow(
            label: l10n.inventory_increases(state.increaseCount),
            value: '+${formatQuantity(state.totalIncrease)}',
            valueStyle: TextStyle(color: BkdColors.of(context).success),
          ),
          BkdKeyValueRow(
            label: l10n.inventory_decreases(state.decreaseCount),
            value: formatQuantity(state.totalDecrease),
            valueStyle: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          if (state.adjustmentId != null)
            BkdKeyValueRow(label: l10n.inventory_draftVersion, value: '${state.version ?? '—'}'),
        ],
      ),
    );
  }
}

/// The summary sheet the final confirmation stands on.
class StocktakeConfirmSheet extends StatelessWidget {
  const StocktakeConfirmSheet({super.key, required this.state});

  final StocktakeState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(BkdSpacing.md, 0, BkdSpacing.md, BkdSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(l10n.inventory_stocktakeConfirmTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: BkdSpacing.sm),
            StocktakeSummary(state: state),
            const SizedBox(height: BkdSpacing.sm),
            Text(
              l10n.inventory_stocktakeConfirmBody,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: BkdSpacing.md),
            BkdButton(
              key: const Key('stocktake_summary_continue'),
              label: l10n.common_actionContinue,
              expand: true,
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      ),
    );
  }
}

/// The "unknown barcode" sheet: the term, and the way to type it by hand.
class StocktakeUnknownBarcodeSheet extends StatelessWidget {
  const StocktakeUnknownBarcodeSheet({super.key, required this.term});

  final String term;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(BkdSpacing.md, 0, BkdSpacing.md, BkdSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(l10n.inventory_scanUnknownTitle, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: BkdSpacing.xs),
            Text(l10n.inventory_scanUnknown(term)),
            const SizedBox(height: BkdSpacing.md),
            BkdButton(
              key: const Key('stocktake_unknown_close'),
              label: l10n.common_actionClose,
              expand: true,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
