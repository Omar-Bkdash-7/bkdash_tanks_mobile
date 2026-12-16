import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

import '../application/attendance_controller.dart';
import '../domain/attendance.dart';
import '../domain/worker.dart';
import 'hr_labels.dart';

/// The day's counts by status and unmarked.
final class AttendanceSummaryStrip extends StatelessWidget {
  const AttendanceSummaryStrip({super.key, required this.state});

  final AttendanceState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BkdCard(
      padding: const EdgeInsets.symmetric(horizontal: BkdSpacing.sm, vertical: BkdSpacing.sm),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _SummaryCell(
              key: const Key('attendance_summary_present'),
              label: l10n.attendance_summaryPresent,
              value: state.presentCount,
              tone: BkdTone.success,
            ),
          ),
          Expanded(
            child: _SummaryCell(
              key: const Key('attendance_summary_absent'),
              label: l10n.attendance_summaryAbsent,
              value: state.absentCount,
              tone: BkdTone.danger,
            ),
          ),
          Expanded(
            child: _SummaryCell(
              key: const Key('attendance_summary_other'),
              label: l10n.attendance_summaryOther,
              value: state.otherCount,
              tone: BkdTone.info,
            ),
          ),
          Expanded(
            child: _SummaryCell(
              key: const Key('attendance_summary_unmarked'),
              label: l10n.attendance_summaryUnmarked,
              value: state.unmarkedCount,
              tone: BkdTone.neutral,
            ),
          ),
        ],
      ),
    );
  }
}

final class _SummaryCell extends StatelessWidget {
  const _SummaryCell({super.key, required this.label, required this.value, required this.tone});

  final String label;
  final int value;
  final BkdTone tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = BkdColors.of(context).tone(tone, theme.colorScheme);
    return Column(
      children: <Widget>[
        Text(
          value.toString(),
          style: theme.textTheme.titleMedium?.copyWith(
            color: colors.foreground,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}

/// One worker's roll-call card: current mark, extras and the write actions.
final class AttendanceWorkerCard extends StatelessWidget {
  const AttendanceWorkerCard({
    super.key,
    required this.worker,
    required this.state,
    required this.controller,
    required this.canWrite,
    required this.onDetails,
    required this.onSaveOne,
    required this.onCorrect,
  });

  final Worker worker;
  final AttendanceState state;
  final AttendanceController controller;
  final bool canWrite;
  final VoidCallback onDetails;
  final ValueChanged<AttendanceDraftEntry> onSaveOne;
  final VoidCallback onCorrect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final AttendanceMarked? recorded = state.recordedFor(worker.workerId);
    final AttendanceDraftEntry? entry = state.entryFor(worker.workerId);
    final AttendanceStatus? status = recorded?.status ?? entry?.status;
    final String overtime = recorded?.overtimeHours ?? entry?.overtimeHours ?? '';
    final String? note = recorded?.note ?? entry?.note;
    final List<String> extras = <String>[
      if (overtime.isNotEmpty && overtime != '0') l10n.attendance_overtimeShort(overtime),
      if (note != null && note.trim().isNotEmpty) note.trim(),
    ];

    return BkdCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(worker.fullName, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 2),
                    Text(
                      '${worker.code}${worker.jobTitle == null ? '' : ' · ${worker.jobTitle}'}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (recorded != null) ...<Widget>[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    BkdStatusChip(
                      label: attendanceStatusLabel(l10n, recorded.status),
                      tone: attendanceStatusTone(recorded.status),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.attendance_recorded,
                      key: Key('attendance_recorded_${worker.workerId}'),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ] else if (status != null)
                BkdStatusChip(
                  label: attendanceStatusLabel(l10n, status),
                  tone: attendanceStatusTone(status),
                ),
            ],
          ),
          if (extras.isNotEmpty) ...<Widget>[
            const SizedBox(height: BkdSpacing.xs),
            Text(extras.join(' · '), style: theme.textTheme.bodySmall),
          ],
          if (!canWrite) ...<Widget>[
            if (recorded == null && status == null)
              Padding(
                padding: const EdgeInsets.only(top: BkdSpacing.xs),
                child: Text(
                  l10n.attendance_summaryUnmarked,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
          ] else if (recorded == null) ...<Widget>[
            const SizedBox(height: BkdSpacing.xs),
            Wrap(
              spacing: BkdSpacing.xxs,
              runSpacing: BkdSpacing.xxs,
              children: <Widget>[
                for (final option in AttendanceStatus.values)
                  ChoiceChip(
                    key: Key('attendance_${worker.workerId}_${option.wireName}'),
                    label: Text(attendanceStatusLabel(l10n, option)),
                    selected: entry?.status == option,
                    onSelected: state.saving
                        ? null
                        : (_) => controller.setStatus(worker.workerId, option),
                  ),
              ],
            ),
            const SizedBox(height: BkdSpacing.xxs),
            Row(
              children: <Widget>[
                TextButton.icon(
                  key: Key('attendance_details_${worker.workerId}'),
                  onPressed: state.saving ? null : onDetails,
                  icon: const Icon(Icons.edit_note_outlined),
                  label: Text(l10n.attendance_details),
                ),
                const Spacer(),
                if (entry != null)
                  TextButton.icon(
                    key: Key('attendance_save_one_${worker.workerId}'),
                    onPressed: state.saving ? null : () => onSaveOne(entry),
                    icon: const Icon(Icons.person_add_alt_outlined),
                    label: Text(l10n.attendance_saveOne),
                  ),
              ],
            ),
          ] else
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: Key('attendance_correct_${worker.workerId}'),
                onPressed: state.saving ? null : onCorrect,
                icon: const Icon(Icons.edit_outlined),
                label: Text(l10n.attendance_correct),
              ),
            ),
        ],
      ),
    );
  }
}
