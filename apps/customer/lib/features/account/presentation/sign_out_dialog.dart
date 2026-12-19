import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/session_cleanup.dart';

/// Asks before the session is ended; true only when the destructive action was
/// chosen.
///
/// Design/04 makes logout a local promise (the wipe happens even if the server
/// call fails), so it is worth one deliberate tap: a distracted customer must
/// not lose the session — and the data saved for it — by brushing the button.
Future<bool> confirmSignOut(BuildContext context) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      final ThemeData theme = Theme.of(dialogContext);
      return AlertDialog(
        key: const Key('sign_out_dialog'),
        title: Text(l10n.account_sign_out_confirm_title),
        content: Text(l10n.account_sign_out_confirm_body),
        actions: <Widget>[
          TextButton(
            key: const Key('sign_out_cancel'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.common_actionCancel),
          ),
          TextButton(
            key: const Key('sign_out_confirm'),
            style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.account_sign_out),
          ),
        ],
      );
    },
  );
  return confirmed ?? false;
}

/// Confirms and ends the local session, for screens that only offer sign-out as
/// an exit from a state they cannot change themselves.
Future<void> signOutAfterConfirm(BuildContext context, WidgetRef ref) async {
  if (!await confirmSignOut(context) || !context.mounted) return;
  await ref.read(sessionSignOutProvider).run();
}
