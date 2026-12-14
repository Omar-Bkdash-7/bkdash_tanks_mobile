import 'dart:async';

import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../account/application/account_controller.dart';
import '../../account/domain/account_state.dart';
import 'gate_screen.dart';

/// The registration was accepted but the sales customer does not exist yet.
///
/// The controller polls with a bounded backoff. While the budget lasts this is
/// a spinner; when it is spent the screen says so and offers a retry instead
/// of spinning forever. A retry starts a fresh budget, so a customer returning
/// after the window is not stuck.
class PreparingScreen extends ConsumerWidget {
  const PreparingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final AccountState? account = ref.watch(accountProfileProvider).value;
    final bool timedOut = account is AccountLoaded && account.provisioningTimedOut;

    return AccountGateScreen(
      key: const Key('gate_preparing'),
      icon: Icons.hourglass_top,
      title: l10n.gate_preparing_title,
      message: timedOut ? l10n.gate_preparing_timeout_body : l10n.gate_preparing_body,
      showProgress: !timedOut,
      actionLabel: timedOut ? l10n.common_actionRetry : l10n.gate_check_again,
      onAction: () => unawaited(ref.read(accountProfileProvider.notifier).refresh()),
    );
  }
}
