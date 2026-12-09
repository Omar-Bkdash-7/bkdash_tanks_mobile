import 'dart:async';

import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/sign_out.dart';

/// The signed-in state of a customer account that opened the staff app.
///
/// The session is valid, so the router cannot treat this as a login failure;
/// the account is simply the wrong audience. Signing out is the only action.
class StaffOnlyScreen extends ConsumerWidget {
  const StaffOnlyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.staff_only_title)),
      body: SafeArea(
        child: BkdEmptyState(
          icon: Icons.badge_outlined,
          title: l10n.staff_only_title,
          message: l10n.staff_only_body,
          actionLabel: l10n.staff_sign_out,
          onAction: () => unawaited(signOutStaff(ref)),
        ),
      ),
    );
  }
}
