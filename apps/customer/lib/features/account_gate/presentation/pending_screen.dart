import 'dart:async';

import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../account/application/account_controller.dart';
import '../../support/presentation/support_contact_actions.dart';
import 'gate_screen.dart';

/// The account exists and waits for staff approval.
///
/// Approval happens outside the app, so a pull or “Check again” is how an open
/// screen learns about it without a restart. The contact actions are the way
/// to ask the factory about a review that takes longer.
class PendingScreen extends ConsumerWidget {
  const PendingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return AccountGateScreen(
      key: const Key('gate_pending'),
      icon: Icons.pending_actions,
      title: l10n.gate_pending_title,
      message: l10n.gate_pending_body,
      actionLabel: l10n.gate_check_again,
      onAction: () => unawaited(ref.read(accountProfileProvider.notifier).refresh()),
      onRefresh: () => ref.read(accountProfileProvider.notifier).refresh(),
      footer: const SupportContactActions(),
    );
  }
}
