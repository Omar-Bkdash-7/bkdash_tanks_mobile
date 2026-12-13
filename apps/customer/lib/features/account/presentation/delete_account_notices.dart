import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

import '../application/delete_account_service.dart';

/// What deletion means, in the order a person needs it: what goes, what stays,
/// what ends, and when the factory will allow it.
class DeleteAccountExplanation extends StatelessWidget {
  const DeleteAccountExplanation({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    return BkdCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l10n.account_delete_intro, style: theme.textTheme.titleSmall),
          const SizedBox(height: BkdSpacing.sm),
          _Bullet(text: l10n.account_delete_profile),
          _Bullet(text: l10n.account_delete_history),
          _Bullet(text: l10n.account_delete_sessions),
          const SizedBox(height: BkdSpacing.sm),
          Text(
            l10n.account_delete_conditions,
            key: const Key('delete_account_conditions'),
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Icon(Icons.circle, size: 6, color: theme.colorScheme.primary),
          ),
          const SizedBox(width: BkdSpacing.xs),
          Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

/// Why the server refused the deletion, in the app's own words.
class DeleteAccountBlockedNotice extends StatelessWidget {
  const DeleteAccountBlockedNotice({super.key, required this.blocked});

  final AccountDeleteBlocked blocked;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final (String title, String body) = switch (blocked.reason) {
      DeleteAccountBlock.balanceNotZero => (
        l10n.account_delete_balance_title,
        l10n.account_delete_balance_body,
      ),
      DeleteAccountBlock.openOrders => (
        l10n.account_delete_orders_title,
        l10n.account_delete_orders_body,
      ),
      DeleteAccountBlock.staffAccount => (
        l10n.account_delete_staff_title,
        l10n.account_delete_staff_body,
      ),
    };
    final String? code = blocked.correlationId;

    return _Notice(
      key: const Key('delete_account_blocked'),
      icon: Icons.block,
      title: title,
      body: body,
      code: code,
    );
  }
}

/// What went wrong during the deletion, with the support code when the server
/// sent one.
class DeleteAccountFailureNotice extends StatelessWidget {
  const DeleteAccountFailureNotice({
    super.key,
    required this.failure,
    required this.title,
    required this.body,
  });

  final AppFailure failure;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return _Notice(
      key: const Key('delete_account_failure'),
      icon: Icons.error_outline,
      title: title,
      body: body,
      code: failure.correlationId,
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.code,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? code;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final String? supportCode = code;

    return Container(
      padding: const EdgeInsets.all(BkdSpacing.md),
      decoration: BoxDecoration(color: scheme.errorContainer, borderRadius: BkdRadii.mdAll),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, color: scheme.onErrorContainer),
              const SizedBox(width: BkdSpacing.xs),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(color: scheme.onErrorContainer),
                ),
              ),
            ],
          ),
          const SizedBox(height: BkdSpacing.xs),
          Text(body, style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onErrorContainer)),
          if (supportCode != null) ...<Widget>[
            const SizedBox(height: BkdSpacing.xs),
            Text(
              l10n.error_supportCode(supportCode),
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onErrorContainer),
            ),
          ],
        ],
      ),
    );
  }
}
