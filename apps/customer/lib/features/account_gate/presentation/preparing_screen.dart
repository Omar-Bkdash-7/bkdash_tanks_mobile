import 'dart:async';

import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../account/application/account_controller.dart';
import 'gate_screen.dart';

/// The registration was accepted but the sales customer does not exist yet.
///
/// The controller polls with a bounded backoff; this action runs one check
/// immediately, so a customer returning after the window is not stuck.
class PreparingScreen extends ConsumerWidget {
  const PreparingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return AccountGateScreen(
      icon: Icons.hourglass_top,
      title: l10n.gate_preparing_title,
      message: l10n.gate_preparing_body,
      showProgress: true,
      actionLabel: l10n.gate_check_again,
      onAction: () => unawaited(ref.read(accountProfileProvider.notifier).refresh()),
    );
  }
}
