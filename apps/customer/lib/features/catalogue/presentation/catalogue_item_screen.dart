import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/formatting.dart';
import '../../cart/application/cart_controller.dart';
import '../application/catalogue_providers.dart';
import '../domain/catalog_item.dart';
import 'catalogue_availability_badge.dart';

/// One item's tiers, quantity and estimated line total.
///
/// The screen is opened from the list with the row already in memory, so the
/// usual tap renders immediately; a deep link has only the SKU and asks the
/// catalogue for it. Pricing is always computed through `bkdash_money` — the
/// server confirms the final price when the order is placed, which is why the
/// total is labelled as an estimate.
class CatalogueItemScreen extends ConsumerStatefulWidget {
  const CatalogueItemScreen({super.key, required this.sku, this.initial});

  final String sku;

  /// The row the list passed through `GoRouter`'s `extra`, when there was one.
  final CatalogItem? initial;

  @override
  ConsumerState<CatalogueItemScreen> createState() => _CatalogueItemScreenState();
}

class _CatalogueItemScreenState extends ConsumerState<CatalogueItemScreen> {
  /// The smallest quantity the buttons step to: three decimals is the contract's
  /// ceiling, and a zero-line has nothing to add.
  static final Quantity _minimum = Quantity.parse('0.001');

  late final TextEditingController _quantityText;
  late Quantity _quantity;
  String? _quantityError;

  @override
  void initState() {
    super.initState();
    _quantity = Quantity(Decimal.one);
    _quantityText = TextEditingController(text: _quantity.toApiString());
  }

  @override
  void dispose() {
    _quantityText.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final AsyncValue<CatalogItem>? lookup = widget.initial == null
        ? ref.watch(catalogueItemProvider(widget.sku))
        : null;
    final CatalogItem? item = widget.initial ?? lookup?.value;

    if (item == null) {
      if (lookup == null || lookup.isLoading) {
        return Scaffold(
          appBar: AppBar(title: Text(widget.sku)),
          body: const BkdSkeletonList(itemCount: 5),
        );
      }
      return Scaffold(
        appBar: AppBar(title: Text(widget.sku)),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(BkdSpacing.md),
          child: BkdErrorState(
            title: l10n.catalogue_itemUnavailable,
            message: _message(l10n, lookup.error!),
            supportCode: lookup.error is AppFailure
                ? (lookup.error! as AppFailure).correlationId
                : null,
            onRetry: () => ref.invalidate(catalogueItemProvider(widget.sku)),
          ),
        ),
      );
    }

    return _ItemBody(
      item: item,
      quantity: _quantity,
      quantityText: _quantityText,
      quantityError: _quantityError,
      onQuantityChanged: _onQuantityChanged,
      onDecrease: _quantity.value > _minimum.value ? _decrease : null,
      onIncrease: _increase,
      onAddToCart: _quantityError == null && _quantity.value > Decimal.zero
          ? () => _addToCart(item)
          : null,
    );
  }

  void _onQuantityChanged(String raw) {
    final String normalised = raw.trim().replaceAll(RegExp(r'[،,٫]'), '.').replaceAll(' ', '');
    Quantity? quantity;
    String? error;
    if (normalised.isEmpty) {
      error = AppLocalizations.of(context).catalogue_quantityInvalid;
    } else {
      try {
        quantity = Quantity.parse(normalised);
        if (quantity.value <= Decimal.zero) {
          error = AppLocalizations.of(context).catalogue_quantityInvalid;
          quantity = null;
        }
      } on Object {
        error = AppLocalizations.of(context).catalogue_quantityInvalid;
      }
    }
    setState(() {
      _quantity = quantity ?? _quantity;
      _quantityError = error;
    });
  }

  void _decrease() {
    final Quantity next = Quantity(_quantity.value - Decimal.one, decimals: 3);
    _setQuantity(next.value < _minimum.value ? _minimum : next);
  }

  void _increase() {
    _setQuantity(Quantity(_quantity.value + Decimal.one, decimals: 3));
  }

  void _setQuantity(Quantity quantity) {
    final String text = quantity.toApiString();
    setState(() {
      _quantity = quantity;
      _quantityError = null;
      _quantityText.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    });
  }

  void _addToCart(CatalogItem item) {
    final bool added = ref.read(cartControllerProvider.notifier).add(item, _quantity);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          added
              ? AppLocalizations.of(context).catalogue_addedToCart
              : AppLocalizations.of(context).catalogue_cartFull,
        ),
      ),
    );
  }

  String _message(AppLocalizations l10n, Object error) {
    if (error is NotFoundFailure) return l10n.catalogue_itemUnavailable;
    if (error is AppFailure) {
      return ErrorMessageResolver(l10n).forFailure(error, includeSupportCode: false);
    }
    return l10n.error_unexpected;
  }
}

class _ItemBody extends ConsumerWidget {
  const _ItemBody({
    required this.item,
    required this.quantity,
    required this.quantityText,
    required this.quantityError,
    required this.onQuantityChanged,
    required this.onDecrease,
    required this.onIncrease,
    required this.onAddToCart,
  });

  final CatalogItem item;
  final Quantity quantity;
  final TextEditingController quantityText;
  final String? quantityError;
  final ValueChanged<String> onQuantityChanged;
  final VoidCallback? onDecrease;
  final VoidCallback onIncrease;
  final VoidCallback? onAddToCart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final MoneyScale scale = ref.watch(moneyScaleProvider);
    final MoneyFormatter formatter = ref.watch(moneyFormatterProvider);
    final UnitPrice unitPrice = item.priceFor(quantity);
    final Money unitAmount = Money(unitPrice.value, item.currency, scale);
    final Money estimate = lineTotal(quantity, unitPrice, scale);

    return Scaffold(
      appBar: AppBar(title: Text(item.name)),
      body: ListView(
        padding: const EdgeInsets.all(BkdSpacing.md),
        children: <Widget>[
          BkdCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(item.name, style: theme.textTheme.headlineSmall),
                          const SizedBox(height: BkdSpacing.xxs),
                          Text(
                            '${l10n.catalogue_sku}: ${item.sku}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: BkdSpacing.sm),
                    CatalogueAvailabilityBadge(availability: item.availability),
                  ],
                ),
                const SizedBox(height: BkdSpacing.md),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            l10n.catalogue_unitPrice,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            '${formatter.format(unitAmount)} ${item.currency}',
                            style: BkdTextStyles.of(context).numericMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          BkdSectionHeader(title: l10n.catalogue_tierTitle),
          BkdCard(
            child: Column(
              children: <Widget>[
                for (var index = 0; index < item.tiers.length; index++) ...<Widget>[
                  if (index > 0) const Divider(height: BkdSpacing.md),
                  BkdKeyValueRow(
                    label: l10n.catalogue_tierFrom(
                      formatter.formatQuantity(item.tiers[index].minQty),
                    ),
                    value:
                        '${formatter.format(Money(item.tiers[index].unitPrice.value, item.currency, scale))} '
                        '${item.currency}',
                    valueStyle: BkdTypography.numeric(theme.textTheme.bodyMedium!),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: BkdSpacing.lg),
          Text(l10n.catalogue_quantity, style: theme.textTheme.titleMedium),
          const SizedBox(height: BkdSpacing.xs),
          Row(
            children: <Widget>[
              IconButton.outlined(
                tooltip: l10n.catalogue_decreaseQuantity,
                onPressed: onDecrease,
                icon: const Icon(Icons.remove),
              ),
              const SizedBox(width: BkdSpacing.sm),
              Expanded(
                child: BkdNumericField(
                  key: const Key('catalogue_quantity_field'),
                  controller: quantityText,
                  onChanged: onQuantityChanged,
                  label: l10n.catalogue_quantity,
                  errorText: quantityError,
                  kind: BkdNumericKind.quantity,
                ),
              ),
              const SizedBox(width: BkdSpacing.sm),
              IconButton.outlined(
                tooltip: l10n.catalogue_increaseQuantity,
                onPressed: onIncrease,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          const SizedBox(height: BkdSpacing.lg),
          BkdCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                BkdKeyValueRow(
                  label: l10n.catalogue_estimate,
                  value: '${formatter.format(estimate)} ${estimate.currency}',
                  emphasized: true,
                ),
                const SizedBox(height: BkdSpacing.xxs),
                Text(
                  l10n.catalogue_estimateNote,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: BkdSpacing.lg),
          BkdButton(
            key: const Key('catalogue_add_to_cart'),
            label: l10n.catalogue_addToCart,
            icon: Icons.add_shopping_cart,
            expand: true,
            onPressed: onAddToCart,
          ),
        ],
      ),
    );
  }
}
