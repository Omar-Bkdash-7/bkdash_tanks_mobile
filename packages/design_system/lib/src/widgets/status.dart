import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

import '../tokens/bkd_colors.dart';
import '../tokens/bkd_tokens.dart';

/// The document states the business uses; the label is localised by the caller.
enum BkdDocumentStatus {
  draft,
  pending,
  processing,
  approved,
  completed,
  cancelled,
  rejected,
  voided,
}

extension BkdDocumentStatusX on BkdDocumentStatus {
  BkdTone get tone => switch (this) {
    BkdDocumentStatus.draft || BkdDocumentStatus.voided => BkdTone.neutral,
    BkdDocumentStatus.pending => BkdTone.warning,
    BkdDocumentStatus.processing => BkdTone.processing,
    BkdDocumentStatus.approved || BkdDocumentStatus.completed => BkdTone.success,
    BkdDocumentStatus.cancelled || BkdDocumentStatus.rejected => BkdTone.danger,
  };

  IconData get icon => switch (this) {
    BkdDocumentStatus.draft => Icons.edit_note,
    BkdDocumentStatus.pending => Icons.schedule,
    BkdDocumentStatus.processing => Icons.sync,
    BkdDocumentStatus.approved => Icons.check_circle_outline,
    BkdDocumentStatus.completed => Icons.task_alt,
    BkdDocumentStatus.cancelled => Icons.cancel_outlined,
    BkdDocumentStatus.rejected => Icons.block,
    BkdDocumentStatus.voided => Icons.remove_circle_outline,
  };
}

/// A status pill: colour, icon and text together, never colour alone.
class BkdStatusChip extends StatelessWidget {
  const BkdStatusChip({super.key, required this.label, required this.tone, this.icon});

  factory BkdStatusChip.forStatus(BkdDocumentStatus status, {Key? key, required String label}) {
    return BkdStatusChip(key: key, label: label, tone: status.tone, icon: status.icon);
  }

  final String label;
  final BkdTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = BkdColors.of(context).tone(tone, theme.colorScheme);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: BkdSpacing.sm, vertical: 3),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.border.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon ?? Icons.circle, size: 14, color: colors.foreground),
          const SizedBox(width: BkdSpacing.xxs),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                color: colors.foreground,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// How a timeline step reads: already happened, the current step, or waiting.
enum BkdTimelineStepState { done, current, pending }

/// One row of a [BkdDocumentTimeline].
@immutable
final class BkdTimelineStep {
  const BkdTimelineStep({
    required this.label,
    this.timestamp,
    this.note,
    this.state = BkdTimelineStepState.pending,
  });

  final String label;
  final String? timestamp;
  final String? note;
  final BkdTimelineStepState state;
}

/// The audit trail of a document: done, current and pending steps.
class BkdDocumentTimeline extends StatelessWidget {
  const BkdDocumentTimeline({super.key, required this.steps});

  final List<BkdTimelineStep> steps;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var index = 0; index < steps.length; index++)
          _TimelineRow(step: steps[index], isLast: index == steps.length - 1),
      ],
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.step, required this.isLast});

  final BkdTimelineStep step;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tone = switch (step.state) {
      BkdTimelineStepState.done => BkdTone.success,
      BkdTimelineStepState.current => BkdTone.info,
      BkdTimelineStepState.pending => BkdTone.neutral,
    };
    final colors = BkdColors.of(context).tone(tone, scheme);
    final stateLabel = switch (step.state) {
      BkdTimelineStepState.done => l10n.document_timelineDone,
      BkdTimelineStepState.current => l10n.document_timelineCurrent,
      BkdTimelineStepState.pending => l10n.document_timelinePending,
    };

    // The dot carries the state visually; a screen reader hears the state word
    // together with the step, timestamp and note instead of a bare label.
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                _TimelineDot(state: step.state, colors: colors, semanticLabel: stateLabel),
                if (!isLast) Container(width: 2, height: 40, color: scheme.outlineVariant),
              ],
            ),
          ),
          const SizedBox(width: BkdSpacing.sm),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : BkdSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.label,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: step.state == BkdTimelineStepState.pending
                          ? scheme.onSurfaceVariant
                          : scheme.onSurface,
                    ),
                  ),
                  if (step.timestamp != null) ...[
                    const SizedBox(height: BkdSpacing.xxs),
                    Text(
                      step.timestamp!,
                      style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                  if (step.note != null) ...[
                    const SizedBox(height: BkdSpacing.xxs),
                    Text(step.note!, style: theme.textTheme.bodySmall),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineDot extends StatelessWidget {
  const _TimelineDot({required this.state, required this.colors, required this.semanticLabel});

  final BkdTimelineStepState state;
  final BkdToneColors colors;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final icon = switch (state) {
      BkdTimelineStepState.done => Icons.check,
      BkdTimelineStepState.current => Icons.circle,
      BkdTimelineStepState.pending => Icons.circle_outlined,
    };

    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: state == BkdTimelineStepState.pending ? Colors.transparent : colors.background,
        border: Border.all(
          color: colors.border,
          width: state == BkdTimelineStepState.current ? 2 : 1,
        ),
      ),
      child: Icon(
        icon,
        size: state == BkdTimelineStepState.current ? 8 : 14,
        color: colors.foreground,
        semanticLabel: semanticLabel,
      ),
    );
  }
}
