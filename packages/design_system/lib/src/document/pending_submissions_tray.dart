import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

import '../tokens/bkd_colors.dart';
import '../tokens/bkd_tokens.dart';
import 'pending_submission.dart';

/// The unresolved money postings, with the three actions of design/08.
///
/// It is a list, not a screen: the More route and the confirm flow can embed
/// the same tray. Persistence belongs to the app; this widget only renders the
/// records and reports the user's choice.
class BkdPendingSubmissionsTray extends StatelessWidget {
  const BkdPendingSubmissionsTray({
    super.key,
    required this.items,
    this.onCheck,
    this.onRetry,
    this.onDiscard,
    this.checkingId,
    this.empty,
    this.padding = EdgeInsets.zero,
  });

  final List<BkdPendingSubmission> items;

  /// Runs a status check for one submission.
  final ValueChanged<BkdPendingSubmission>? onCheck;

  /// Retries the write with the stored key.
  final ValueChanged<BkdPendingSubmission>? onRetry;

  /// Removes the record after a check verified it is resolved.
  final ValueChanged<BkdPendingSubmission>? onDiscard;

  /// The submission whose status check is in flight.
  final String? checkingId;

  final Widget? empty;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    if (items.isEmpty) {
      return Padding(
        padding: padding,
        child:
            empty ??
            Center(
              child: Padding(
                padding: const EdgeInsets.all(BkdSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.inbox_outlined, size: 40, color: theme.colorScheme.onSurfaceVariant),
                    const SizedBox(height: BkdSpacing.sm),
                    Text(
                      l10n.document_pendingEmpty,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
      );
    }

    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var index = 0; index < items.length; index++) ...[
            BkdPendingSubmissionTile(
              submission: items[index],
              checking: checkingId == items[index].id,
              onCheck: onCheck,
              onRetry: onRetry,
              onDiscard: onDiscard,
            ),
            if (index != items.length - 1) const SizedBox(height: BkdSpacing.xs),
          ],
        ],
      ),
    );
  }
}

/// One pending submission: what it is, its key, and its three actions.
class BkdPendingSubmissionTile extends StatelessWidget {
  const BkdPendingSubmissionTile({
    super.key,
    required this.submission,
    this.checking = false,
    this.onCheck,
    this.onRetry,
    this.onDiscard,
  });

  final BkdPendingSubmission submission;
  final bool checking;
  final ValueChanged<BkdPendingSubmission>? onCheck;
  final ValueChanged<BkdPendingSubmission>? onRetry;
  final ValueChanged<BkdPendingSubmission>? onDiscard;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = BkdColors.of(context);
    final created = MaterialLocalizations.of(context)
        .formatShortDate(submission.createdAt.toLocal());
    final statusLabel = checking
        ? l10n.document_pendingChecking
        : submission.verified
        ? l10n.document_pendingVerified
        : l10n.document_pendingUnverified;

    return Container(
      padding: const EdgeInsets.all(BkdSpacing.sm),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BkdRadii.lgAll,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                container: true,
                liveRegion: true,
                label: statusLabel,
                child: ExcludeSemantics(
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: submission.verified
                          ? colors.successContainer
                          : colors.warningContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      submission.verified ? Icons.check : Icons.schedule,
                      size: 20,
                      color: submission.verified
                          ? colors.onSuccessContainer
                          : colors.onWarningContainer,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: BkdSpacing.sm),
              Expanded(
                child: MergeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(submission.title, style: theme.textTheme.titleSmall),
                      if (submission.subtitle != null)
                        Text(
                          submission.subtitle!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (submission.amountLabel != null) ...[
                const SizedBox(width: BkdSpacing.xs),
                Text(submission.amountLabel!, style: theme.textTheme.titleSmall),
              ],
            ],
          ),
          const SizedBox(height: BkdSpacing.xs),
          MergeSemantics(
            child: Wrap(
              spacing: BkdSpacing.xs,
              runSpacing: BkdSpacing.xxs,
              children: [
                Text(
                  '${l10n.document_pendingCreated} $created',
                  style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
                Text(
                  '${l10n.document_pendingKey} ${_shortKey(submission.idempotencyKey)}',
                  style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(height: BkdSpacing.xxs),
          Wrap(
            spacing: BkdSpacing.xxs,
            runSpacing: BkdSpacing.xxs,
            children: [
              TextButton(
                onPressed: checking || onCheck == null ? null : () => onCheck!(submission),
                child: checking
                    ? SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          semanticsLabel: l10n.document_pendingChecking,
                        ),
                      )
                    : Text(l10n.document_pendingCheck),
              ),
              TextButton(
                onPressed: onRetry == null ? null : () => onRetry!(submission),
                child: Text(l10n.document_pendingRetry),
              ),
              TextButton(
                onPressed: submission.verified && onDiscard != null
                    ? () => onDiscard!(submission)
                    : null,
                child: Text(l10n.document_pendingDiscard),
              ),
            ],
          ),
          if (!submission.verified)
            Text(
              l10n.document_pendingDiscardBlocked,
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
        ],
      ),
    );
  }

  static String _shortKey(String key) {
    if (key.length <= 12) return key;
    return '${key.substring(0, 8)}…';
  }
}
