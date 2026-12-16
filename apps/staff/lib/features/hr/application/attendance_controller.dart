import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../sales/application/sales_config.dart';
import '../data/attendance_draft_store.dart';
import '../data/attendance_repository.dart';
import '../data/workers_repository.dart';
import '../domain/attendance.dart';
import '../domain/worker.dart';
import 'workers_controller.dart';

final attendanceRepositoryProvider = Provider<AttendanceSource>((ref) {
  return AttendanceRepository(ref.watch(authStackProvider).http.dio);
});

final attendanceDraftStoreProvider = Provider<AttendanceDraftStore>((ref) {
  return SharedPreferencesAttendanceDraftStore();
});

/// One worker-day as the roll-call shows it: either read from the server or
/// just accepted by the bulk endpoint.
final class AttendanceMarked {
  const AttendanceMarked({required this.status, this.overtimeHours = '0', this.note});

  final AttendanceStatus status;
  final String overtimeHours;
  final String? note;
}

/// The roll-call state of S7.2 for one work date.
final class AttendanceState {
  const AttendanceState({
    required this.date,
    this.workers = const <Worker>[],
    this.entries = const <String, AttendanceDraftEntry>{},
    this.recorded = const <String, AttendanceMarked>{},
    this.loading = true,
    this.forbidden = false,
    this.failure,
    this.saving = false,
    this.draftRestored = false,
  });

  final BusinessDate date;
  final List<Worker> workers;

  /// The local draft marks for [date], by worker id.
  final Map<String, AttendanceDraftEntry> entries;

  /// The workers who already have a record for [date] on the server.
  final Map<String, AttendanceMarked> recorded;

  final bool loading;
  final bool forbidden;
  final AppFailure? failure;
  final bool saving;

  /// An unfinished draft for [date] was restored from the device.
  final bool draftRestored;

  AttendanceMarked? recordedFor(String workerId) => recorded[workerId];

  AttendanceDraftEntry? entryFor(String workerId) => entries[workerId];

  AttendanceStatus? statusFor(String workerId) =>
      recorded[workerId]?.status ?? entries[workerId]?.status;

  int _count(AttendanceStatus status) {
    int total = 0;
    for (final worker in workers) {
      if (statusFor(worker.workerId) == status) total++;
    }
    return total;
  }

  int get presentCount => _count(AttendanceStatus.present);

  int get absentCount => _count(AttendanceStatus.absent);

  int get otherCount {
    int total = 0;
    for (final worker in workers) {
      final AttendanceStatus? status = statusFor(worker.workerId);
      if (status != null &&
          status != AttendanceStatus.present &&
          status != AttendanceStatus.absent) {
        total++;
      }
    }
    return total;
  }

  int get unmarkedCount {
    int total = 0;
    for (final worker in workers) {
      if (statusFor(worker.workerId) == null) total++;
    }
    return total;
  }

  /// The unrecorded workers the bulk submit will write.
  List<AttendanceRecordWrite> get pendingWrites => <AttendanceRecordWrite>[
    for (final worker in workers)
      if (!recorded.containsKey(worker.workerId) && entries[worker.workerId] != null)
        AttendanceRecordWrite(
          workerId: worker.workerId,
          workDate: date,
          status: entries[worker.workerId]!.status,
          overtimeHours: entries[worker.workerId]!.overtimeHours,
          note: entries[worker.workerId]!.note,
        ),
  ];

  AttendanceState copyWith({
    BusinessDate? date,
    List<Worker>? workers,
    Map<String, AttendanceDraftEntry>? entries,
    Map<String, AttendanceMarked>? recorded,
    bool? loading,
    bool? forbidden,
    AppFailure? failure,
    bool? saving,
    bool? draftRestored,
    bool clearFailure = false,
  }) {
    return AttendanceState(
      date: date ?? this.date,
      workers: workers ?? this.workers,
      entries: entries ?? this.entries,
      recorded: recorded ?? this.recorded,
      loading: loading ?? this.loading,
      forbidden: forbidden ?? this.forbidden,
      failure: clearFailure ? null : failure ?? this.failure,
      saving: saving ?? this.saving,
      draftRestored: draftRestored ?? this.draftRestored,
    );
  }
}

final attendanceControllerProvider = NotifierProvider<AttendanceController, AttendanceState>(
  AttendanceController.new,
);

/// The daily roll-call of S7.2.
///
/// Every mark is written to the device at once, per date, so a kill cannot lose
/// an interrupted roll-call. The bulk submit carries one idempotency key and is
/// all or nothing on the server; a recorded worker is never overwritten because
/// the backend refuses a second record with 409 `duplicate_record`.
final class AttendanceController extends Notifier<AttendanceState> {
  String? _userId;
  AttendanceDraftRecord _draft = const AttendanceDraftRecord();
  int _generation = 0;
  int _session = 0;
  Future<void> _persistChain = Future<void>.value();

  @override
  AttendanceState build() {
    final String? userId = ref.watch(hrUserIdProvider);
    _userId = userId;
    _session++;
    _draft = const AttendanceDraftRecord();
    _generation++;
    final int session = _session;
    final BusinessDate today = currentBusinessDate(ref.read(clockProvider).now());
    Future<void>.microtask(() => _initialize(session, userId));
    return AttendanceState(date: today);
  }

  bool _isCurrent(int session, String? userId) =>
      ref.mounted && session == _session && _userId == userId;

  Future<void> _initialize(int session, String? userId) async {
    await _restoreDraft(session, userId);
    if (!_isCurrent(session, userId)) return;
    await refresh();
  }

  Future<void> _restoreDraft(int session, String? userId) async {
    if (userId == null) return;
    try {
      final AttendanceDraftRecord? record = await ref
          .read(attendanceDraftStoreProvider)
          .read(userId);
      if (!_isCurrent(session, userId)) return;
      _draft = record ?? const AttendanceDraftRecord();
      final Map<String, AttendanceDraftEntry> entries = _draft.forDate(state.date);
      state = state.copyWith(entries: entries, draftRestored: entries.isNotEmpty);
    } on Object catch (error, stackTrace) {
      if (!_isCurrent(session, userId)) return;
      ref
          .read(loggerProvider)
          .log(
            LogLevel.error,
            'could not restore the attendance draft',
            error: error,
            stackTrace: stackTrace,
          );
    }
  }

  /// Reads the active workers and the records the server already holds for the
  /// selected date.
  Future<void> refresh() async {
    final int generation = ++_generation;
    final int session = _session;
    final String? userId = _userId;
    final BusinessDate date = state.date;
    state = state.copyWith(loading: true, clearFailure: true, forbidden: false);
    try {
      final List<Worker> workers = await _fetchActiveWorkers();
      final AttendancePage existing = await ref
          .read(attendanceRepositoryProvider)
          .list(from: date, to: date, limit: 500, offset: 0);
      if (!_isCurrent(session, userId) || generation != _generation) return;
      final Map<String, AttendanceMarked> recorded = <String, AttendanceMarked>{
        for (final record in existing.records)
          if (record.workDate == date)
            record.workerId: AttendanceMarked(
              status: record.status,
              overtimeHours: record.overtimeHours,
              note: record.note,
            ),
      };
      final Map<String, AttendanceDraftEntry> current = _draft.forDate(date);
      final Map<String, AttendanceDraftEntry> remaining = <String, AttendanceDraftEntry>{
        for (final entry in current.entries)
          if (!recorded.containsKey(entry.key) &&
              workers.any((worker) => worker.workerId == entry.key))
            entry.key: entry.value,
      };
      if (remaining.length != current.length) {
        _draft = _draft.withDate(date, remaining);
        unawaited(_persistDraft());
      }
      state = state.copyWith(
        date: date,
        workers: workers,
        recorded: recorded,
        entries: remaining,
        loading: false,
        forbidden: false,
        clearFailure: true,
        draftRestored: remaining.isNotEmpty,
      );
    } on ForbiddenFailure {
      if (!_isCurrent(session, userId) || generation != _generation) return;
      state = state.copyWith(loading: false, forbidden: true);
    } on AppFailure catch (failure) {
      if (!_isCurrent(session, userId) || generation != _generation) return;
      state = state.copyWith(loading: false, failure: failure);
    } on Object catch (error, stackTrace) {
      if (!_isCurrent(session, userId) || generation != _generation) return;
      ref
          .read(loggerProvider)
          .log(
            LogLevel.error,
            'could not read the attendance day',
            error: error,
            stackTrace: stackTrace,
          );
      state = state.copyWith(loading: false, failure: UnknownFailure(cause: error));
    }
  }

  Future<List<Worker>> _fetchActiveWorkers() async {
    final WorkersSource source = ref.read(workersRepositoryProvider);
    final List<Worker> all = <Worker>[];
    int offset = 0;
    while (true) {
      final WorkerPage page = await source.list(
        status: WorkerStatus.active,
        limit: 200,
        offset: offset,
      );
      all.addAll(page.workers);
      offset += page.workers.length;
      if (page.workers.isEmpty || offset >= page.total) break;
    }
    return all;
  }

  /// Switches the roll-call to [date], restoring that date's local draft.
  void changeDate(BusinessDate date) {
    if (state.saving || date == state.date) return;
    final Map<String, AttendanceDraftEntry> entries = _draft.forDate(date);
    state = state.copyWith(
      date: date,
      recorded: const <String, AttendanceMarked>{},
      entries: entries,
      loading: true,
      clearFailure: true,
      draftRestored: entries.isNotEmpty,
    );
    unawaited(refresh());
  }

  /// One tap on a status chip; a recorded worker is never changed locally.
  void setStatus(String workerId, AttendanceStatus status) {
    if (state.saving || state.recorded.containsKey(workerId)) return;
    final AttendanceDraftEntry? previous = state.entries[workerId];
    _setEntry(
      workerId,
      AttendanceDraftEntry(
        status: status,
        overtimeHours: previous?.overtimeHours,
        note: previous?.note,
      ),
    );
  }

  /// Saves the overtime and note sheet for an unrecorded worker.
  void setEntry(String workerId, AttendanceDraftEntry entry) {
    if (state.saving || state.recorded.containsKey(workerId)) return;
    _setEntry(workerId, entry);
  }

  void removeEntry(String workerId) {
    if (state.saving || state.recorded.containsKey(workerId)) return;
    _setEntry(workerId, null);
  }

  void _setEntry(String workerId, AttendanceDraftEntry? entry) {
    if (state.saving) return;
    final Map<String, AttendanceDraftEntry> next = <String, AttendanceDraftEntry>{...state.entries};
    if (entry == null) {
      next.remove(workerId);
    } else {
      next[workerId] = entry;
    }
    _draft = _draft.withDate(state.date, next);
    state = state.copyWith(entries: next, draftRestored: next.isNotEmpty);
    unawaited(_persistDraft());
  }

  /// Writes the draft in call order, one write at a time, and drops queued
  /// writes once the user session has changed.
  Future<void> _persistDraft() {
    final String? userId = _userId;
    if (userId == null) return Future<void>.value();
    final int session = _session;
    final AttendanceDraftRecord snapshot = _draft;
    _persistChain = _persistChain.then((_) async {
      if (!_isCurrent(session, userId)) return;
      try {
        await ref.read(attendanceDraftStoreProvider).write(userId, snapshot);
      } on Object catch (error, stackTrace) {
        if (!_isCurrent(session, userId)) return;
        ref
            .read(loggerProvider)
            .log(
              LogLevel.error,
              'could not store the attendance draft',
              error: error,
              stackTrace: stackTrace,
            );
      }
    });
    return _persistChain;
  }

  /// Writes every marked, unrecorded worker for the date in one all-or-nothing
  /// call. On success the submitted marks move to [AttendanceState.recorded]
  /// and leave the local draft.
  Future<int> submitBulk({required String idempotencyKey}) async {
    if (state.saving) throw StateError('attendance save already in progress');
    final List<AttendanceRecordWrite> records = state.pendingWrites;
    if (records.isEmpty) throw const BusinessFailure('attendance_no_entries');
    final BusinessDate date = state.date;
    final int session = _session;
    final String? userId = _userId;
    final Map<String, AttendanceDraftEntry> entriesAtStart = state.entries;
    state = state.copyWith(saving: true, clearFailure: true);
    try {
      final int recorded = await ref
          .read(attendanceRepositoryProvider)
          .submitBulk(
            AttendanceBulkWrite(workDate: date, records: records),
            idempotencyKey: idempotencyKey,
          );
      if (!_isCurrent(session, userId)) return recorded;
      if (state.date != date) {
        state = state.copyWith(saving: false);
        return recorded;
      }
      final Map<String, AttendanceMarked> next = <String, AttendanceMarked>{...state.recorded};
      for (final record in records) {
        final AttendanceDraftEntry? entry = entriesAtStart[record.workerId];
        if (entry != null) {
          next[record.workerId] = AttendanceMarked(
            status: entry.status,
            overtimeHours: entry.overtimeHours?.trim() ?? '0',
            note: _trimmed(entry.note),
          );
        }
      }
      final Map<String, AttendanceDraftEntry> remaining = <String, AttendanceDraftEntry>{
        for (final entry in entriesAtStart.entries)
          if (!next.containsKey(entry.key)) entry.key: entry.value,
      };
      _draft = _draft.withDate(date, remaining);
      state = state.copyWith(saving: false, recorded: next, entries: remaining);
      await _persistDraft();
      return recorded;
    } on Object catch (error) {
      if (_isCurrent(session, userId)) {
        if (state.date == date) {
          state = state.copyWith(
            saving: false,
            failure: error is AppFailure ? error : UnknownFailure(cause: error),
          );
        } else {
          state = state.copyWith(saving: false);
        }
      }
      rethrow;
    }
  }

  /// Records one worker-day through `POST /v1/attendance`.
  ///
  /// This is the single-record path (and the correction attempt): the backend
  /// refuses a second record for the same day with 409 `duplicate_record`, so
  /// the caller maps that refusal instead of overwriting.
  Future<AttendanceRecord> recordOne(
    String workerId,
    AttendanceDraftEntry entry, {
    required String idempotencyKey,
  }) async {
    if (state.saving) throw StateError('attendance save already in progress');
    final BusinessDate date = state.date;
    final int session = _session;
    final String? userId = _userId;
    final Map<String, AttendanceDraftEntry> entriesAtStart = state.entries;
    state = state.copyWith(saving: true, clearFailure: true);
    try {
      final AttendanceRecord record = await ref
          .read(attendanceRepositoryProvider)
          .record(
            AttendanceRecordWrite(
              workerId: workerId,
              workDate: date,
              status: entry.status,
              overtimeHours: entry.overtimeHours,
              note: entry.note,
            ),
            idempotencyKey: idempotencyKey,
          );
      if (!_isCurrent(session, userId)) return record;
      if (state.date != date) {
        state = state.copyWith(saving: false);
        return record;
      }
      final Map<String, AttendanceMarked> next = <String, AttendanceMarked>{
        ...state.recorded,
        workerId: AttendanceMarked(
          status: record.status,
          overtimeHours: record.overtimeHours,
          note: record.note,
        ),
      };
      final Map<String, AttendanceDraftEntry> remaining = <String, AttendanceDraftEntry>{
        ...entriesAtStart,
      }..remove(workerId);
      _draft = _draft.withDate(date, remaining);
      state = state.copyWith(saving: false, recorded: next, entries: remaining);
      await _persistDraft();
      return record;
    } on Object catch (error) {
      if (_isCurrent(session, userId)) {
        if (state.date == date) {
          state = state.copyWith(
            saving: false,
            failure: error is AppFailure ? error : UnknownFailure(cause: error),
          );
        } else {
          state = state.copyWith(saving: false);
        }
      }
      rethrow;
    }
  }

  static String? _trimmed(String? value) {
    final String? trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
