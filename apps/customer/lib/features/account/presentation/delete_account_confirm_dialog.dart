import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

/// The final permanence question before the deletion call; true only when the
/// destructive action was chosen.
Future<bool> confirmAccountDeletion(BuildContext context) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      final ThemeData theme = Theme.of(dialogContext);
      return AlertDialog(
        key: const Key('delete_account_dialog'),
        title: Text(l10n.account_delete_confirm_title),
        content: Text(l10n.account_delete_confirm_body),
        actions: <Widget>[
          TextButton(
            key: const Key('delete_account_cancel'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.common_actionCancel),
          ),
          TextButton(
            key: const Key('delete_account_confirm'),
            style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.account_delete_confirm_action),
          ),
        ],
      );
    },
  );
  return confirmed ?? false;
}
