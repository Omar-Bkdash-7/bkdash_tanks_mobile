import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/sign_out.dart';

/// Confirms and performs the one destructive action every staff screen offers.
///
/// Signing out is reversible only through a new email code, so it asks first;
/// the confirmation is local to the app, not a server round trip.
Future<void> confirmStaffSignOut(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.staff_sign_out_confirm_title),
      content: Text(l10n.staff_sign_out_confirm_body),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.common_actionCancel),
        ),
        TextButton(
          key: const Key('confirm_sign_out'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.staff_sign_out),
        ),
      ],
    ),
  );

  if (confirmed == true) await signOutStaff(ref);
}
