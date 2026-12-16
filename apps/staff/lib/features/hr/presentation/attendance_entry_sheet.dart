import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../domain/attendance.dart';
import '../domain/worker.dart';
import 'hr_labels.dart';

/// The status, overtime and note sheet for one worker; pops with the entry.
class AttendanceEntrySheet extends StatefulWidget {
  const AttendanceEntrySheet({
    super.key,
    required this.worker,
    required this.initialStatus,
    required this.initialOvertime,
    required this.initialNote,
    this.note,
  });

  final Worker worker;
  final AttendanceStatus initialStatus;
  final String initialOvertime;
  final String initialNote;
  final String? note;

  @override
  State<AttendanceEntrySheet> createState() => _AttendanceEntrySheetState();
}

class _AttendanceEntrySheetState extends State<AttendanceEntrySheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _overtime = TextEditingController(text: widget.initialOvertime);
  late final TextEditingController _note = TextEditingController(text: widget.initialNote);
  late AttendanceStatus _status = widget.initialStatus;

  @override
  void dispose() {
    _overtime.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final String? note = widget.note;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(BkdSpacing.md),
            children: <Widget>[
              BkdSectionHeader(title: widget.worker.fullName),
              if (note != null) ...<Widget>[
                const SizedBox(height: BkdSpacing.xs),
                Text(note, style: Theme.of(context).textTheme.bodySmall),
              ],
              const SizedBox(height: BkdSpacing.sm),
              Text(l10n.attendance_status, style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: BkdSpacing.xs),
              Wrap(
                spacing: BkdSpacing.xxs,
                runSpacing: BkdSpacing.xxs,
                children: <Widget>[
                  for (final option in AttendanceStatus.values)
                    ChoiceChip(
                      key: Key('attendance_sheet_status_${option.wireName}'),
                      label: Text(attendanceStatusLabel(l10n, option)),
                      selected: _status == option,
                      onSelected: (_) => setState(() => _status = option),
                    ),
                ],
              ),
              const SizedBox(height: BkdSpacing.sm),
              BkdNumericField(
                key: const Key('attendance_sheet_overtime'),
                controller: _overtime,
                label: l10n.attendance_overtime,
                kind: BkdNumericKind.quantity,
                validator: _validateOvertime,
              ),
              const SizedBox(height: BkdSpacing.sm),
              BkdTextField(
                key: const Key('attendance_sheet_note'),
                controller: _note,
                label: l10n.attendance_note,
                maxLines: 3,
                minLines: 1,
                inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(2000)],
              ),
              const SizedBox(height: BkdSpacing.lg),
              BkdButton(
                key: const Key('attendance_sheet_save'),
                label: l10n.common_actionSave,
                icon: Icons.check,
                expand: true,
                onPressed: _save,
              ),
              const SizedBox(height: BkdSpacing.xs),
              BkdButton(
                label: l10n.common_actionCancel,
                variant: BkdButtonVariant.secondary,
                expand: true,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String? _validateOvertime(String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    if (!RegExp(r'^\d{1,3}(\.\d{1,2})?$').hasMatch(text)) {
      return AppLocalizations.of(context).attendance_overtimeInvalid;
    }
    return null;
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final String overtime = _overtime.text.trim();
    final String note = _note.text.trim();
    Navigator.of(context).pop(
      AttendanceDraftEntry(
        status: _status,
        overtimeHours: overtime.isEmpty ? null : overtime,
        note: note.isEmpty ? null : note,
      ),
    );
  }
}
