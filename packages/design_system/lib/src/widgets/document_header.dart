import 'package:flutter/material.dart';

import '../tokens/bkd_colors.dart';
import '../tokens/bkd_tokens.dart';
import '../tokens/bkd_typography.dart';
import 'badges.dart';
import 'status.dart';
import 'surfaces.dart';

/// The number, status and version of a document, in one place.
class BkdDocumentHeader extends StatelessWidget {
  const BkdDocumentHeader({
    super.key,
    required this.number,
    required this.status,
    required this.statusLabel,
    this.title,
    this.version,
    this.trailing,
  });

  final String number;
  final BkdDocumentStatus status;
  final String statusLabel;
  final String? title;
  final int? version;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final styles = BkdTextStyles.of(context);

    return BkdCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Text(title!, style: theme.textTheme.titleLarge),
            const SizedBox(height: BkdSpacing.xxs),
          ],
          // A document number is one identifier: it gets the full width on one
          // line, at the numeric size that still fits at 1.3× text. Sharing the
          // row with the chip truncated it to `INV-2026-00…` on a phone.
          Text(number, maxLines: 1, overflow: TextOverflow.ellipsis, style: styles.numericMedium),
          const SizedBox(height: BkdSpacing.sm),
          // A wrap, not a row: at 2.0× text the chip, the version and the
          // currency together are wider than a 320 dp phone, and a Row would
          // clip the last one instead of moving it to the next line.
          Wrap(
            spacing: BkdSpacing.xs,
            runSpacing: BkdSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              BkdStatusChip.forStatus(status, label: statusLabel),
              if (version != null) BkdBadge(label: 'v$version', tone: BkdTone.neutral),
              ?trailing,
            ],
          ),
        ],
      ),
    );
  }
}
