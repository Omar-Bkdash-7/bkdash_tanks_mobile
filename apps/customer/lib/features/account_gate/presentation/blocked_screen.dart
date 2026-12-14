import 'dart:async';

import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../account/application/account_controller.dart';
import '../../account/application/session_cleanup.dart';
import '../../account/presentation/sign_out_dialog.dart';
import '../../support/presentation/support_contact_actions.dart';
import 'gate_screen.dart';

/// The account is blocked. The reason is the factory's conversation, not the
/// app's; signing out, asking again and the configured contact are the actions
/// the app can offer.
class BlockedScreen extends ConsumerWidget {
  const BlockedScreen({super.key});

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    if (!await confirmSignOut(context) || !context.mounted) return;
    await ref.read(sessionSignOutProvider).run();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return AccountGateScreen(
      key: const Key('gate_blocked'),
      icon: Icons.block,
      title: l10n.gate_blocked_title,
      message: l10n.gate_blocked_body,
      actionLabel: l10n.account_sign_out,
      onAction: () => unawaited(_signOut(context, ref)),
      secondaryActionLabel: l10n.gate_check_again,
      onSecondaryAction: () => unawaited(ref.read(accountProfileProvider.notifier).refresh()),
      onRefresh: () => ref.read(accountProfileProvider.notifier).refresh(),
      footer: const SupportContactActions(),
    );
  }
}
