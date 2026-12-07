import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter/material.dart';

/// One explanation screen of the account gate.
///
/// Preparing, Pending, Blocked and the load failure differ in copy and in
/// whether work is still happening, not in layout; the redirect chooses among
/// them from `/me`.
class AccountGateScreen extends StatelessWidget {
  const AccountGateScreen({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.showProgress = false,
    this.actionLabel,
    this.onAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
  });

  final IconData icon;
  final String title;
  final String message;

  /// A spinner above the icon while the server is still provisioning.
  final bool showProgress;

  final String? actionLabel;
  final VoidCallback? onAction;

  /// The quieter exit, such as Sign out under a retry.
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(BkdSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (showProgress) ...<Widget>[
                    const SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(height: BkdSpacing.lg),
                  ],
                  Icon(icon, size: 44, color: theme.colorScheme.primary),
                  const SizedBox(height: BkdSpacing.md),
                  Text(title, style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
                  const SizedBox(height: BkdSpacing.xs),
                  Text(
                    message,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (actionLabel != null && onAction != null) ...<Widget>[
                    const SizedBox(height: BkdSpacing.lg),
                    BkdButton(
                      label: actionLabel!,
                      variant: BkdButtonVariant.secondary,
                      onPressed: onAction,
                    ),
                  ],
                  if (secondaryActionLabel != null && onSecondaryAction != null) ...<Widget>[
                    const SizedBox(height: BkdSpacing.sm),
                    TextButton(onPressed: onSecondaryAction, child: Text(secondaryActionLabel!)),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
