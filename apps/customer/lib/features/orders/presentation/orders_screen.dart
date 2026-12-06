import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

/// The orders branch of the shell; C2 brings the list and the detail timeline.
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.nav_orders)),
      body: BkdEmptyState(
        icon: Icons.receipt_long_outlined,
        title: l10n.nav_orders,
        message: l10n.orders_placeholder,
      ),
    );
  }
}
