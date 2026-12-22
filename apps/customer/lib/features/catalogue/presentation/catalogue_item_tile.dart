import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/formatting.dart';
import '../domain/catalog_item.dart';
import 'catalogue_availability_badge.dart';

/// One priced row of the catalogue.
///
/// Everything the list promises is here: the SKU, the availability the factory
/// last reported (information, never a promise — design/03), the "from" price
/// of the first tier and the hint that more breaks exist.
class CatalogueItemTile extends ConsumerWidget {
  const CatalogueItemTile({super.key, required this.item, this.onTap});

  final CatalogItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final MoneyScale scale = ref.watch(moneyScaleProvider);
    final MoneyFormatter formatter = ref.watch(moneyFormatterProvider);
    final String price = formatter.format(Money(item.unitPrice.value, item.currency, scale));
    final CatalogAvailability? availability = item.availability;

    return BkdCard(
      onTap: onTap,
      semanticLabel: item.name,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (item.imageUrl != null) ...<Widget>[
                BkdItemImage(
                  key: Key('catalogue_item_image_${item.id}'),
                  url: item.imageUrl,
                  size: 56,
                  semanticLabel: item.name,
                ),
                const SizedBox(width: BkdSpacing.sm),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      item.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: BkdSpacing.xxs),
                    Text(
                      item.sku,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: BkdSpacing.sm),
              CatalogueAvailabilityBadge(availability: availability),
            ],
          ),
          const SizedBox(height: BkdSpacing.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      item.tiers.length > 1
                          ? l10n.catalogue_fromPrice('$price ${item.currency}')
                          : '$price ${item.currency}',
                      style: BkdTextStyles.of(context).numericMedium,
                    ),
                    if (item.tiers.length > 1)
                      Text(
                        l10n.catalogue_tierTitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              // C5.1: "forward" is `chevron_right` in both directions. The
              // glyph carries `matchTextDirection`, so the framework mirrors it
              // in Arabic; choosing `chevron_left` for RTL flipped it twice and
              // pointed the row the wrong way.
              Icon(Icons.chevron_right, color: theme.colorScheme.onSurfaceVariant),
            ],
          ),
        ],
      ),
    );
  }
}
