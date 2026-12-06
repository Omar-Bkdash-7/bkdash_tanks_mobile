import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

/// The statement branch of the shell; C4 adds the periods, balances and export.
class StatementScreen extends StatelessWidget {
  const StatementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.nav_statement)),
      body: BkdEmptyState(
        icon: Icons.account_balance_wallet_outlined,
        title: l10n.nav_statement,
        message: l10n.statement_placeholder,
      ),
    );
  }
}
