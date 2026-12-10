import 'package:bkdash_api_client/bkdash_api_client.dart' show SystemConfig;
import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/bootstrap.dart';
import '../../permissions/application/permissions_controller.dart';
import '../application/price_lists_controller.dart';
import '../domain/catalogue_item.dart';
import '../domain/price_list.dart';
import 'price_list_form_sheet.dart';

/// One price list and every tier it holds (S2.3).
///
/// The tiers are shown in the order the rule reads: SKU, currency, then the
/// quantity floor ascending, so "the highest tier at or below the quantity" is
/// visible rather than implied. Prices stay `UnitPrice` strings, so six decimals
/// round-trip exactly.
class PriceListDetailScreen extends ConsumerWidget {
  const PriceListDetailScreen({super.key, required this.priceListId});

  final String priceListId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final AsyncValue<PriceListDetail> detail = ref.watch(priceListProvider(priceListId));

    return Scaffold(
      appBar: AppBar(
        title: Text(switch (detail) {
          AsyncData<PriceListDetail>(:final value) => value.list.name,
          _ => l10n.priceLists_title,
        }),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: switch (detail) {
              AsyncData<PriceListDetail>(:final value) => _Body(detail: value),
              AsyncError<PriceListDetail>(:final error) => BkdAsyncView<PriceListDetail>(
                state: error is ForbiddenFailure
                    ? const BkdAsyncForbidden<PriceListDetail>()
                    : BkdAsyncFailure<PriceListDetail>(
                        error is AppFailure ? error : const UnknownFailure(),
                        onRetry: () => ref.invalidate(priceListProvider(priceListId)),
                      ),
                builder: (context, value) => _Body(detail: value),
              ),
              _ => const BkdSkeletonList(itemCount: 6),
            },
          ),
        ),
      ),
    );
  }
}

final class _Body extends ConsumerStatefulWidget {
  const _Body({required this.detail});

  final PriceListDetail detail;

  @override
  ConsumerState<_Body> createState() => _BodyState();
}

class _BodyState extends ConsumerState<_Body> {
  final RandomKeyGenerator _keys = RandomKeyGenerator();
  String? _removing;

  PriceListDetail get _detail => widget.detail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final bool canWrite = permissions?.can(Permission.salesWrite) ?? false;
    final PriceList list = _detail.list;

    return ListView(
      padding: const EdgeInsets.all(BkdSpacing.md),
      children: <Widget>[
        BkdCard(
          child: Column(
            children: <Widget>[
              BkdKeyValueRow(label: l10n.priceLists_code, value: list.code),
              BkdKeyValueRow(
                label: l10n.priceLists_default,
                value: list.isDefault ? l10n.priceLists_yes : l10n.priceLists_no,
              ),
              BkdKeyValueRow(
                label: l10n.priceLists_active,
                value: list.isActive ? l10n.priceLists_yes : l10n.priceLists_no,
              ),
            ],
          ),
        ),
        const SizedBox(height: BkdSpacing.sm),
        Wrap(
          spacing: BkdSpacing.xs,
          runSpacing: BkdSpacing.xs,
          children: <Widget>[
            if (canWrite)
              BkdButton(
                key: const Key('price_list_edit'),
                label: l10n.priceLists_editList,
                icon: Icons.edit_outlined,
                variant: BkdButtonVariant.secondary,
                onPressed: () => showPriceListFormSheet(context, ref, existing: list),
              ),
            if (canWrite)
              BkdButton(
                key: const Key('price_list_add_tier'),
                label: l10n.priceLists_addTier,
                icon: Icons.add,
                onPressed: () => showTierSheet(context, ref, list: list),
              ),
          ],
        ),
        const SizedBox(height: BkdSpacing.lg),
        BkdSectionHeader(title: l10n.priceLists_tiers),
        const SizedBox(height: BkdSpacing.xs),
        if (_detail.items.isEmpty)
          BkdEmptyState(
            title: l10n.priceLists_noTiers,
            message: l10n.priceLists_noTiersBody,
            icon: Icons.price_change_outlined,
          ),
        for (final tier in _detail.orderedItems)
          Padding(
            padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
            child: BkdCard(
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(tier.itemName, style: theme.textTheme.titleSmall),
                        Text(
                          '${tier.itemSku} · ${tier.currency} · ${tier.minQty.toApiString()} → '
                          '${tier.unitPrice.toApiString()}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (canWrite)
                    IconButton(
                      key: Key('price_list_remove_${tier.key}'),
                      icon: _removing == tier.key
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.delete_outline),
                      onPressed: _removing == null ? () => _remove(tier) : null,
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _remove(PriceListItem tier) async {
    final l10n = AppLocalizations.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.priceLists_removeTier),
        content: Text('${tier.itemSku} · ${tier.currency} · ${tier.minQty.toApiString()}'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.common_actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.priceLists_remove),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _removing = tier.key);
    try {
      await ref
          .read(priceListsRepositoryProvider)
          .removeItem(
            _detail.list.priceListId,
            itemId: tier.itemId,
            currency: tier.currency,
            minQty: tier.minQty.toApiString(),
            idempotencyKey: _keys.newKey(),
          );
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.priceLists_tierRemoved);
      ref.invalidate(priceListProvider(_detail.list.priceListId));
    } on Object catch (error) {
      if (!mounted) return;
      BkdSnackBars.error(
        context,
        error is AppFailure && error.message != null ? error.message! : l10n.error_unexpected,
      );
    } finally {
      if (mounted) setState(() => _removing = null);
    }
  }
}

/// Adds or replaces one tier: item, currency, quantity floor and price.
Future<void> showTierSheet(BuildContext context, WidgetRef ref, {required PriceList list}) {
  return showBkdBottomSheet<void>(
    context: context,
    builder: (context) => _TierSheet(list: list),
  );
}

final class _TierSheet extends ConsumerStatefulWidget {
  const _TierSheet({required this.list});

  final PriceList list;

  @override
  ConsumerState<_TierSheet> createState() => _TierSheetState();
}

class _TierSheetState extends ConsumerState<_TierSheet> {
  final RandomKeyGenerator _keys = RandomKeyGenerator();
  final TextEditingController _search = TextEditingController();
  final TextEditingController _minQty = TextEditingController(text: '1');
  final TextEditingController _unitPrice = TextEditingController();

  List<CatalogueItem> _items = const <CatalogueItem>[];
  CatalogueItem? _item;
  bool _searching = false;
  bool _saving = false;
  String? _error;
  String? _currency;

  @override
  void dispose() {
    _search.dispose();
    _minQty.dispose();
    _unitPrice.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final List<String> currencies = _currencies(ref);
    final String currency = _currency ?? currencies.first;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(BkdSpacing.md, 0, BkdSpacing.md, BkdSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(l10n.priceLists_addTier, style: theme.textTheme.titleLarge),
          const SizedBox(height: BkdSpacing.md),
          Row(
            children: <Widget>[
              Expanded(
                child: BkdTextField(
                  key: const Key('tier_search'),
                  controller: _search,
                  label: l10n.priceLists_itemHint,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _find(),
                ),
              ),
              const SizedBox(width: BkdSpacing.xs),
              BkdButton(
                label: l10n.common_searchHint,
                icon: Icons.search,
                variant: BkdButtonVariant.secondary,
                onPressed: _find,
              ),
            ],
          ),
          if (_searching)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: BkdSpacing.sm),
              child: LinearProgressIndicator(),
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: BkdSpacing.sm),
              child: Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            ),
          for (final item in _items)
            Padding(
              padding: const EdgeInsets.only(top: BkdSpacing.xxs),
              child: BkdCard(
                key: Key('tier_item_${item.itemId}'),
                padding: EdgeInsets.zero,
                child: BkdListTile(
                  title: item.label,
                  subtitle: item.sku,
                  trailing: item.itemId == _item?.itemId
                      ? const Icon(Icons.check_circle_outline)
                      : null,
                  onTap: () => setState(() => _item = item),
                ),
              ),
            ),
          if (_item != null) ...<Widget>[
            const SizedBox(height: BkdSpacing.md),
            Text('${l10n.priceLists_item}: ${_item!.label}', style: theme.textTheme.bodyMedium),
            const SizedBox(height: BkdSpacing.sm),
            BkdSegmentedSwitch<String>(
              segments: <BkdSegment<String>>[
                for (final code in currencies) BkdSegment<String>(value: code, label: code),
              ],
              selected: currency,
              onChanged: (value) => setState(() => _currency = value),
            ),
            const SizedBox(height: BkdSpacing.sm),
            BkdTextField(
              key: const Key('tier_min_qty'),
              controller: _minQty,
              label: l10n.priceLists_minQty,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                LengthLimitingTextInputFormatter(19),
              ],
            ),
            const SizedBox(height: BkdSpacing.sm),
            BkdTextField(
              key: const Key('tier_unit_price'),
              controller: _unitPrice,
              label: l10n.priceLists_unitPrice,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                LengthLimitingTextInputFormatter(19),
              ],
            ),
            const SizedBox(height: BkdSpacing.md),
            BkdButton(
              key: const Key('tier_save'),
              label: l10n.priceLists_save,
              icon: Icons.check,
              expand: true,
              loading: _saving,
              onPressed: _save,
            ),
          ],
        ],
      ),
    );
  }

  /// The deployment's currencies; the base first.
  List<String> _currencies(WidgetRef ref) {
    final SystemConfig? config = switch (ref.watch(systemConfigProvider)) {
      AsyncData<SystemConfig>(:final value) => value,
      _ => null,
    };
    final List<String> currencies = config?.currencies ?? const <String>['SYP', 'USD'];
    return currencies.isEmpty ? const <String>['SYP'] : currencies;
  }

  Future<void> _find() async {
    final String term = _search.text.trim();
    if (term.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _searching = true;
      _error = null;
    });
    try {
      final CataloguePage page = await ref
          .read(catalogueRepositoryProvider)
          .list(search: term, limit: 20);
      if (!mounted) return;
      setState(() {
        _searching = false;
        _items = page.items;
        _error = page.items.isEmpty ? l10n.priceLists_noItem : null;
      });
    } on ForbiddenFailure {
      if (!mounted) return;
      setState(() {
        _searching = false;
        _error = l10n.priceLists_catalogueForbidden;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _searching = false;
        _error = error is AppFailure && error.message != null
            ? error.message!
            : l10n.error_unexpected;
      });
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final CatalogueItem? item = _item;
    if (item == null) return;
    final String minQty = _minQty.text.trim().isEmpty ? '1' : _minQty.text.trim();
    final String price = _unitPrice.text.trim();
    final bool validQty = RegExp(r'^\d{1,15}(\.\d{1,3})?$').hasMatch(minQty);
    final bool validPrice = RegExp(r'^\d{1,12}(\.\d{1,6})?$').hasMatch(price);
    if (!validQty || !validPrice) {
      setState(() => _error = validQty ? l10n.priceLists_fieldPrice : l10n.priceLists_fieldQty);
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(priceListsRepositoryProvider).upsertItems(
        widget.list.priceListId,
        <PriceListItemInput>[
          PriceListItemInput(
            itemId: item.itemId,
            currency: _currency ?? _currencies(ref).first,
            minQty: Quantity.parse(minQty),
            unitPrice: UnitPrice.parse(price, _currency ?? _currencies(ref).first),
          ),
        ],
        idempotencyKey: _keys.newKey(),
      );
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.priceLists_tierSaved);
      ref.invalidate(priceListProvider(widget.list.priceListId));
      Navigator.of(context).pop();
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      BkdSnackBars.error(
        context,
        error is AppFailure && error.message != null ? error.message! : l10n.error_unexpected,
      );
    }
  }
}
