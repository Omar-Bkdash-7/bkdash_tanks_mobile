import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/formatting.dart';
import '../../../app/quantity_input.dart';
import '../../../app/quantity_stepper.dart';
import '../../../app/routes.dart';
import '../../catalogue/application/catalogue_providers.dart';
import '../application/cart_controller.dart';
import '../application/cart_revalidation.dart';
import '../domain/cart_line.dart';

/// The local cart of one currency: lines, quantities, a revalidated estimate.
///
/// Opening the cart re-reads the price list once per currency, so a price that
/// moved, an item that left the list and a line the factory cannot serve are
/// visible before the person checks out (design/02).
class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  String? _checkedCurrency;

  /// The currency whose catalogue read is in flight.
  ///
  /// A switch can start a second read before the first answers; only the
  /// active currency may then write its result and its failure line.
  String? _checkingCurrency;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _revalidateIfNeeded());
  }

  void _revalidateIfNeeded() {
    if (!mounted) return;
    final String currency = ref.read(cartEffectiveCurrencyProvider);
    if (_checkedCurrency == currency) return;
    _checkedCurrency = currency;
    unawaited(_revalidate(currency));
  }

  Future<void> _revalidate(String currency) async {
    final notifier = ref.read(cartControllerProvider.notifier);
    final List<CartLine> lines = notifier.linesIn(currency);
    if (lines.isEmpty) {
      // Switching to a currency with no lines must not inherit the running
      // flag of the currency the person just left.
      _checkingCurrency = null;
      notifier.setRevalidating(false);
      return;
    }

    _checkingCurrency = currency;
    notifier.setRevalidating(true);
    CartRevalidation result;
    try {
      result = await ref.read(cartRevalidatorProvider).revalidate(currency: currency, lines: lines);
    } on Object catch (error) {
      // The revalidator already maps catalogue failures; this is the last
      // guard so an unexpected error cannot leave `revalidating` stuck on.
      result = CartRevalidation(
        lines: lines,
        failure: error is AppFailure ? error : UnknownFailure(cause: error.toString()),
      );
    }
    if (!mounted ||
        _checkingCurrency != currency ||
        ref.read(cartEffectiveCurrencyProvider) != currency) {
      return;
    }
    _checkingCurrency = null;
    notifier.applyRevalidation(currency, result.lines);
    notifier.setRevalidationFailure(result.failure);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final CartState state = ref.watch(cartControllerProvider);
    final String currency = ref.watch(cartEffectiveCurrencyProvider);
    final List<String> currencies = ref.watch(catalogueCurrencyOptionsProvider);
    final List<CartLine> lines = ref.read(cartControllerProvider.notifier).linesIn(currency);

    // A currency switch revalidates the currency it opened. C5.2: this was a
    // post-frame callback scheduled from `build`, so a rebuild that did not
    // change the currency still queued work; a listener runs once per switch.
    ref.listen<String>(cartEffectiveCurrencyProvider, (previous, next) {
      if (previous != next) _revalidateIfNeeded();
    });

    return Scaffold(
      appBar: AppBar(title: Text(l10n.cart_title)),
      body: _body(context, state, lines, currency, currencies),
    );
  }

  Widget _body(
    BuildContext context,
    CartState state,
    List<CartLine> lines,
    String currency,
    List<String> currencies,
  ) {
    final l10n = AppLocalizations.of(context);

    if (state.loading) return const BkdSkeletonList(itemCount: 4);

    // Nothing in any currency is the real empty cart.
    if (state.lines.isEmpty) {
      return BkdEmptyState(
        icon: Icons.shopping_cart_outlined,
        title: l10n.cart_emptyTitle,
        message: l10n.cart_emptyBody,
        actionLabel: l10n.cart_browseCatalogue,
        onAction: () => context.go(AppRoutes.catalogue),
      );
    }

    final MoneyScale scale = ref.watch(moneyScaleProvider);
    final MoneyFormatter formatter = ref.watch(moneyFormatterProvider);
    final bool hasLines = lines.isNotEmpty;
    final Money subtotal = ref
        .read(cartControllerProvider.notifier)
        .estimatedTotal(currency, scale);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // The switch stays on screen even when this currency is empty: the
        // other currency may be where the person's lines are.
        if (currencies.length > 1)
          Padding(
            padding: const EdgeInsets.fromLTRB(BkdSpacing.md, BkdSpacing.xs, BkdSpacing.md, 0),
            child: BkdCurrencySwitch(
              currencies: currencies,
              selected: currency,
              onChanged: (next) => ref.read(cartCurrencyProvider.notifier).select(next),
            ),
          ),
        if (!hasLines)
          Expanded(
            child: BkdEmptyState(
              icon: Icons.shopping_cart_outlined,
              title: l10n.cart_noLinesInCurrency,
              message: l10n.cart_emptyBody,
              actionLabel: l10n.cart_browseCatalogue,
              onAction: () => context.go(AppRoutes.catalogue),
            ),
          )
        else ...<Widget>[
          if (state.revalidating)
            _Notice(icon: Icons.sync, message: l10n.cart_checkingPrices, tone: BkdTone.info)
          else if (state.revalidationFailure != null)
            _Notice(icon: Icons.cloud_off, message: l10n.cart_checkFailed, tone: BkdTone.danger)
          else if (lines.any((line) => line.notice != null))
            _Notice(
              icon: Icons.info_outline,
              message: l10n.cart_unavailableHint,
              tone: BkdTone.warning,
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _revalidate(currency),
              child: ListView.separated(
                padding: const EdgeInsets.all(BkdSpacing.md),
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: lines.length,
                separatorBuilder: (context, index) => const SizedBox(height: BkdSpacing.xs),
                itemBuilder: (context, index) =>
                    _CartLineTile(line: lines[index], scale: scale, formatter: formatter),
              ),
            ),
          ),
          _Summary(
            subtotal: subtotal,
            currency: currency,
            formatter: formatter,
            onCheckout: () => context.push(AppRoutes.checkout),
          ),
        ],
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.message, required this.tone});

  final IconData icon;
  final String message;
  final BkdTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = BkdColors.of(context).tone(tone, Theme.of(context).colorScheme);
    return Padding(
      padding: const EdgeInsets.fromLTRB(BkdSpacing.md, BkdSpacing.xs, BkdSpacing.md, 0),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 18, color: colors.foreground),
          const SizedBox(width: BkdSpacing.xxs),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.foreground),
            ),
          ),
        ],
      ),
    );
  }
}

class _CartLineTile extends ConsumerStatefulWidget {
  const _CartLineTile({required this.line, required this.scale, required this.formatter});

  final CartLine line;
  final MoneyScale scale;
  final MoneyFormatter formatter;

  @override
  ConsumerState<_CartLineTile> createState() => _CartLineTileState();
}

class _CartLineTileState extends ConsumerState<_CartLineTile> {
  late final TextEditingController _quantity = TextEditingController(
    text: widget.line.quantity.toApiString(),
  );

  @override
  void didUpdateWidget(_CartLineTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A stepper tap or an accepted edit changed the quantity: follow it,
    // unless the field is being typed into (its own text already matches).
    _syncQuantityField();
  }

  /// Makes the visible field show the quantity the cart actually holds.
  void _syncQuantityField() {
    final String quantity = widget.line.quantity.toApiString();
    if (_quantity.text == quantity) return;
    _quantity.value = TextEditingValue(
      text: quantity,
      selection: TextSelection.collapsed(offset: quantity.length),
    );
  }

  @override
  void dispose() {
    _quantity.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final CartLine line = widget.line;
    final MoneyScale scale = widget.scale;
    final MoneyFormatter formatter = widget.formatter;
    final String unit = formatter.format(Money(line.unitPrice.value, line.currency, scale));
    final String total = formatter.format(line.estimatedTotal(scale));

    return BkdCard(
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
                    Text(line.name, style: theme.textTheme.titleMedium),
                    const SizedBox(height: BkdSpacing.xxs),
                    Text(
                      line.sku,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: Key('cart_remove_${line.itemId}'),
                tooltip: l10n.cart_remove,
                onPressed: () => ref
                    .read(cartControllerProvider.notifier)
                    .remove(line.itemId, currency: line.currency),
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          if (line.notice != null) ...<Widget>[
            const SizedBox(height: BkdSpacing.xs),
            _LineNotice(line: line, scale: scale, formatter: formatter),
          ],
          const SizedBox(height: BkdSpacing.sm),
          QuantityStepper(
            fieldKey: Key('cart_quantity_${line.itemId}'),
            controller: _quantity,
            label: l10n.cart_quantity,
            onChanged: _onQuantityChanged,
            onDecrease: () => _step(-1),
            onIncrease: () => _step(1),
          ),
          const SizedBox(height: BkdSpacing.sm),
          BkdKeyValueRow(label: l10n.cart_unitPrice, value: '$unit ${line.currency}'),
          const SizedBox(height: BkdSpacing.xxs),
          BkdKeyValueRow(
            label: l10n.cart_lineTotal,
            value: '$total ${line.currency}',
            emphasized: true,
          ),
        ],
      ),
    );
  }

  void _step(int direction) {
    final Quantity current = widget.line.quantity;
    final Quantity? stock = widget.line.item.availableStock;
    // A line can already sit above today's stock because the factory's balance
    // changed after it was added. A minus tap then steps straight to the most
    // that can be ordered instead of asking for another rejected quantity.
    final bool overStock =
        direction < 0 && stock != null && stock.value > Decimal.zero && current.value > stock.value;
    final Quantity next = overStock ? Quantity(stock.value) : stepQuantity(current, direction);
    if (next.value <= Decimal.zero) {
      ref
          .read(cartControllerProvider.notifier)
          .remove(widget.line.itemId, currency: widget.line.currency);
      return;
    }
    final bool accepted = ref
        .read(cartControllerProvider.notifier)
        .setQuantity(widget.line.itemId, widget.line.currency, next);
    if (!accepted) {
      _syncQuantityField();
      BkdSnackBars.error(context, _quantityErrorText());
    }
  }

  void _onQuantityChanged(String raw) {
    final Quantity? quantity = parseQuantityInput(raw);
    if (quantity == null) {
      BkdSnackBars.error(context, AppLocalizations.of(context).cart_quantityInvalid);
      return;
    }
    final bool accepted = ref
        .read(cartControllerProvider.notifier)
        .setQuantity(widget.line.itemId, widget.line.currency, quantity);
    if (!accepted) {
      // The cart did not move: do not leave the typed number on screen as if
      // it were the line's quantity. An invalid partial input is left alone so
      // the person can keep editing it.
      _syncQuantityField();
      BkdSnackBars.error(context, _quantityErrorText());
    }
  }

  String _quantityErrorText() {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final CartLine line = widget.line;
    if (line.notice == CartLineNotice.unavailable) return l10n.cart_unavailable;
    if (line.item.isOutOfStock) return l10n.cart_outOfStock;
    return l10n.cart_exceedsStock;
  }
}

class _LineNotice extends StatelessWidget {
  const _LineNotice({required this.line, required this.scale, required this.formatter});

  final CartLine line;
  final MoneyScale scale;
  final MoneyFormatter formatter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final (String message, Color color) = switch (line.notice) {
      CartLineNotice.priceChanged => (
        l10n.cart_priceChanged(
          formatter.format(Money(line.previousUnitPrice!.value, line.currency, scale)),
          formatter.format(Money(line.unitPrice.value, line.currency, scale)),
        ),
        theme.colorScheme.tertiary,
      ),
      CartLineNotice.outOfStock => (l10n.cart_outOfStock, theme.colorScheme.error),
      CartLineNotice.insufficientStock => (l10n.cart_exceedsStock, theme.colorScheme.error),
      CartLineNotice.unavailable => (l10n.cart_unavailable, theme.colorScheme.error),
      null => ('', theme.colorScheme.onSurfaceVariant),
    };

    return Text(message, style: theme.textTheme.bodySmall?.copyWith(color: color));
  }
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.subtotal,
    required this.currency,
    required this.formatter,
    required this.onCheckout,
  });

  final Money subtotal;
  final String currency;
  final MoneyFormatter formatter;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(BkdSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            BkdKeyValueRow(
              label: l10n.cart_subtotal,
              value: '${formatter.format(subtotal)} $currency',
              emphasized: true,
            ),
            const SizedBox(height: BkdSpacing.xxs),
            Text(
              l10n.cart_estimateNote,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: BkdSpacing.sm),
            BkdButton(
              key: const Key('cart_checkout'),
              label: l10n.cart_checkout,
              icon: Icons.arrow_forward,
              expand: true,
              onPressed: onCheckout,
            ),
          ],
        ),
      ),
    );
  }
}
