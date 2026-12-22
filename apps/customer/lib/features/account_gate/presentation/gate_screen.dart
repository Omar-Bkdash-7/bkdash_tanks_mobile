import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

/// One explanation screen of the account gate.
///
/// Preparing, Pending, Blocked and the load failure differ in copy and in
/// whether work is still happening, not in layout; the redirect chooses among
/// them from `/me`. Pending and Blocked add a pull gesture and the configured
/// contact actions, so the screen owns the scroll view and the refresh
/// indicator rather than every caller rebuilding them.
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
    this.onRefresh,
    this.footer,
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

  /// Re-reads the gate on a pull; null keeps the screen a plain scroll view.
  final Future<void> Function()? onRefresh;

  /// Content under the actions, such as the deployment's contact links.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Widget content = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(BkdSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (showProgress) ...<Widget>[
                SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    semanticsLabel: AppLocalizations.of(context).common_loading,
                  ),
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
                  key: const Key('gate_action'),
                  label: actionLabel!,
                  variant: BkdButtonVariant.secondary,
                  onPressed: onAction,
                ),
              ],
              if (secondaryActionLabel != null && onSecondaryAction != null) ...<Widget>[
                const SizedBox(height: BkdSpacing.sm),
                TextButton(onPressed: onSecondaryAction, child: Text(secondaryActionLabel!)),
              ],
              if (footer != null) ...<Widget>[const SizedBox(height: BkdSpacing.sm), footer!],
            ],
          ),
        ),
      ),
    );

    final Widget scrollable = CustomScrollView(
      // A pull only makes sense where there is something to re-read; the
      // always-scrollable physics lets the gesture start even when the copy
      // fits on one screen.
      physics: onRefresh == null ? null : const AlwaysScrollableScrollPhysics(),
      slivers: <Widget>[SliverFillRemaining(hasScrollBody: false, child: content)],
    );

    return Scaffold(
      body: SafeArea(
        child: onRefresh == null
            ? scrollable
            : RefreshIndicator(onRefresh: onRefresh!, child: scrollable),
      ),
    );
  }
}
