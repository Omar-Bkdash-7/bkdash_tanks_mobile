import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

/// The registration route of the map; C1 builds the form and its validation.
class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.auth_register_title)),
      body: BkdEmptyState(icon: Icons.person_add_alt_outlined, message: l10n.auth_coming_soon),
    );
  }
}
