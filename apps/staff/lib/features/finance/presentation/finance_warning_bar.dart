import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter/material.dart';

/// The server's `X-Rate-Deviation-Warning` sentence (or a rate notice) as a
/// non-blocking bar. The screen never invents a threshold: whatever comes
/// from the gateway is rendered as given.
final class FinanceWarningBar extends StatelessWidget {
  const FinanceWarningBar({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final BkdColors colors = BkdColors.of(context);
    return Container(
      padding: const EdgeInsets.all(BkdSpacing.sm),
      decoration: BoxDecoration(
        color: colors.warningContainer,
        borderRadius: BkdRadii.mdAll,
        border: Border.all(color: colors.warning.withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.warning_amber_rounded, size: 20, color: colors.onWarningContainer),
          const SizedBox(width: BkdSpacing.xs),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(color: colors.onWarningContainer),
            ),
          ),
        ],
      ),
    );
  }
}
