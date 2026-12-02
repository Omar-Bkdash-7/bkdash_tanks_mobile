import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

/// The snackbar policy: success is transient, errors stay until dismissed or
/// retried, and neither stacks on top of an older message.
abstract final class BkdSnackBars {
  static void success(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 3)));
  }

  static void info(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 4)));
  }

  static void error(BuildContext context, String message, {VoidCallback? onRetry}) {
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(days: 1),
          action: onRetry == null
              ? null
              : SnackBarAction(label: l10n.common_actionRetry, onPressed: onRetry),
        ),
      );
  }
}
