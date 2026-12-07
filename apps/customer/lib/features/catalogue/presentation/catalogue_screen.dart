import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

/// The catalogue branch of the shell. C1 replaces the placeholder with the
/// searchable, priced list.
class CatalogueScreen extends StatelessWidget {
  const CatalogueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.nav_catalogue)),
      body: BkdEmptyState(
        icon: Icons.storefront_outlined,
        title: l10n.nav_catalogue,
        message: l10n.catalogue_placeholder,
      ),
    );
  }
}
