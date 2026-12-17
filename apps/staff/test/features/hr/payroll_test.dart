import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_staff/features/hr/domain/payroll.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/hr_harness.dart';

void main() {
  group('PayrollPeriodsScreen (S7.4)', () {
    testWidgets('lists periods and filters by status', (tester) async {
      final FakePayroll payroll = FakePayroll(
        periods: <Map<String, Object?>>[
          payrollPeriodBody(),
          payrollPeriodBody(
            id: 'pp-2',
            docNo: 'PR-0002',
            name: 'June payroll',
            status: 'CALCULATED',
          ),
        ],
      );
      await pumpHr(tester, payroll: payroll, location: '/more/hr/payroll');

      expect(find.text('Payroll'), findsOneWidget);
      expect(find.byKey(const Key('payroll_row_pp-1')), findsOneWidget);
      expect(find.byKey(const Key('payroll_row_pp-2')), findsOneWidget);
      expect(find.byKey(const Key('payroll_new')), findsOneWidget);

      await tester.tap(find.byKey(const Key('payroll_filter_CALCULATED')));
      await tester.pumpAndSettle();

      expect(payroll.lastStatus, PayrollStatus.calculated);
      expect(find.byKey(const Key('payroll_row_pp-2')), findsOneWidget);
      expect(find.byKey(const Key('payroll_row_pp-1')), findsNothing);
    });

    testWidgets('permission gates the list and the create action', (tester) async {
      await pumpHr(tester, permissions: const <String>['hr:read'], location: '/more/hr/payroll');
      expect(find.byKey(const Key('payroll_new')), findsNothing);
      expect(find.byKey(const Key('payroll_row_pp-1')), findsOneWidget);

      await pumpHr(tester, permissions: const <String>['sales:read'], location: '/more/hr/payroll');
      expect(find.text('You do not have permission for this action'), findsOneWidget);
      expect(find.byKey(const Key('payroll_new')), findsNothing);
    });

    testWidgets('a period opens its detail', (tester) async {
      final FakePayroll payroll = FakePayroll(
        periods: <Map<String, Object?>>[payrollPeriodBody(status: 'CALCULATED')],
        items: <String, List<Map<String, Object?>>>{
          'pp-1': <Map<String, Object?>>[payrollItemBody()],
        },
      );
      await pumpHr(tester, payroll: payroll, location: '/more/hr/payroll');

      await tester.tap(find.byKey(const Key('payroll_row_pp-1')));
      await tester.pumpAndSettle();

      expect(find.text('PR-0001'), findsOneWidget);
      expect(find.byKey(const Key('payroll_item_pi-1')), findsOneWidget);
    });
  });

  group('PayrollPeriodFormScreen (S7.4)', () {
    testWidgets('opens a period once and navigates to it', (tester) async {
      final FakePayroll payroll = FakePayroll();
      await pumpHr(tester, payroll: payroll, location: '/more/hr/payroll/new');

      expect(find.text('New period'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('payroll_save')));
      await tester.tap(find.byKey(const Key('payroll_save')));
      await tester.pumpAndSettle();
      expect(find.text('Enter a period name.'), findsOneWidget);
      expect(payroll.lastCreate, isNull);

      await tester.enterText(find.byKey(const Key('payroll_name')), 'June payroll');
      await tester.ensureVisible(find.byKey(const Key('payroll_save')));
      await tester.tap(find.byKey(const Key('payroll_save')));
      await tester.tap(find.byKey(const Key('payroll_save')));
      await tester.pumpAndSettle();

      expect(payroll.keys, hasLength(1));
      expect(payroll.lastCreate!.name, 'June payroll');
      expect(payroll.lastCreate!.startDate.iso8601, '2026-05-10');
      expect(payroll.lastCreate!.endDate.iso8601, '2026-05-10');
      expect(find.text('PR-0002'), findsOneWidget);
      expect(find.text('The period was opened.'), findsOneWidget);
    });

    testWidgets('stops a range whose end is before its start', (tester) async {
      final FakePayroll payroll = FakePayroll();
      await pumpHr(tester, payroll: payroll, location: '/more/hr/payroll/new');

      await tester.enterText(find.byKey(const Key('payroll_name')), 'June payroll');
      await tester.tap(find.byKey(const Key('payroll_end_date')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('9').last);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('payroll_save')));
      await tester.tap(find.byKey(const Key('payroll_save')));
      await tester.pumpAndSettle();

      expect(find.text('The end date must not be before the start date.'), findsOneWidget);
      expect(payroll.lastCreate, isNull);
      expect(payroll.keys, isEmpty);
    });
  });

  group('PayrollPeriodDetailScreen (S7.4)', () {
    testWidgets('renders the items, their money and the per-currency totals', (tester) async {
      final FakePayroll payroll = FakePayroll(
        periods: <Map<String, Object?>>[payrollPeriodBody(status: 'CALCULATED')],
        items: <String, List<Map<String, Object?>>>{
          'pp-1': <Map<String, Object?>>[
            payrollItemBody(),
            payrollItemBody(
              id: 'pi-2',
              workerId: 'w-2',
              currency: 'USD',
              rate: '100.00',
              fxRate: '15000',
              grossAmount: '2000.00',
              netAmount: '2000.00',
              netBase: '20000000.00',
            ),
          ],
        },
      );
      await pumpHr(
        tester,
        workers: FakeWorkers(
          rows: <Map<String, Object?>>[
            workerBody(),
            workerBody(id: 'w-2', code: 'W-002', fullName: 'Sara Ali', payCurrency: 'USD'),
          ],
        ),
        payroll: payroll,
        permissions: const <String>['hr:read', 'payroll:approve'],
        location: '/more/hr/payroll/pp-1',
      );

      expect(find.text('PR-0001'), findsOneWidget);
      expect(find.text('May payroll'), findsOneWidget);
      expect(find.byKey(const Key('payroll_item_pi-1')), findsOneWidget);
      expect(find.byKey(const Key('payroll_item_pi-2')), findsOneWidget);
      expect(find.text('Ahmad Khaled'), findsOneWidget);
      expect(find.text('Sara Ali'), findsOneWidget);
      expect(find.textContaining('1,025,000.00'), findsWidgets);
      expect(find.textContaining('2,000.00'), findsWidgets);
      expect(find.text('Total net (SYP)'), findsOneWidget);
      expect(find.text('Total net (USD)'), findsOneWidget);
      expect(find.text('Total net in the base currency'), findsOneWidget);
      expect(find.textContaining('21,025,000.00'), findsOneWidget);
      expect(find.text('Pending'), findsNWidgets(2));
      expect(find.byKey(const Key('payroll_pay')), findsNothing);
    });

    testWidgets('draft calculates with one key, then waits for an approver', (tester) async {
      final FakePayroll payroll = FakePayroll(
        items: <String, List<Map<String, Object?>>>{
          'pp-1': <Map<String, Object?>>[payrollItemBody()],
        },
      );
      await pumpHr(
        tester,
        payroll: payroll,
        permissions: const <String>['hr:read', 'hr:write'],
        location: '/more/hr/payroll/pp-1',
      );

      expect(find.byKey(const Key('payroll_calculate')), findsOneWidget);
      expect(find.byKey(const Key('payroll_approve')), findsNothing);
      expect(find.byKey(const Key('payroll_cancel')), findsNothing);

      await tester.tap(find.byKey(const Key('payroll_calculate')));
      await tester.pumpAndSettle();
      expect(find.text('All active workers are paid in the base currency.'), findsOneWidget);
      await tester.tap(find.byKey(const Key('payroll_calculate_confirm')));
      await tester.pumpAndSettle();

      expect(payroll.lastCalculateId, 'pp-1');
      expect(payroll.lastFxRates, isEmpty);
      expect(payroll.keys, hasLength(1));
      expect(payroll.keys.single, isNotEmpty);
      expect(find.text('The period was calculated.'), findsOneWidget);
      expect(find.text('Calculated'), findsOneWidget);
      expect(find.byKey(const Key('payroll_waiting_approval')), findsOneWidget);
      expect(find.byKey(const Key('payroll_approve')), findsNothing);
      expect(find.byKey(const Key('payroll_cancel')), findsNothing);
    });

    testWidgets('calculate asks the base rate for a non-base worker currency', (tester) async {
      final FakePayroll payroll = FakePayroll();
      await pumpHr(
        tester,
        workers: FakeWorkers(
          rows: <Map<String, Object?>>[
            workerBody(),
            workerBody(id: 'w-2', code: 'W-002', fullName: 'Sara Ali', payCurrency: 'USD'),
          ],
        ),
        payroll: payroll,
        location: '/more/hr/payroll/pp-1',
        permissions: const <String>['hr:read', 'hr:write'],
      );

      await tester.tap(find.byKey(const Key('payroll_calculate')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('payroll_fx_USD')), findsOneWidget);
      expect(find.text('Base currency: SYP (rate 1).'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('payroll_fx_USD')), '0');
      await tester.tap(find.byKey(const Key('payroll_calculate_confirm')));
      await tester.pumpAndSettle();
      expect(payroll.lastFxRates, isNull);

      await tester.enterText(find.byKey(const Key('payroll_fx_USD')), '15000');
      await tester.tap(find.byKey(const Key('payroll_calculate_confirm')));
      await tester.pumpAndSettle();

      expect(payroll.lastFxRates, <String, String>{'USD': '15000'});
      expect(payroll.keys, hasLength(1));
    });

    testWidgets('calculate prefills the official rate for a worker currency', (tester) async {
      final FakePayroll payroll = FakePayroll();
      await pumpHr(
        tester,
        workers: FakeWorkers(
          rows: <Map<String, Object?>>[
            workerBody(),
            workerBody(id: 'w-2', code: 'W-002', fullName: 'Sara Ali', payCurrency: 'USD'),
          ],
        ),
        payroll: payroll,
        location: '/more/hr/payroll/pp-1',
        permissions: const <String>['hr:read', 'hr:write'],
      );

      await tester.tap(find.byKey(const Key('payroll_calculate')));
      await tester.pumpAndSettle();
      final String rate = tester
          .widget<EditableText>(
            find.descendant(
              of: find.byKey(const Key('payroll_fx_USD')),
              matching: find.byType(EditableText),
            ),
          )
          .controller
          .text;
      expect(rate, '12500');
      expect(find.text('Official rate: 12500'), findsOneWidget);

      await tester.tap(find.byKey(const Key('payroll_calculate_confirm')));
      await tester.pumpAndSettle();
      expect(payroll.lastFxRates, <String, String>{'USD': '12500'});
    });

    testWidgets('approve confirms once with a key and a payroll:approve account', (tester) async {
      final FakePayroll payroll = FakePayroll(
        periods: <Map<String, Object?>>[payrollPeriodBody(status: 'CALCULATED')],
      );
      await pumpHr(
        tester,
        payroll: payroll,
        permissions: const <String>['hr:read', 'payroll:approve'],
        location: '/more/hr/payroll/pp-1',
      );

      expect(find.byKey(const Key('payroll_calculate')), findsNothing);
      await tester.tap(find.byKey(const Key('payroll_approve')));
      await tester.pumpAndSettle();

      expect(find.text('Approve this period?'), findsOneWidget);
      expect(payroll.lastApproveId, isNull);
      await tester.tap(find.byKey(const Key('payroll_approve_confirm')));
      await tester.pumpAndSettle();

      expect(payroll.lastApproveId, 'pp-1');
      expect(payroll.keys, hasLength(1));
      expect(payroll.keys.single, isNotEmpty);
      expect(find.text('The period was approved.'), findsOneWidget);
      expect(find.text('Approved'), findsOneWidget);
      expect(find.byKey(const Key('payroll_approve')), findsNothing);
    });

    testWidgets('cancel asks for a reason, sends it with one key and closes the period', (
      tester,
    ) async {
      final FakePayroll payroll = FakePayroll(
        periods: <Map<String, Object?>>[payrollPeriodBody(status: 'CALCULATED')],
      );
      await pumpHr(
        tester,
        payroll: payroll,
        permissions: const <String>['hr:read', 'payroll:approve'],
        location: '/more/hr/payroll/pp-1',
      );

      await tester.tap(find.byKey(const Key('payroll_cancel')));
      await tester.pumpAndSettle();
      expect(find.text('Cancel this period?'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'wrong period');
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(FilledButton, 'Cancel period'),
        ),
      );
      await tester.pumpAndSettle();

      expect(payroll.lastCancelId, 'pp-1');
      expect(payroll.lastCancelReason, 'wrong period');
      expect(payroll.keys, hasLength(1));
      expect(find.text('The period was cancelled.'), findsOneWidget);
      expect(find.text('Cancelled'), findsOneWidget);
      expect(find.byKey(const Key('payroll_cancel')), findsNothing);
    });

    testWidgets('a paid period offers no lifecycle action', (tester) async {
      final FakePayroll payroll = FakePayroll(
        periods: <Map<String, Object?>>[payrollPeriodBody(status: 'PAID')],
        items: <String, List<Map<String, Object?>>>{
          'pp-1': <Map<String, Object?>>[payrollItemBody(status: 'PAID')],
        },
      );
      await pumpHr(
        tester,
        payroll: payroll,
        permissions: const <String>['hr:read', 'hr:write', 'payroll:approve'],
        location: '/more/hr/payroll/pp-1',
      );

      expect(find.byKey(const Key('payroll_calculate')), findsNothing);
      expect(find.byKey(const Key('payroll_approve')), findsNothing);
      expect(find.byKey(const Key('payroll_cancel')), findsNothing);
      expect(find.text('Paid'), findsWidgets);
    });

    testWidgets('a wrong-state 409 shows the contract sentence and re-reads the period', (
      tester,
    ) async {
      final FakePayroll payroll = FakePayroll()
        ..calculateFailure = const BusinessFailure('not_draft');
      await pumpHr(
        tester,
        payroll: payroll,
        permissions: const <String>['hr:read', 'hr:write'],
        location: '/more/hr/payroll/pp-1',
      );
      final int before = payroll.getCalls;
      await tester.tap(find.byKey(const Key('payroll_calculate')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('payroll_calculate_confirm')));
      await tester.pumpAndSettle();

      expect(find.text('The document is not a draft'), findsOneWidget);
      expect(payroll.getCalls, greaterThan(before));

      final FakePayroll approvePayroll = FakePayroll(
        periods: <Map<String, Object?>>[payrollPeriodBody(status: 'CALCULATED')],
      )..approveFailure = const BusinessFailure('already_paid');
      await pumpHr(
        tester,
        payroll: approvePayroll,
        permissions: const <String>['hr:read', 'payroll:approve'],
        location: '/more/hr/payroll/pp-1',
      );
      final int beforeApprove = approvePayroll.getCalls;
      await tester.tap(find.byKey(const Key('payroll_approve')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('payroll_approve_confirm')));
      await tester.pumpAndSettle();

      expect(find.text('The document is already paid'), findsOneWidget);
      expect(approvePayroll.getCalls, greaterThan(beforeApprove));
    });

    testWidgets('a wrong-state cancel refusal shows the contract sentence and re-reads', (
      tester,
    ) async {
      final FakePayroll payroll = FakePayroll(
        periods: <Map<String, Object?>>[payrollPeriodBody(status: 'CALCULATED')],
      )..cancelFailure = const BusinessFailure('already_paid');
      await pumpHr(
        tester,
        payroll: payroll,
        permissions: const <String>['hr:read', 'payroll:approve'],
        location: '/more/hr/payroll/pp-1',
      );
      final int before = payroll.getCalls;

      await tester.tap(find.byKey(const Key('payroll_cancel')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'no longer needed');
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(FilledButton, 'Cancel period'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('The document is already paid'), findsOneWidget);
      expect(payroll.getCalls, greaterThan(before));
    });

    testWidgets('payroll detail turns on and releases the screen-privacy flag', (tester) async {
      final RecordingScreenPrivacy privacy = RecordingScreenPrivacy();
      final FakePayroll payroll = FakePayroll(
        periods: <Map<String, Object?>>[payrollPeriodBody(status: 'CALCULATED')],
      );
      await pumpHr(tester, payroll: payroll, privacy: privacy, location: '/more/hr/payroll/pp-1');

      expect(privacy.calls, <bool>[true]);
      expect(find.text('PR-0001'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      expect(privacy.calls, <bool>[true, false]);
    });
  });
}
