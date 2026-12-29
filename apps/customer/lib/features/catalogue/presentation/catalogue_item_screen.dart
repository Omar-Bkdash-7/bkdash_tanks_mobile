import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/failure_messages.dart';
import '../../../app/formatting.dart';
import '../../../app/quantity_input.dart';
import '../../../app/quantity_stepper.dart';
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
          child: lookup.error is NetworkFailure
              ? BkdOfflineState(onRetry: () => ref.invalidate(catalogueItemProvider(widget.sku)))
              : BkdErrorState(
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

    final Quantity? stock = item.availableStock;
    final bool outOfStock = item.isOutOfStock;
    final bool exceedsStock = stock != null && _quantity.value > stock.value;
    final String? quantityError =
        _quantityError ??
        (exceedsStock
            ? l10n.catalogue_exceedsStock(ref.watch(moneyFormatterProvider).formatQuantity(stock))
            : null);

    return _ItemBody(
      item: item,
      quantity: _quantity,
      quantityText: _quantityText,
      quantityError: quantityError,
      onQuantityChanged: _onQuantityChanged,
      onDecrease: _quantity.value > _minimum.value ? _decrease : null,
      onIncrease: stock != null && _quantity.value >= stock.value ? null : _increase,
      onAddToCart: !outOfStock && quantityError == null && _quantity.value > Decimal.zero
          ? () => _addToCart(item)
          : null,
    );
  }

  void _onQuantityChanged(String raw) {
    final Quantity? quantity = parseQuantityInput(raw);
    setState(() {
      if (quantity != null) _quantity = quantity;
      _quantityError = quantity == null
          ? AppLocalizations.of(context).catalogue_quantityInvalid
          : null;
    });
  }

  void _decrease() {
    final Quantity next = stepQuantity(_quantity, -1);
    _setQuantity(next.value < _minimum.value ? _minimum : next);
  }

  void _increase() {
    _setQuantity(stepQuantity(_quantity, 1));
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
    final CartAddResult result = ref.read(cartControllerProvider.notifier).tryAdd(item, _quantity);
    final AppLocalizations l10n = AppLocalizations.of(context);
    switch (result) {
      case CartAddResult.added:
        BkdSnackBars.success(context, l10n.catalogue_addedToCart);
      case CartAddResult.cartFull:
        BkdSnackBars.error(context, l10n.catalogue_cartFull);
      case CartAddResult.outOfStock:
        BkdSnackBars.error(context, l10n.catalogue_cannotAddOutOfStock);
      case CartAddResult.insufficientStock:
        final Quantity? stock = item.availableStock;
        BkdSnackBars.error(
          context,
          stock == null
              ? l10n.catalogue_cannotAddOutOfStock
              : l10n.catalogue_exceedsStock(ref.read(moneyFormatterProvider).formatQuantity(stock)),
        );
    }
  }

  String _message(AppLocalizations l10n, Object error) {
    if (error is NotFoundFailure) return l10n.catalogue_itemUnavailable;
    if (error is AppFailure) return failureMessage(l10n, error);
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
  final VoidCallback? onIncrease;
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
          if (item.imageUrl != null) ...<Widget>[
            BkdItemImage(
              key: const Key('catalogue_item_detail_image'),
              url: item.imageUrl,
              width: double.infinity,
              height: 200,
              borderRadius: 16,
              fallbackIcon: Icons.inventory_2_outlined,
              semanticLabel: item.name,
            ),
            const SizedBox(height: BkdSpacing.md),
          ],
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
                Column(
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
          QuantityStepper(
            fieldKey: const Key('catalogue_quantity_field'),
            controller: quantityText,
            label: l10n.catalogue_quantity,
            errorText: quantityError,
            onChanged: onQuantityChanged,
            onDecrease: onDecrease,
            onIncrease: onIncrease,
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
