import 'dart:async';

import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../../permissions/application/permissions_controller.dart';
import '../../sales/application/sales_config.dart';
import '../application/attendance_controller.dart';
import '../domain/attendance.dart';
import '../domain/worker.dart';
import 'attendance_entry_sheet.dart';
import 'attendance_views.dart';
import 'hr_form_support.dart';

/// The daily roll-call of S7.2.
///
/// The date navigator picks the work day, one tap marks a worker's status, and
/// the whole sheet is written in one all-or-nothing bulk call with an
/// idempotency key. Every mark is stored locally per date, so an interrupted
/// roll-call resumes. A recorded worker is never overwritten: the server
/// refuses a second record with 409 `duplicate_record`, and the correction path
/// maps that refusal.
class AttendanceScreen extends ConsumerStatefulWidget {
  const AttendanceScreen({super.key});

  @override
  ConsumerState<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends ConsumerState<AttendanceScreen> {
  /// Guards a dialog or a write so a double tap cannot open two intents.
  bool _handling = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final AttendanceState state = ref.watch(attendanceControllerProvider);
    final AttendanceController controller = ref.read(attendanceControllerProvider.notifier);
    final bool canRead = permissions?.can(Permission.hrRead) ?? false;
    final bool canWrite = permissions?.can(Permission.hrWrite) ?? false;
    final BusinessDate today = currentBusinessDate(ref.watch(clockProvider).now());
    final bool isToday = state.date.iso8601.compareTo(today.iso8601) >= 0;
    final bool busy = state.loading || state.saving;
    final bool offline = BkdOfflineScope.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.attendance_title),
        actions: <Widget>[
          if (canRead)
            IconButton(
              key: const Key('attendance_workers_button'),
              tooltip: l10n.hr_workers,
              icon: const Icon(Icons.badge_outlined),
              onPressed: () => context.push(AppRoutes.hr),
            ),
        ],
      ),
      bottomNavigationBar: canRead && canWrite && !state.forbidden && state.workers.isNotEmpty
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(BkdSpacing.md),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    BkdButton(
                      key: const Key('attendance_submit'),
                      label: l10n.attendance_submit,
                      icon: Icons.save_outlined,
                      expand: true,
                      loading: state.saving,
                      onPressed: state.saving || _handling || offline ? null : _submitBulk,
                    ),
                    if (offline) ...<Widget>[
                      const SizedBox(height: BkdSpacing.xs),
                      const BkdOfflineHint(),
                    ],
                  ],
                ),
              ),
            )
          : null,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    BkdSpacing.md,
                    BkdSpacing.xs,
                    BkdSpacing.md,
                    BkdSpacing.xs,
                  ),
                  child: Row(
                    children: <Widget>[
                      IconButton(
                        key: const Key('attendance_prev'),
                        tooltip: l10n.attendance_previousDay,
                        icon: const Icon(Icons.chevron_left),
                        onPressed: busy
                            ? null
                            : () => controller.changeDate(state.date.addDays(-1)),
                      ),
                      Expanded(
                        child: TextButton.icon(
                          key: const Key('attendance_date'),
                          onPressed: busy ? null : _pickDate,
                          icon: const Icon(Icons.event_outlined),
                          label: Text(state.date.iso8601),
                        ),
                      ),
                      IconButton(
                        key: const Key('attendance_next'),
                        tooltip: l10n.attendance_nextDay,
                        icon: const Icon(Icons.chevron_right),
                        onPressed: busy || isToday
                            ? null
                            : () => controller.changeDate(state.date.addDays(1)),
                      ),
                    ],
                  ),
                ),
                if (state.draftRestored)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      BkdSpacing.md,
                      0,
                      BkdSpacing.md,
                      BkdSpacing.xs,
                    ),
                    child: BkdCard(
                      child: Row(
                        key: const Key('attendance_draft_restored'),
                        children: <Widget>[
                          const Icon(Icons.restore),
                          const SizedBox(width: BkdSpacing.xs),
                          Expanded(child: Text(l10n.attendance_draftRestored)),
                        ],
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: BkdSpacing.md),
                  child: AttendanceSummaryStrip(state: state),
                ),
                if (!canWrite && canRead)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      BkdSpacing.md,
                      BkdSpacing.xs,
                      BkdSpacing.md,
                      0,
                    ),
                    child: Text(
                      l10n.attendance_readOnly,
                      key: const Key('attendance_read_only'),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                const SizedBox(height: BkdSpacing.xs),
                Expanded(
                  child: _buildBody(l10n, state, controller, canRead: canRead, canWrite: canWrite),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(
    AppLocalizations l10n,
    AttendanceState state,
    AttendanceController controller, {
    required bool canRead,
    required bool canWrite,
  }) {
    if (!canRead || state.forbidden) {
      return const SingleChildScrollView(child: BkdForbiddenState());
    }
    if (state.loading) return const BkdSkeletonList(itemCount: 5);
    final AppFailure? failure = state.failure;
    if (failure != null) {
      if (failure is NetworkFailure) return BkdOfflineState(onRetry: controller.refresh);
      return SingleChildScrollView(
        child: BkdErrorState(
          message: ErrorMessageResolver(l10n).forFailure(failure, includeSupportCode: false),
          supportCode: failure.correlationId,
          onRetry: controller.refresh,
        ),
      );
    }
    if (state.workers.isEmpty) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(BkdSpacing.md),
        child: BkdEmptyState(
          title: l10n.attendance_empty,
          message: l10n.attendance_emptyBody,
          icon: Icons.group_off_outlined,
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(BkdSpacing.md, 0, BkdSpacing.md, BkdSpacing.xl),
      children: <Widget>[
        for (final worker in state.workers)
          Padding(
            padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
            child: AttendanceWorkerCard(
              worker: worker,
              state: state,
              controller: controller,
              canWrite: canWrite && !_handling,
              onDetails: () => _editDetails(worker),
              onSaveOne: (entry) => _recordOne(worker, entry),
              onCorrect: () => _correct(worker),
            ),
          ),
      ],
    );
  }

  Future<void> _pickDate() async {
    final BusinessDate today = currentBusinessDate(ref.read(clockProvider).now());
    final BusinessDate current = ref.read(attendanceControllerProvider).date;
    final BusinessDate? picked = await pickHrDate(
      context,
      initialDate: current,
      firstDate: BusinessDate(2020, 1, 1),
      lastDate: today,
      today: today,
    );
    if (picked == null || !mounted) return;
    ref.read(attendanceControllerProvider.notifier).changeDate(picked);
  }

  Future<void> _editDetails(Worker worker) async {
    final AttendanceState state = ref.read(attendanceControllerProvider);
    final AttendanceMarked? recorded = state.recordedFor(worker.workerId);
    final AttendanceDraftEntry? entry = state.entryFor(worker.workerId);
    final AttendanceStatus status = recorded?.status ?? entry?.status ?? AttendanceStatus.present;
    final String overtime = recorded?.overtimeHours ?? entry?.overtimeHours ?? '';
    final String note = recorded?.note ?? entry?.note ?? '';
    final AttendanceDraftEntry? result = await showBkdBottomSheet<AttendanceDraftEntry>(
      context: context,
      builder: (context) => AttendanceEntrySheet(
        worker: worker,
        initialStatus: status,
        initialOvertime: overtime == '0' ? '' : overtime,
        initialNote: note,
      ),
    );
    if (result == null || !mounted) return;
    ref.read(attendanceControllerProvider.notifier).setEntry(worker.workerId, result);
    if (recorded != null) {
      unawaited(_recordOne(worker, result));
    }
  }

  Future<void> _correct(Worker worker) async {
    final AttendanceState state = ref.read(attendanceControllerProvider);
    final AttendanceMarked? recorded = state.recordedFor(worker.workerId);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AttendanceDraftEntry? result = await showBkdBottomSheet<AttendanceDraftEntry>(
      context: context,
      builder: (context) => AttendanceEntrySheet(
        worker: worker,
        initialStatus: recorded?.status ?? AttendanceStatus.present,
        initialOvertime: recorded?.overtimeHours == '0' ? '' : (recorded?.overtimeHours ?? ''),
        initialNote: recorded?.note ?? '',
        note: l10n.attendance_correctBody,
      ),
    );
    if (result == null || !mounted) return;
    await _recordOne(worker, result);
  }

  Future<void> _recordOne(Worker worker, AttendanceDraftEntry entry) async {
    if (_handling || ref.read(attendanceControllerProvider).saving) return;
    final l10n = AppLocalizations.of(context);
    final AttendanceController controller = ref.read(attendanceControllerProvider.notifier);
    setState(() => _handling = true);
    try {
      final BkdIdempotentIntent intent = BkdIdempotentIntent();
      await intent.run((key) {
        return controller.recordOne(worker.workerId, entry, idempotencyKey: key);
      });
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.attendance_savedOne);
    } on Object catch (failure) {
      if (!mounted) return;
      BkdSnackBars.error(context, _messageFor(l10n, failure));
      if (failure is BusinessFailure && failure.businessCode == 'duplicate_record') {
        unawaited(controller.refresh());
      }
    } finally {
      if (mounted) setState(() => _handling = false);
    }
  }

  Future<void> _submitBulk() async {
    if (_handling || ref.read(attendanceControllerProvider).saving) return;
    final l10n = AppLocalizations.of(context);
    final AttendanceController controller = ref.read(attendanceControllerProvider.notifier);
    final List<AttendanceRecordWrite> pending = ref
        .read(attendanceControllerProvider)
        .pendingWrites;
    if (pending.isEmpty) {
      BkdSnackBars.info(context, l10n.attendance_needStatus);
      return;
    }
    setState(() => _handling = true);
    try {
      final bool? confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.attendance_confirmTitle),
          content: Text(l10n.attendance_confirmBody(pending.length)),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.common_actionCancel),
            ),
            TextButton(
              key: const Key('attendance_confirm'),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.attendance_submit),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      final BkdIdempotentIntent intent = BkdIdempotentIntent();
      final int recorded = await intent.run((key) {
        return controller.submitBulk(idempotencyKey: key);
      });
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.attendance_saved(recorded));
    } on Object catch (failure) {
      if (!mounted) return;
      BkdSnackBars.error(context, _messageFor(l10n, failure));
      if (failure is BusinessFailure && failure.businessCode == 'duplicate_record') {
        unawaited(controller.refresh());
      }
    } finally {
      if (mounted) setState(() => _handling = false);
    }
  }

  static String _messageFor(AppLocalizations l10n, Object failure) {
    if (failure is BusinessFailure && failure.businessCode == 'duplicate_record') {
      return l10n.attendance_duplicate;
    }
    return hrFailureMessage(l10n, failure);
  }
}
