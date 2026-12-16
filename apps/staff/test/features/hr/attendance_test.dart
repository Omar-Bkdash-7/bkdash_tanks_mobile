import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_staff/app/providers.dart';
import 'package:bkdash_staff/features/hr/application/attendance_controller.dart';
import 'package:bkdash_staff/features/hr/application/workers_controller.dart';
import 'package:bkdash_staff/features/hr/data/attendance_draft_store.dart';
import 'package:bkdash_staff/features/hr/data/attendance_repository.dart';
import 'package:bkdash_staff/features/hr/domain/attendance.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/hr_harness.dart';

Map<String, Object?> _worker(String id, String name) =>
    workerBody(id: id, code: 'W-$id', fullName: name);

/// In-memory draft store for controller tests.
final class _MemoryDraftStore implements AttendanceDraftStore {
  final Map<String, AttendanceDraftRecord> records = <String, AttendanceDraftRecord>{};
  final List<AttendanceDraftRecord> writes = <AttendanceDraftRecord>[];

  @override
  Future<AttendanceDraftRecord?> read(String userId) async => records[userId];

  @override
  Future<void> write(String userId, AttendanceDraftRecord record) async {
    writes.add(record);
    records[userId] = record;
  }

  @override
  Future<void> clear(String userId) async {
    records.remove(userId);
  }
}

/// An attendance source whose writes wait for [gate], to observe an in-flight
/// save.
final class _GatedAttendance implements AttendanceSource {
  _GatedAttendance(this.inner);

  final FakeAttendance inner;
  final Completer<void> gate = Completer<void>();
  int bulkCalls = 0;
  int recordCalls = 0;

  @override
  Future<AttendancePage> list({
    String? workerId,
    BusinessDate? from,
    BusinessDate? to,
    AttendanceStatus? status,
    int limit = 20,
    int offset = 0,
  }) => inner.list(
    workerId: workerId,
    from: from,
    to: to,
    status: status,
    limit: limit,
    offset: offset,
  );

  @override
  Future<AttendanceRecord> record(
    AttendanceRecordWrite write, {
    required String idempotencyKey,
  }) async {
    recordCalls++;
    await gate.future;
    return inner.record(write, idempotencyKey: idempotencyKey);
  }

  @override
  Future<int> submitBulk(AttendanceBulkWrite write, {required String idempotencyKey}) async {
    bulkCalls++;
    await gate.future;
    return inner.submitBulk(write, idempotencyKey: idempotencyKey);
  }
}

final class _UserToken extends Notifier<String?> {
  @override
  String? build() => 'staff-user-1';

  void set(String? value) => state = value;
}

final NotifierProvider<_UserToken, String?> _userTokenProvider =
    NotifierProvider<_UserToken, String?>(_UserToken.new);

Future<void> _settle() async {
  for (int i = 0; i < 20; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  group('AttendanceScreen (S7.2)', () {
    testWidgets('shows the summary, existing records and marks a worker', (tester) async {
      final FakeWorkers workers = FakeWorkers(
        rows: <Map<String, Object?>>[
          _worker('w-1', 'Ahmad Khaled'),
          _worker('w-2', 'Sara Ali'),
          _worker('w-3', 'Omar Hasan'),
        ],
      );
      final FakeAttendance attendance = FakeAttendance(
        rows: <Map<String, Object?>>[attendanceRecordBody(workerId: 'w-2')],
      );
      await pumpHr(
        tester,
        workers: workers,
        attendance: attendance,
        location: '/more/hr/attendance',
      );

      expect(workers.lastStatus?.wireName, 'ACTIVE');
      expect(attendance.lastFrom?.iso8601, '2026-05-10');
      expect(attendance.lastTo?.iso8601, '2026-05-10');
      expect(find.text('Ahmad Khaled'), findsOneWidget);
      expect(find.text('Sara Ali'), findsOneWidget);
      expect(find.byKey(const Key('attendance_recorded_w-2')), findsOneWidget);
      expect(find.byKey(const Key('attendance_correct_w-2')), findsOneWidget);
      expect(find.byKey(const Key('attendance_w-2_PRESENT')), findsNothing);

      expect(_summaryText(tester, 'attendance_summary_present'), '1');
      expect(_summaryText(tester, 'attendance_summary_absent'), '0');
      expect(_summaryText(tester, 'attendance_summary_unmarked'), '2');

      await tester.tap(find.byKey(const Key('attendance_w-1_PRESENT')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('attendance_w-3_ABSENT')));
      await tester.pumpAndSettle();

      expect(_summaryText(tester, 'attendance_summary_present'), '2');
      expect(_summaryText(tester, 'attendance_summary_absent'), '1');
      expect(_summaryText(tester, 'attendance_summary_unmarked'), '0');
    });

    testWidgets('the details sheet adds half-day, overtime and a note to the draft', (
      tester,
    ) async {
      final FakeWorkers workers = FakeWorkers(
        rows: <Map<String, Object?>>[_worker('w-1', 'Ahmad Khaled')],
      );
      final FakeAttendance attendance = FakeAttendance();
      await pumpHr(
        tester,
        workers: workers,
        attendance: attendance,
        location: '/more/hr/attendance',
      );

      await tester.tap(find.byKey(const Key('attendance_details_w-1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('attendance_sheet_status_HALF_DAY')));
      await tester.enterText(find.byKey(const Key('attendance_sheet_overtime')), '2.5');
      await tester.enterText(find.byKey(const Key('attendance_sheet_note')), 'Half shift');
      await tester.tap(find.byKey(const Key('attendance_sheet_save')));
      await tester.pumpAndSettle();

      expect(_summaryText(tester, 'attendance_summary_other'), '1');
      expect(find.textContaining('2.5'), findsOneWidget);
      expect(find.textContaining('Half shift'), findsOneWidget);
    });

    testWidgets('bulk submit confirms, sends one key and leaves recorded workers out', (
      tester,
    ) async {
      final FakeWorkers workers = FakeWorkers(
        rows: <Map<String, Object?>>[
          _worker('w-1', 'Ahmad Khaled'),
          _worker('w-2', 'Sara Ali'),
          _worker('w-3', 'Omar Hasan'),
        ],
      );
      final FakeAttendance attendance = FakeAttendance(
        rows: <Map<String, Object?>>[attendanceRecordBody(workerId: 'w-2')],
      );
      await pumpHr(
        tester,
        workers: workers,
        attendance: attendance,
        location: '/more/hr/attendance',
      );

      await tester.tap(find.byKey(const Key('attendance_w-1_PRESENT')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('attendance_w-3_ABSENT')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('attendance_submit')));
      await tester.pumpAndSettle();

      expect(find.text('Save the roll-call?'), findsOneWidget);
      expect(find.text('2 records will be saved.'), findsOneWidget);
      expect(attendance.lastBulk, isNull);

      await tester.tap(find.byKey(const Key('attendance_confirm')));
      await tester.pumpAndSettle();

      expect(attendance.lastBulk, isNotNull);
      expect(attendance.lastBulk!.workDate.iso8601, '2026-05-10');
      expect(attendance.lastBulk!.records, hasLength(2));
      expect(attendance.lastBulk!.records.map((record) => record.workerId), <String>['w-1', 'w-3']);
      expect(attendance.keys, hasLength(1));
      expect(attendance.keys.single, isNotEmpty);
      expect(find.text('2 records were saved.'), findsOneWidget);
      expect(find.byKey(const Key('attendance_recorded_w-1')), findsOneWidget);
      expect(find.byKey(const Key('attendance_recorded_w-3')), findsOneWidget);
    });

    testWidgets('a draft survives a restart and says it was restored', (tester) async {
      final FakeWorkers workers = FakeWorkers(
        rows: <Map<String, Object?>>[_worker('w-1', 'Ahmad Khaled')],
      );
      final FakeAttendance attendance = FakeAttendance();
      await pumpHr(
        tester,
        workers: workers,
        attendance: attendance,
        location: '/more/hr/attendance',
      );

      await tester.tap(find.byKey(const Key('attendance_w-1_ABSENT')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('attendance_draft_restored')), findsOneWidget);
      expect(attendance.lastBulk, isNull);

      // A fresh widget tree with the same device storage is a relaunch.
      await pumpHr(
        tester,
        workers: workers,
        attendance: attendance,
        location: '/more/hr/attendance',
        resetPreferences: false,
      );

      expect(find.byKey(const Key('attendance_draft_restored')), findsOneWidget);
      expect(find.text('An unfinished draft for this day was restored.'), findsOneWidget);
      expect(_summaryText(tester, 'attendance_summary_absent'), '1');
    });

    testWidgets('single record save sends one key and marks the worker recorded', (tester) async {
      final FakeWorkers workers = FakeWorkers(
        rows: <Map<String, Object?>>[_worker('w-1', 'Ahmad Khaled')],
      );
      final FakeAttendance attendance = FakeAttendance();
      await pumpHr(
        tester,
        workers: workers,
        attendance: attendance,
        location: '/more/hr/attendance',
      );

      await tester.tap(find.byKey(const Key('attendance_w-1_PRESENT')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('attendance_save_one_w-1')));
      await tester.pumpAndSettle();

      expect(attendance.lastRecord, isNotNull);
      expect(attendance.lastRecord!.workerId, 'w-1');
      expect(attendance.lastRecord!.status.wireName, 'PRESENT');
      expect(attendance.keys, hasLength(1));
      expect(find.byKey(const Key('attendance_recorded_w-1')), findsOneWidget);
      expect(find.text('The record was saved.'), findsOneWidget);
    });

    testWidgets('a correction duplicate maps to the contract message and refetches', (
      tester,
    ) async {
      final FakeWorkers workers = FakeWorkers(
        rows: <Map<String, Object?>>[_worker('w-1', 'Ahmad Khaled')],
      );
      final FakeAttendance attendance = FakeAttendance(
        rows: <Map<String, Object?>>[attendanceRecordBody(workerId: 'w-1')],
      )..recordFailure = const BusinessFailure('duplicate_record');
      await pumpHr(
        tester,
        workers: workers,
        attendance: attendance,
        location: '/more/hr/attendance',
      );

      final int before = attendance.listCalls;
      await tester.tap(find.byKey(const Key('attendance_correct_w-1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('attendance_sheet_status_ABSENT')));
      await tester.tap(find.byKey(const Key('attendance_sheet_save')));
      await tester.pumpAndSettle();

      expect(attendance.lastRecord!.status.wireName, 'ABSENT');
      expect(attendance.keys, hasLength(1));
      expect(find.text('A record already exists for this worker and day.'), findsOneWidget);
      expect(attendance.listCalls, greaterThan(before));
      expect(find.byKey(const Key('attendance_recorded_w-1')), findsOneWidget);
      expect(_summaryText(tester, 'attendance_summary_present'), '1');
    });

    testWidgets('without hr:write the roll-call is read-only', (tester) async {
      final FakeWorkers workers = FakeWorkers(
        rows: <Map<String, Object?>>[_worker('w-1', 'Ahmad Khaled'), _worker('w-2', 'Sara Ali')],
      );
      final FakeAttendance attendance = FakeAttendance(
        rows: <Map<String, Object?>>[attendanceRecordBody(workerId: 'w-2')],
      );
      await pumpHr(
        tester,
        workers: workers,
        attendance: attendance,
        permissions: const <String>['hr:read'],
        location: '/more/hr/attendance',
      );

      expect(find.byKey(const Key('attendance_read_only')), findsOneWidget);
      expect(find.byKey(const Key('attendance_submit')), findsNothing);
      expect(find.byKey(const Key('attendance_w-1_PRESENT')), findsNothing);
      expect(find.byKey(const Key('attendance_details_w-1')), findsNothing);
      expect(find.byKey(const Key('attendance_correct_w-2')), findsNothing);
      expect(find.byKey(const Key('attendance_recorded_w-2')), findsOneWidget);
    });

    testWidgets('without hr:read the screen is forbidden and has no submit', (tester) async {
      await pumpHr(
        tester,
        permissions: const <String>['sales:read'],
        location: '/more/hr/attendance',
      );

      expect(find.text('You do not have permission for this action'), findsOneWidget);
      expect(find.byKey(const Key('attendance_submit')), findsNothing);
    });

    testWidgets('the quick action opens attendance and secures the screen', (tester) async {
      final RecordingScreenPrivacy privacy = RecordingScreenPrivacy();
      await pumpHr(
        tester,
        workers: FakeWorkers(rows: <Map<String, Object?>>[_worker('w-1', 'Ahmad Khaled')]),
        location: '/more/hr?action=attendance',
        privacy: privacy,
      );

      expect(find.text('Attendance'), findsOneWidget);
      expect(find.byKey(const Key('attendance_date')), findsOneWidget);
      expect(find.byKey(const Key('worker_new')), findsNothing);
      expect(privacy.calls, <bool>[true]);
    });

    testWidgets('defaults the roll-call to the local device day', (tester) async {
      final DateTime instant = DateTime.utc(2026, 5, 10, 22, 30);
      final DateTime local = instant.toLocal();
      final String expected = BusinessDate(local.year, local.month, local.day).iso8601;
      final FakeAttendance attendance = FakeAttendance();
      await pumpHr(
        tester,
        workers: FakeWorkers(rows: <Map<String, Object?>>[_worker('w-1', 'Ahmad Khaled')]),
        attendance: attendance,
        location: '/more/hr/attendance',
        now: instant,
      );

      expect(attendance.lastFrom?.iso8601, expected);
      expect(find.text(expected), findsOneWidget);
    });

    testWidgets('an unexpected failure shows the generic message instead of crashing', (
      tester,
    ) async {
      final FakeWorkers workers = FakeWorkers(
        rows: <Map<String, Object?>>[_worker('w-1', 'Ahmad Khaled')],
      );
      final FakeAttendance attendance = FakeAttendance()..recordFailure = StateError('boom');
      await pumpHr(
        tester,
        workers: workers,
        attendance: attendance,
        location: '/more/hr/attendance',
      );

      await tester.tap(find.byKey(const Key('attendance_w-1_PRESENT')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('attendance_save_one_w-1')));
      await tester.pumpAndSettle();

      expect(find.text('Something went wrong'), findsWidgets);
      expect(find.text('Retry'), findsOneWidget);
      expect(attendance.keys, hasLength(1));
    });
  });

  group('AttendanceController guards', () {
    test('a save in progress rejects overlap and ignores mutations and date changes', () async {
      final _MemoryDraftStore store = _MemoryDraftStore();
      final _GatedAttendance attendance = _GatedAttendance(FakeAttendance());
      final FakeWorkers workers = FakeWorkers(
        rows: <Map<String, Object?>>[_worker('w-1', 'Ahmad Khaled'), _worker('w-2', 'Sara Ali')],
      );
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          hrUserIdProvider.overrideWithValue('staff-user-1'),
          workersRepositoryProvider.overrideWithValue(workers),
          attendanceRepositoryProvider.overrideWithValue(attendance),
          attendanceDraftStoreProvider.overrideWithValue(store),
          clockProvider.overrideWithValue(FixedClock(DateTime.utc(2026, 5, 10, 9))),
        ],
      );
      addTearDown(container.dispose);
      final AttendanceController controller = container.read(attendanceControllerProvider.notifier);
      await _settle();
      expect(container.read(attendanceControllerProvider).workers, hasLength(2));

      controller.setStatus('w-1', AttendanceStatus.present);
      final Future<int> saving = controller.submitBulk(idempotencyKey: 'bulk-key-0001');
      await _settle();
      expect(attendance.bulkCalls, 1);
      expect(container.read(attendanceControllerProvider).saving, isTrue);

      await expectLater(
        controller.submitBulk(idempotencyKey: 'bulk-key-0002'),
        throwsA(isA<StateError>()),
      );
      await expectLater(
        controller.recordOne(
          'w-2',
          const AttendanceDraftEntry(status: AttendanceStatus.absent),
          idempotencyKey: 'record-key-0001',
        ),
        throwsA(isA<StateError>()),
      );
      controller.setStatus('w-2', AttendanceStatus.absent);
      controller.setEntry('w-2', const AttendanceDraftEntry(status: AttendanceStatus.absent));
      controller.removeEntry('w-1');
      controller.changeDate(BusinessDate(2026, 5, 9));

      final AttendanceState during = container.read(attendanceControllerProvider);
      expect(during.date, BusinessDate(2026, 5, 10));
      expect(during.entries.keys, <String>['w-1']);
      expect(during.entries['w-1']!.status, AttendanceStatus.present);
      expect(attendance.bulkCalls, 1);
      expect(attendance.recordCalls, 0);

      attendance.gate.complete();
      expect(await saving, 1);
      final AttendanceState after = container.read(attendanceControllerProvider);
      expect(after.saving, isFalse);
      expect(after.recorded.keys, <String>['w-1']);
      expect(after.entries, isEmpty);
      expect(store.writes, isNotEmpty);
    });

    test('a completion from a previous user session is dropped', () async {
      final _MemoryDraftStore store = _MemoryDraftStore();
      final _GatedAttendance attendance = _GatedAttendance(FakeAttendance());
      final FakeWorkers workers = FakeWorkers(
        rows: <Map<String, Object?>>[_worker('w-1', 'Ahmad Khaled')],
      );
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          hrUserIdProvider.overrideWith((ref) => ref.watch(_userTokenProvider)),
          workersRepositoryProvider.overrideWithValue(workers),
          attendanceRepositoryProvider.overrideWithValue(attendance),
          attendanceDraftStoreProvider.overrideWithValue(store),
          clockProvider.overrideWithValue(FixedClock(DateTime.utc(2026, 5, 10, 9))),
        ],
      );
      addTearDown(container.dispose);
      final AttendanceController controller = container.read(attendanceControllerProvider.notifier);
      await _settle();
      controller.setStatus('w-1', AttendanceStatus.present);
      final Future<int> saving = controller.submitBulk(idempotencyKey: 'bulk-key-0001');
      await _settle();
      expect(container.read(attendanceControllerProvider).saving, isTrue);

      container.read(_userTokenProvider.notifier).set('staff-user-2');
      await _settle();
      final AttendanceState switched = container.read(attendanceControllerProvider);
      expect(switched.saving, isFalse);
      expect(switched.entries, isEmpty);
      final int writesAtSwitch = store.writes.length;

      attendance.gate.complete();
      expect(await saving, 1);
      final AttendanceState after = container.read(attendanceControllerProvider);
      expect(after.recorded, isEmpty);
      expect(after.entries, isEmpty);
      expect(after.saving, isFalse);
      expect(store.writes, hasLength(writesAtSwitch));
      expect(store.records['staff-user-2'], isNull);
    });

    test('defaults the roll-call date to the local device day', () async {
      final DateTime instant = DateTime.utc(2026, 5, 10, 22, 30);
      final DateTime local = instant.toLocal();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          hrUserIdProvider.overrideWithValue('staff-user-1'),
          workersRepositoryProvider.overrideWithValue(FakeWorkers(rows: <Map<String, Object?>>[])),
          attendanceRepositoryProvider.overrideWithValue(FakeAttendance()),
          attendanceDraftStoreProvider.overrideWithValue(_MemoryDraftStore()),
          clockProvider.overrideWithValue(FixedClock(instant)),
        ],
      );
      addTearDown(container.dispose);

      final AttendanceState state = container.read(attendanceControllerProvider);
      expect(state.date, BusinessDate(local.year, local.month, local.day));
      await _settle();
    });
  });
}

String _summaryText(WidgetTester tester, String key) {
  final Finder finder = find.descendant(of: find.byKey(Key(key)), matching: find.byType(Text));
  return tester.widget<Text>(finder.first).data!;
}
