import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_staff/features/hr/domain/wage_adjustment.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/hr_harness.dart';

FakeWorkers _workers() => FakeWorkers(
  rows: <Map<String, Object?>>[
    workerBody(),
    workerBody(id: 'w-2', code: 'W-002', fullName: 'Sara Ali', payCurrency: 'USD'),
  ],
);

FakeAdjustments _adjustments() => FakeAdjustments(
  rows: <Map<String, Object?>>[
    adjustmentBody(),
    adjustmentBody(
      id: 'adj-2',
      workerId: 'w-2',
      kind: 'BONUS',
      amount: '100.00',
      currency: 'USD',
      fxRate: '15000',
      businessDate: '2026-05-11',
      method: null,
      accountId: null,
      reason: 'Eid',
    ),
    adjustmentBody(
      id: 'adj-3',
      workerId: 'w-1',
      kind: 'DEDUCTION',
      amount: '25000.00',
      businessDate: '2026-05-12',
      status: 'VOIDED',
      method: null,
      accountId: null,
      voidReason: 'wrong amount',
    ),
  ],
);

void main() {
  group('WageAdjustmentsScreen (S7.3)', () {
    testWidgets('lists adjustments with formatted money and filters by kind and status', (
      tester,
    ) async {
      final FakeAdjustments adjustments = _adjustments();
      await pumpHr(
        tester,
        workers: _workers(),
        adjustments: adjustments,
        location: '/more/hr/adjustments',
      );

      expect(find.text('Wage adjustments'), findsOneWidget);
      expect(find.byKey(const Key('adjustment_row_adj-1')), findsOneWidget);
      expect(find.byKey(const Key('adjustment_row_adj-2')), findsOneWidget);
      expect(find.byKey(const Key('adjustment_row_adj-3')), findsOneWidget);
      expect(find.textContaining('50,000.00'), findsOneWidget);
      expect(find.textContaining('100.00'), findsOneWidget);

      await tester.tap(find.byKey(const Key('adjustments_kind_BONUS')));
      await tester.pumpAndSettle();
      expect(adjustments.lastKind, WageAdjustmentKind.bonus);
      expect(find.byKey(const Key('adjustment_row_adj-2')), findsOneWidget);
      expect(find.byKey(const Key('adjustment_row_adj-1')), findsNothing);

      await tester.tap(find.byKey(const Key('adjustments_filter_clear')));
      await tester.pumpAndSettle();
      expect(adjustments.lastKind, isNull);
      expect(find.byKey(const Key('adjustment_row_adj-1')), findsOneWidget);
      expect(find.byKey(const Key('adjustments_filter_clear')), findsNothing);

      await tester.tap(find.byKey(const Key('adjustments_status_VOIDED')));
      await tester.pumpAndSettle();
      expect(adjustments.lastStatus, WageAdjustmentStatus.voided);
      expect(find.byKey(const Key('adjustment_row_adj-3')), findsOneWidget);
      expect(find.byKey(const Key('adjustment_row_adj-1')), findsNothing);
    });

    testWidgets('filters by worker through the picker', (tester) async {
      final FakeAdjustments adjustments = _adjustments();
      await pumpHr(
        tester,
        workers: _workers(),
        adjustments: adjustments,
        location: '/more/hr/adjustments',
      );

      await tester.tap(find.byKey(const Key('adjustments_filter_worker')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('worker_pick_w-1')));
      await tester.pumpAndSettle();

      expect(adjustments.lastWorkerId, 'w-1');
      expect(find.byKey(const Key('adjustment_row_adj-1')), findsOneWidget);
      expect(find.byKey(const Key('adjustment_row_adj-3')), findsOneWidget);
      expect(find.byKey(const Key('adjustment_row_adj-2')), findsNothing);
    });

    testWidgets('without hr:write there is no create action and the sheet cannot void', (
      tester,
    ) async {
      await pumpHr(
        tester,
        workers: _workers(),
        adjustments: _adjustments(),
        permissions: const <String>['hr:read'],
        location: '/more/hr/adjustments',
      );

      expect(find.byKey(const Key('adjustment_new')), findsNothing);
      await tester.tap(find.byKey(const Key('adjustment_row_adj-1')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('adjustment_sheet_adj-1')), findsOneWidget);
      expect(find.byKey(const Key('adjustment_void')), findsNothing);
    });

    testWidgets('a void asks for a reason, sends one key and closes the sheet', (tester) async {
      final FakeAdjustments adjustments = _adjustments();
      await pumpHr(
        tester,
        workers: _workers(),
        adjustments: adjustments,
        location: '/more/hr/adjustments',
      );

      await tester.tap(find.byKey(const Key('adjustment_row_adj-1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('adjustment_void')));
      await tester.pumpAndSettle();

      expect(find.text('Void this adjustment?'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'duplicate entry');
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(FilledButton, 'Void adjustment'),
        ),
      );
      await tester.pumpAndSettle();

      expect(adjustments.lastVoidedId, 'adj-1');
      expect(adjustments.lastVoidReason, 'duplicate entry');
      expect(adjustments.keys, hasLength(1));
      expect(adjustments.keys.single, isNotEmpty);
      expect(find.byKey(const Key('adjustment_sheet_adj-1')), findsNothing);
      expect(find.text('The adjustment was voided.'), findsOneWidget);
    });

    testWidgets('a stale void refusal shows the contract sentence and refreshes', (tester) async {
      final FakeAdjustments adjustments = _adjustments()
        ..voidFailure = const BusinessFailure('already_voided');
      await pumpHr(
        tester,
        workers: _workers(),
        adjustments: adjustments,
        location: '/more/hr/adjustments',
      );
      final int before = adjustments.listCalls;

      await tester.tap(find.byKey(const Key('adjustment_row_adj-1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('adjustment_void')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'already voided');
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(FilledButton, 'Void adjustment'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('The document is already voided'), findsOneWidget);
      expect(find.byKey(const Key('adjustment_sheet_adj-1')), findsNothing);
      expect(adjustments.listCalls, greaterThan(before));
    });

    testWidgets('an applied adjustment explains why it cannot be voided', (tester) async {
      await pumpHr(
        tester,
        workers: _workers(),
        adjustments: FakeAdjustments(
          rows: <Map<String, Object?>>[adjustmentBody(status: 'APPLIED', payrollItemId: 'pi-1')],
        ),
        location: '/more/hr/adjustments',
      );

      await tester.tap(find.byKey(const Key('adjustment_row_adj-1')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('adjustment_void')), findsNothing);
      expect(find.text('Applied by payroll and cannot be voided.'), findsOneWidget);
    });
  });

  group('AdjustmentFormScreen (S7.3)', () {
    testWidgets('records an advance with method, account and one key', (tester) async {
      final FakeAdjustments adjustments = FakeAdjustments();
      await pumpHr(
        tester,
        workers: _workers(),
        adjustments: adjustments,
        location: '/more/hr/adjustments/new',
      );

      await tester.tap(find.byKey(const Key('adjustment_pick_worker')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('worker_pick_w-1')));
      await tester.pumpAndSettle();
      expect(find.text('Ahmad Khaled'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('adjustment_amount')), '1500.25');
      await tester.tap(find.byKey(const Key('adjustment_method_BANK_TRANSFER')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('adjustment_account')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CASH-SYP · Main cashbox (SYP)').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('adjustment_reason')), 'Travel');
      await tester.ensureVisible(find.byKey(const Key('adjustment_save')));
      await tester.tap(find.byKey(const Key('adjustment_save')));
      await tester.tap(find.byKey(const Key('adjustment_save')));
      await tester.pumpAndSettle();

      expect(adjustments.keys, hasLength(1));
      expect(adjustments.keys.single, isNotEmpty);
      final WageAdjustmentWrite write = adjustments.lastCreate!;
      expect(write.workerId, 'w-1');
      expect(write.kind, WageAdjustmentKind.advance);
      expect(write.amount, '1500.25');
      expect(write.currency, 'SYP');
      expect(write.fxRate, '1');
      expect(write.businessDate.iso8601, '2026-05-10');
      expect(write.method, WagePaymentMethod.bankTransfer);
      expect(write.accountId, 'acc-1');
      expect(write.reason, 'Travel');
      final Map<String, Object?> body = write.toJson();
      expect(body['method'], 'BANK_TRANSFER');
      expect(body['accountId'], 'acc-1');
      expect(find.text('The adjustment was recorded.'), findsOneWidget);
      expect(find.text('Wage adjustments'), findsOneWidget);
    });

    testWidgets('a bonus in USD sends the rate and no method or account', (tester) async {
      final FakeAdjustments adjustments = FakeAdjustments();
      await pumpHr(
        tester,
        workers: _workers(),
        adjustments: adjustments,
        location: '/more/hr/adjustments/new',
      );

      await tester.tap(find.byKey(const Key('adjustment_pick_worker')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('worker_pick_w-1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('adjustment_kind_BONUS')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('adjustment_method_CASH')), findsNothing);
      expect(find.byKey(const Key('adjustment_account')), findsNothing);

      await tester.tap(find.text('USD'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('adjustment_amount')), '100');
      await tester.enterText(find.byKey(const Key('adjustment_fx_rate')), '15000');
      await tester.ensureVisible(find.byKey(const Key('adjustment_save')));
      await tester.tap(find.byKey(const Key('adjustment_save')));
      await tester.pumpAndSettle();

      final WageAdjustmentWrite write = adjustments.lastCreate!;
      expect(write.kind, WageAdjustmentKind.bonus);
      expect(write.currency, 'USD');
      expect(write.fxRate, '15000');
      expect(write.method, isNull);
      expect(write.accountId, isNull);
      final Map<String, Object?> body = write.toJson();
      expect(body.containsKey('method'), isFalse);
      expect(body.containsKey('accountId'), isFalse);
    });

    testWidgets('stops an empty amount and a missing worker before the network', (tester) async {
      final FakeAdjustments adjustments = FakeAdjustments();
      await pumpHr(
        tester,
        workers: _workers(),
        adjustments: adjustments,
        location: '/more/hr/adjustments/new',
      );

      await tester.ensureVisible(find.byKey(const Key('adjustment_save')));
      await tester.tap(find.byKey(const Key('adjustment_save')));
      await tester.pumpAndSettle();
      expect(find.text('Enter an amount above zero.'), findsOneWidget);
      expect(adjustments.lastCreate, isNull);

      await tester.enterText(find.byKey(const Key('adjustment_amount')), '100');
      await tester.ensureVisible(find.byKey(const Key('adjustment_save')));
      await tester.tap(find.byKey(const Key('adjustment_save')));
      await tester.pumpAndSettle();

      expect(find.text('Choose a worker first.'), findsOneWidget);
      expect(adjustments.lastCreate, isNull);
      expect(adjustments.keys, isEmpty);
    });

    testWidgets('without hr:write the save action never writes', (tester) async {
      final FakeAdjustments adjustments = FakeAdjustments();
      await pumpHr(
        tester,
        workers: _workers(),
        adjustments: adjustments,
        permissions: const <String>['hr:read'],
        location: '/more/hr/adjustments/new',
      );

      await tester.tap(find.byKey(const Key('adjustment_pick_worker')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('worker_pick_w-1')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('adjustment_amount')), '100');
      await tester.ensureVisible(find.byKey(const Key('adjustment_save')));
      await tester.tap(find.byKey(const Key('adjustment_save')));
      await tester.pumpAndSettle();

      expect(adjustments.lastCreate, isNull);
    });

    testWidgets('filters advance accounts by currency and resets the selection on switch', (
      tester,
    ) async {
      final FakeAdjustments adjustments = FakeAdjustments();
      await pumpHr(
        tester,
        workers: _workers(),
        adjustments: adjustments,
        location: '/more/hr/adjustments/new',
      );

      await tester.tap(find.byKey(const Key('adjustment_pick_worker')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('worker_pick_w-1')));
      await tester.pumpAndSettle();

      // SYP is the default currency: only the SYP cashbox is offered.
      await tester.tap(find.byKey(const Key('adjustment_account')));
      await tester.pumpAndSettle();
      expect(find.text('CASH-SYP · Main cashbox (SYP)'), findsWidgets);
      expect(find.text('BANK-USD · Bank in USD (USD)'), findsNothing);
      await tester.tap(find.text('CASH-SYP · Main cashbox (SYP)').last);
      await tester.pumpAndSettle();

      // Switching currency drops the old selection and offers only the new
      // currency's accounts.
      await tester.tap(find.text('USD'));
      await tester.pumpAndSettle();
      expect(find.text('CASH-SYP · Main cashbox (SYP)'), findsNothing);
      expect(find.text('No account'), findsOneWidget);
      await tester.tap(find.byKey(const Key('adjustment_account')));
      await tester.pumpAndSettle();
      expect(find.text('CASH-SYP · Main cashbox (SYP)'), findsNothing);
      await tester.tap(find.text('BANK-USD · Bank in USD (USD)').last);
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('adjustment_amount')), '100');
      await tester.enterText(find.byKey(const Key('adjustment_fx_rate')), '15000');
      await tester.ensureVisible(find.byKey(const Key('adjustment_save')));
      await tester.tap(find.byKey(const Key('adjustment_save')));
      await tester.pumpAndSettle();

      final WageAdjustmentWrite write = adjustments.lastCreate!;
      expect(write.currency, 'USD');
      expect(write.fxRate, '15000');
      expect(write.accountId, 'acc-2');
      expect(write.toJson()['accountId'], 'acc-2');
    });

    testWidgets('defaults the business date to the local device day', (tester) async {
      final DateTime instant = DateTime.utc(2026, 5, 10, 22, 30);
      final DateTime local = instant.toLocal();
      final String expected = BusinessDate(local.year, local.month, local.day).iso8601;
      final FakeAdjustments adjustments = FakeAdjustments();
      await pumpHr(
        tester,
        workers: _workers(),
        adjustments: adjustments,
        location: '/more/hr/adjustments/new',
        now: instant,
      );

      await tester.tap(find.byKey(const Key('adjustment_pick_worker')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('worker_pick_w-1')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('adjustment_amount')), '100');
      await tester.ensureVisible(find.byKey(const Key('adjustment_save')));
      await tester.tap(find.byKey(const Key('adjustment_save')));
      await tester.pumpAndSettle();

      expect(adjustments.lastCreate!.businessDate.iso8601, expected);
    });

    testWidgets('prefills the official rate for a secondary currency and resets on a switch', (
      tester,
    ) async {
      final FakeAdjustments adjustments = FakeAdjustments();
      await pumpHr(
        tester,
        workers: _workers(),
        adjustments: adjustments,
        location: '/more/hr/adjustments/new',
      );
      String rateText() => tester
          .widget<EditableText>(
            find.descendant(
              of: find.byKey(const Key('adjustment_fx_rate')),
              matching: find.byType(EditableText),
            ),
          )
          .controller
          .text;

      expect(rateText(), '1');
      await tester.tap(find.text('USD'));
      await tester.pumpAndSettle();
      expect(rateText(), '12500');
      expect(find.text('Official rate: 12500'), findsOneWidget);

      await tester.tap(find.text('SYP'));
      await tester.pumpAndSettle();
      expect(rateText(), '1');

      await tester.tap(find.text('USD'));
      await tester.pumpAndSettle();
      expect(rateText(), '12500');
      await tester.enterText(find.byKey(const Key('adjustment_fx_rate')), '13000');
      await tester.pump();
      expect(rateText(), '13000');
    });
  });
}
