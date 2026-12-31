import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/hr_harness.dart';

void main() {
  group('WorkersScreen (S7.1)', () {
    testWidgets('lists workers and searches the contract', (tester) async {
      final FakeWorkers workers = FakeWorkers(
        rows: <Map<String, Object?>>[
          workerBody(),
          workerBody(id: 'w-2', code: 'W-002', fullName: 'Sara Ali', status: 'INACTIVE'),
        ],
      );
      await pumpHr(tester, workers: workers);

      expect(find.text('Workers'), findsOneWidget);
      expect(find.text('Ahmad Khaled'), findsOneWidget);
      expect(find.text('Sara Ali'), findsOneWidget);
      expect(find.byKey(const Key('worker_new')), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'Sara');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(workers.lastSearch, 'Sara');
      expect(find.text('Sara Ali'), findsOneWidget);
      expect(find.text('Ahmad Khaled'), findsNothing);
    });

    testWidgets('without hr:read the list is forbidden and shows no action', (tester) async {
      await pumpHr(tester, permissions: const <String>['sales:read']);

      expect(find.text('You do not have permission for this action'), findsOneWidget);
      expect(find.byKey(const Key('worker_new')), findsNothing);
      expect(find.byKey(const Key('hr_payroll_button')), findsNothing);
    });

    testWidgets('a read-only account sees workers but no write actions', (tester) async {
      await pumpHr(tester, permissions: const <String>['hr:read']);

      expect(find.byKey(const Key('worker_new')), findsNothing);
      expect(find.byKey(const Key('hr_attendance_button')), findsOneWidget);
      expect(find.byKey(const Key('hr_adjustments_button')), findsOneWidget);
      expect(find.byKey(const Key('hr_payroll_button')), findsOneWidget);

      await tester.tap(find.byKey(const Key('worker_row_w-1')));
      await tester.pumpAndSettle();

      expect(find.text('Ahmad Khaled'), findsOneWidget);
      expect(find.byKey(const Key('worker_edit')), findsNothing);
      expect(find.byKey(const Key('worker_add_rate')), findsNothing);
    });

    testWidgets('the app bar opens attendance', (tester) async {
      final RecordingScreenPrivacy privacy = RecordingScreenPrivacy();
      await pumpHr(tester, privacy: privacy);

      await tester.tap(find.byKey(const Key('hr_attendance_button')));
      await tester.pumpAndSettle();

      expect(find.text('Attendance'), findsOneWidget);
      expect(find.byKey(const Key('attendance_submit')), findsOneWidget);
    });
  });

  group('WorkerFormScreen (S7.1)', () {
    testWidgets('creates a worker once and records the contract body', (tester) async {
      final FakeWorkers workers = FakeWorkers();
      await pumpHr(tester, workers: workers, location: '/more/hr/workers/new');

      expect(find.text('New worker'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('worker_code')), 'W-010');
      await tester.enterText(find.byKey(const Key('worker_full_name')), 'Sara Ali');
      await tester.enterText(find.byKey(const Key('worker_phone')), '0933111222');
      await tester.enterText(find.byKey(const Key('worker_job_title')), 'Welder');
      await tester.ensureVisible(find.byKey(const Key('worker_save')));
      await tester.tap(find.byKey(const Key('worker_save')));
      await tester.tap(find.byKey(const Key('worker_save')));
      await tester.pumpAndSettle();

      expect(workers.keys, hasLength(1));
      final Map<String, Object?> body = workers.lastCreate!.toJson(includeNulls: false);
      expect(body['code'], 'W-010');
      expect(body['fullName'], 'Sara Ali');
      expect(body['phone'], '+963933111222');
      expect(body['jobTitle'], 'Welder');
      expect(body['status'], 'ACTIVE');
      expect(body['payType'], 'DAILY');
      expect(body['payCurrency'], 'SYP');
      expect(find.byKey(const Key('worker_row_w-new')), findsNothing);
    });

    testWidgets('stops an empty create before the network', (tester) async {
      final FakeWorkers workers = FakeWorkers();
      await pumpHr(tester, workers: workers, location: '/more/hr/workers/new');

      await tester.ensureVisible(find.byKey(const Key('worker_save')));
      await tester.tap(find.byKey(const Key('worker_save')));
      await tester.pumpAndSettle();

      expect(workers.lastCreate, isNull);
      expect(find.text('This field is required.'), findsWidgets);
    });

    testWidgets('edit clears an optional field with null and never sends code', (tester) async {
      final FakeWorkers workers = FakeWorkers();
      await pumpHr(tester, workers: workers, location: '/more/hr/workers/w-1/edit');

      expect(find.text('Edit worker'), findsOneWidget);
      expect(find.byKey(const Key('worker_code')), findsOneWidget);
      expect(find.text('W-001'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('worker_full_name')), 'Ahmad Updated');
      await tester.enterText(find.byKey(const Key('worker_phone')), '');
      await tester.ensureVisible(find.byKey(const Key('worker_save')));
      await tester.tap(find.byKey(const Key('worker_save')));
      await tester.pumpAndSettle();

      expect(workers.lastUpdatedId, 'w-1');
      final Map<String, Object?> body = workers.lastUpdate!.toJson(includeNulls: true);
      expect(workers.lastUpdate!.fullName, 'Ahmad Updated');
      expect(body.containsKey('code'), isFalse);
      expect(body.containsKey('phone'), isTrue);
      expect(body['phone'], isNull);
    });

    testWidgets('without hr:write the form never writes', (tester) async {
      final FakeWorkers workers = FakeWorkers();
      await pumpHr(
        tester,
        workers: workers,
        permissions: const <String>['hr:read'],
        location: '/more/hr/workers/new',
      );

      await tester.enterText(find.byKey(const Key('worker_code')), 'W-010');
      await tester.enterText(find.byKey(const Key('worker_full_name')), 'Sara Ali');
      await tester.ensureVisible(find.byKey(const Key('worker_save')));
      await tester.tap(find.byKey(const Key('worker_save')));
      await tester.pumpAndSettle();

      expect(workers.lastCreate, isNull);
    });

    testWidgets('the hire date picker starts on the local device day', (tester) async {
      final DateTime instant = DateTime.utc(2026, 5, 10, 22, 30);
      final DateTime local = instant.toLocal();
      final String expected = BusinessDate(local.year, local.month, local.day).iso8601;
      final FakeWorkers workers = FakeWorkers();
      await pumpHr(tester, workers: workers, location: '/more/hr/workers/new', now: instant);

      await tester.enterText(find.byKey(const Key('worker_code')), 'W-010');
      await tester.enterText(find.byKey(const Key('worker_full_name')), 'Sara Ali');
      await tester.tap(find.byKey(const Key('worker_hire_date')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('worker_save')));
      await tester.tap(find.byKey(const Key('worker_save')));
      await tester.pumpAndSettle();

      expect(workers.lastCreate!.hireDate?.iso8601, expected);
    });

    testWidgets('tapping the hire date row opens the calendar', (tester) async {
      await pumpHr(tester, workers: FakeWorkers(), location: '/more/hr/workers/new');

      await tester.tap(find.text('Hire date'));
      await tester.pumpAndSettle();

      expect(find.byType(DatePickerDialog), findsOneWidget);
    });
  });

  group('WorkerDetailScreen rates (S7.1)', () {
    testWidgets('lists the effective-dated history and adds a new period', (tester) async {
      final FakeWorkers workers = FakeWorkers(
        rates: <String, List<Map<String, Object?>>>{
          'w-1': <Map<String, Object?>>[
            rateBody(),
            rateBody(
              id: 'r-2',
              workerId: 'w-1',
              rate: '60000.00',
              currency: 'USD',
              effectiveFrom: '2026-03-01',
              effectiveTo: '2026-04-01',
            ),
          ],
        },
      );
      await pumpHr(tester, workers: workers, location: '/more/hr/workers/w-1');

      expect(find.byKey(const Key('worker_rate_r-1')), findsOneWidget);
      expect(find.byKey(const Key('worker_rate_r-2')), findsOneWidget);
      expect(find.textContaining('50,000.00'), findsOneWidget);
      expect(find.textContaining('60,000.00'), findsOneWidget);

      await tester.tap(find.byKey(const Key('worker_add_rate')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('worker_rate_value')), '55000');
      await tester.tap(find.byKey(const Key('worker_rate_save')));
      await tester.pumpAndSettle();

      expect(workers.keys, hasLength(1));
      expect(workers.lastRateWorkerId, 'w-1');
      expect(workers.lastRate!.rate, '55000');
      expect(workers.lastRate!.currency, 'SYP');
      expect(workers.lastRate!.effectiveFrom.iso8601, '2026-05-10');
      expect(workers.lastRate!.effectiveTo, isNull);
      expect(find.text('The rate was added.'), findsOneWidget);
    });

    testWidgets('maps an overlapping period refusal to a clear sentence', (tester) async {
      final FakeWorkers workers = FakeWorkers(
        addRateFailure: const BusinessFailure('duplicate_period'),
      );
      await pumpHr(tester, workers: workers, location: '/more/hr/workers/w-1');

      await tester.tap(find.byKey(const Key('worker_add_rate')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('worker_rate_value')), '55000');
      await tester.tap(find.byKey(const Key('worker_rate_save')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('worker_rate_error')), findsOneWidget);
      expect(find.text('This period overlaps an existing rate period.'), findsOneWidget);
      expect(workers.keys, hasLength(1));
    });

    testWidgets('a read-only account sees the history without add rate', (tester) async {
      await pumpHr(
        tester,
        workers: FakeWorkers(
          rates: <String, List<Map<String, Object?>>>{
            '*': <Map<String, Object?>>[rateBody()],
          },
        ),
        permissions: const <String>['hr:read'],
        location: '/more/hr/workers/w-1',
      );

      expect(find.byKey(const Key('worker_rate_r-1')), findsOneWidget);
      expect(find.byKey(const Key('worker_add_rate')), findsNothing);
      expect(find.byKey(const Key('worker_edit')), findsNothing);
    });

    testWidgets('a new rate period defaults to the local device day', (tester) async {
      final DateTime instant = DateTime.utc(2026, 5, 10, 22, 30);
      final DateTime local = instant.toLocal();
      final String expected = BusinessDate(local.year, local.month, local.day).iso8601;
      final FakeWorkers workers = FakeWorkers();
      await pumpHr(tester, workers: workers, location: '/more/hr/workers/w-1', now: instant);

      await tester.tap(find.byKey(const Key('worker_add_rate')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('worker_rate_value')), '55000');
      await tester.tap(find.byKey(const Key('worker_rate_save')));
      await tester.pumpAndSettle();

      expect(workers.lastRate!.effectiveFrom.iso8601, expected);
    });
  });
}
