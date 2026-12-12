import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';

/// A deep link to `/otp` without the address the code belongs to.
class OtpMissingEmailScreen extends StatelessWidget {
  const OtpMissingEmailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.auth_otp_title)),
      body: BkdEmptyState(
        icon: Icons.alternate_email,
        message: l10n.auth_otp_missing_email,
        actionLabel: l10n.welcome_sign_in,
        onAction: () => context.go(AppRoutes.login),
      ),
    );
  }
}
