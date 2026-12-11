import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/formatting.dart';
import '../domain/catalog_item.dart';

/// The availability the factory last reported, as information only.
///
/// A null availability is "inventory does not know", never "out of stock": the
/// list and the detail screen must not turn an inventory outage into an empty
/// shelf (design/03).
class CatalogueAvailabilityBadge extends ConsumerWidget {
  const CatalogueAvailabilityBadge({super.key, required this.availability});

  final CatalogAvailability? availability;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final formatter = ref.watch(moneyFormatterProvider);

    final _Badge badge = switch (availability) {
      null => _Badge(
        label: l10n.catalogue_availabilityUnknown,
        tone: BkdTone.neutral,
        icon: Icons.help_outline,
      ),
      final CatalogAvailability stock when stock.isAvailable => _Badge(
        label: l10n.catalogue_available(formatter.formatQuantity(stock.available)),
        tone: BkdTone.success,
        icon: Icons.inventory_2_outlined,
      ),
      _ => _Badge(
        label: l10n.catalogue_outOfStock,
        tone: BkdTone.danger,
        icon: Icons.remove_shopping_cart_outlined,
      ),
    };

    return BkdBadge(label: badge.label, tone: badge.tone, icon: badge.icon);
  }
}

/// The three availability states as one value, so the switch above is total.
final class _Badge {
  const _Badge({required this.label, required this.tone, required this.icon});

  final String label;
  final BkdTone tone;
  final IconData icon;
}
