import 'dart:async';

import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../account/application/account_controller.dart';
import '../../account/application/session_cleanup.dart';
import '../../account/presentation/sign_out_dialog.dart';
import 'gate_screen.dart';

/// `/me` could not be read (network, server or an unreadable answer).
///
/// This is not a gate state: the account may be fine. Retrying is the first
/// action; signing out is the way out of a session that cannot load.
class AccountErrorScreen extends ConsumerWidget {
  const AccountErrorScreen({super.key});

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    if (!await confirmSignOut(context) || !context.mounted) return;
    await ref.read(sessionSignOutProvider).run();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return AccountGateScreen(
      icon: Icons.cloud_off,
      title: l10n.account_load_failed_title,
      message: l10n.account_load_failed_body,
      actionLabel: l10n.common_actionRetry,
      onAction: () => unawaited(ref.read(accountProfileProvider.notifier).refresh()),
      secondaryActionLabel: l10n.account_sign_out,
      onSecondaryAction: () => unawaited(_signOut(context, ref)),
    );
  }
}
