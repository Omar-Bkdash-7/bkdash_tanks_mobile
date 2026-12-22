import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';

import '../tokens/bkd_tokens.dart';
import '../tokens/bkd_typography.dart';
import '../widgets/dialogs.dart';
import '../widgets/fields.dart';
import '../widgets/search_bar.dart';
import '../widgets/surfaces.dart';

/// One pickable catalogue item in the shared line editor.
@immutable
final class BkdLineItem {
  const BkdLineItem({
    required this.id,
    required this.label,
    required this.unitPrice,
    this.subtitle,
  });

  final String id;
  final String label;
  final UnitPrice unitPrice;
  final String? subtitle;
}

/// The value a [BkdDocumentLineEditor] emits when every field is valid.
@immutable
final class BkdDocumentLine {
  const BkdDocumentLine({
    required this.itemId,
    required this.label,
    required this.quantity,
    required this.unitPrice,
  });

  final String itemId;
  final String label;
  final Quantity quantity;
  final UnitPrice unitPrice;

  /// The rounded line total, from the money package's one rule.
  Money total(MoneyScale scale) => lineTotal(quantity, unitPrice, scale);
}

/// Item, quantity and price in one editor, with the computed line total.
///
/// The quantity is a [Quantity] (≤ 3 dp) and the price a [UnitPrice] — never a
/// `double` — and the total comes from [lineTotal], so the line the user sees
/// is the line the backend will store. [onChanged] receives `null` while the
/// line is incomplete; the screen decides whether an incomplete draft line is
/// allowed to stay.
class BkdDocumentLineEditor extends StatefulWidget {
  const BkdDocumentLineEditor({
    super.key,
    required this.items,
    required this.scale,
    required this.currency,
    required this.onChanged,
    this.initialLine,
    this.onRemove,
    this.enabled = true,
  });

  final List<BkdLineItem> items;
  final MoneyScale scale;

  /// The currency the price and total are in.
  final String currency;

  final BkdDocumentLine? initialLine;
  final ValueChanged<BkdDocumentLine?> onChanged;
  final VoidCallback? onRemove;
  final bool enabled;

  @override
  State<BkdDocumentLineEditor> createState() => _BkdDocumentLineEditorState();
}

class _BkdDocumentLineEditorState extends State<BkdDocumentLineEditor> {
  late final TextEditingController _itemController = TextEditingController(
    text: widget.initialLine?.label ?? '',
  );
  late final TextEditingController _quantityController = TextEditingController(
    text: widget.initialLine?.quantity.toApiString() ?? '1',
  );
  late final TextEditingController _priceController = TextEditingController(
    text: widget.initialLine?.unitPrice.toApiString() ?? '',
  );

  BkdLineItem? _item;
  Quantity? _quantity;
  UnitPrice? _price;
  String? _quantityError;
  String? _priceError;
  String? _lineError;

  @override
  void initState() {
    super.initState();
    final line = widget.initialLine;
    if (line != null) {
      _item = widget.items
          .where((item) => item.id == line.itemId)
          .cast<BkdLineItem?>()
          .firstWhere((item) => item != null, orElse: () => null);
      _quantity = line.quantity;
      _price = line.unitPrice;
    } else {
      _parseQuantity(_quantityController.text, report: false);
    }
  }

  @override
  void dispose() {
    _itemController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _parseQuantity(String text, {bool report = true}) {
    try {
      _quantity = Quantity.parse(text.trim());
      if (report) setState(() => _quantityError = null);
    } on FormatException {
      _quantity = null;
      if (report) {
        setState(() => _quantityError = AppLocalizations.of(context).document_lineQuantityInvalid);
      }
    }
  }

  void _parsePrice(String text, {bool report = true}) {
    try {
      _price = UnitPrice.parse(text.trim(), widget.currency);
      if (report) setState(() => _priceError = null);
    } on FormatException {
      _price = null;
      if (report) {
        setState(() => _priceError = AppLocalizations.of(context).document_linePriceInvalid);
      }
    }
  }

  void _emit() {
    final item = _item;
    final quantity = _quantity;
    final price = _price;
    final complete = item != null && quantity != null && price != null;
    setState(() {
      _lineError = complete ? null : AppLocalizations.of(context).document_lineRequired;
    });
    widget.onChanged(
      complete
          ? BkdDocumentLine(
              itemId: item.id,
              label: item.label,
              quantity: quantity,
              unitPrice: price,
            )
          : null,
    );
  }

  Future<void> _pickItem() async {
    if (!widget.enabled) return;
    final selected = await showBkdBottomSheet<BkdLineItem>(
      context: context,
      builder: (context) => _ItemPicker(items: widget.items),
    );
    if (selected == null || !mounted) return;
    setState(() {
      _item = selected;
      _itemController.text = selected.label;
      _priceController.text = selected.unitPrice.toApiString();
      _price = selected.unitPrice;
      _priceError = null;
    });
    _emit();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final formatter = const MoneyFormatter();
    final item = _item;
    final quantity = _quantity;
    final price = _price;
    final total = item != null && quantity != null && price != null
        ? lineTotal(quantity, price, widget.scale)
        : null;

    return BkdCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: BkdTextField(
                  controller: _itemController,
                  label: l10n.document_lineItem,
                  hint: l10n.document_lineChoose,
                  readOnly: true,
                  enabled: widget.enabled,
                  onTap: _pickItem,
                  autofillHints: const <String>[],
                  autocorrect: false,
                  keyboardType: TextInputType.none,
                ),
              ),
              if (widget.onRemove != null) ...[
                const SizedBox(width: BkdSpacing.xxs),
                IconButton(
                  onPressed: widget.enabled ? widget.onRemove : null,
                  tooltip: l10n.document_lineRemove,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ],
          ),
          const SizedBox(height: BkdSpacing.xs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: BkdNumericField(
                  controller: _quantityController,
                  label: l10n.document_lineQuantity,
                  kind: BkdNumericKind.quantity,
                  enabled: widget.enabled,
                  errorText: _quantityError,
                  onChanged: (text) {
                    _parseQuantity(text);
                    _emit();
                  },
                ),
              ),
              const SizedBox(width: BkdSpacing.xs),
              Expanded(
                child: BkdNumericField(
                  controller: _priceController,
                  label: l10n.document_linePrice,
                  kind: BkdNumericKind.money,
                  suffixText: widget.currency,
                  enabled: widget.enabled,
                  errorText: _priceError,
                  onChanged: (text) {
                    _parsePrice(text);
                    _emit();
                  },
                ),
              ),
            ],
          ),
          if (_lineError != null) ...[
            const SizedBox(height: BkdSpacing.xxs),
            Semantics(
              liveRegion: true,
              child: Text(
                _lineError!,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
              ),
            ),
          ],
          const SizedBox(height: BkdSpacing.xs),
          // The label and the computed total are one reading unit for a screen
          // reader; as separate nodes the number arrives without its label.
          MergeSemantics(
            child: Row(
              children: [
                Expanded(child: Text(l10n.document_lineTotal, style: theme.textTheme.bodyMedium)),
                Text(
                  total == null ? '—' : formatter.format(total),
                  style: BkdTextStyles.of(context).numericSmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemPicker extends StatefulWidget {
  const _ItemPicker({required this.items});

  final List<BkdLineItem> items;

  @override
  State<_ItemPicker> createState() => _ItemPickerState();
}

class _ItemPickerState extends State<_ItemPicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final formatter = const MoneyFormatter();
    final query = _query.trim().toLowerCase();
    final matches = query.isEmpty
        ? widget.items
        : widget.items
              .where(
                (item) =>
                    item.label.toLowerCase().contains(query) ||
                    (item.subtitle?.toLowerCase().contains(query) ?? false),
              )
              .toList(growable: false);

    return SafeArea(
      top: false,
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: BkdSpacing.md),
              child: Semantics(
                header: true,
                child: Text(l10n.document_lineChoose, style: theme.textTheme.titleLarge),
              ),
            ),
            const SizedBox(height: BkdSpacing.sm),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: BkdSpacing.md),
              child: BkdSearchBar(
                hintText: l10n.document_lineSearch,
                autofocus: true,
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            const SizedBox(height: BkdSpacing.xs),
            Expanded(
              child: matches.isEmpty
                  ? Center(
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          l10n.document_lineNoResults,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: BkdSpacing.sm),
                      itemCount: matches.length,
                      itemBuilder: (context, index) {
                        final item = matches[index];
                        return BkdListTile(
                          title: item.label,
                          subtitle: item.subtitle,
                          trailing: Text(
                            formatter.formatUnitPrice(item.unitPrice),
                            style: BkdTextStyles.of(context).numericSmall,
                          ),
                          onTap: () => Navigator.of(context).pop(item),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
