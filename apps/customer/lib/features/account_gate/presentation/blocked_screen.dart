import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import 'gate_screen.dart';

/// The account is blocked. Signing out is the only action the app can offer;
/// the reason is the factory's conversation, not the app's.
class BlockedScreen extends ConsumerWidget {
  const BlockedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return AccountGateScreen(
      icon: Icons.block,
      title: l10n.gate_blocked_title,
      message: l10n.gate_blocked_body,
      actionLabel: l10n.account_sign_out,
      onAction: () => ref.read(authStackProvider).signOut(),
    );
  }
}
