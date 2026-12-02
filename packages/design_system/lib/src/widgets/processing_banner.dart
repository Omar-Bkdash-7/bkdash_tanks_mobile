import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

import '../tokens/bkd_colors.dart';
import '../tokens/bkd_tokens.dart';

/// A banner for a saga that is still processing; it can poll or be retried.
class BkdProcessingBanner extends StatelessWidget {
  const BkdProcessingBanner({super.key, required this.message, this.onRetry, this.progress});

  final String message;
  final VoidCallback? onRetry;

  /// A 0..1 progress value, or null for an indeterminate spinner.
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = BkdColors.of(context);

    return Container(
      padding: const EdgeInsets.all(BkdSpacing.sm),
      decoration: BoxDecoration(
        color: colors.processingContainer,
        borderRadius: BkdRadii.mdAll,
        border: Border.all(color: colors.processing.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              value: progress,
              color: colors.processing,
            ),
          ),
          const SizedBox(width: BkdSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(color: colors.onProcessingContainer),
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(width: BkdSpacing.xs),
            TextButton(
              onPressed: onRetry,
              child: Text(AppLocalizations.of(context).common_actionRetry),
            ),
          ],
        ],
      ),
    );
  }
}
