import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:bkdash_staff/features/hr/domain/payroll.dart';
import 'package:bkdash_staff/features/hr/domain/wage_adjustment.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/hr_harness.dart';

void main() {
  group('S7.5 payroll payment domain', () {
    test('a pay body carries trimmed optionals and omits the empty ones', () {
      final PayrollItemPayWrite write = PayrollItemPayWrite(
        method: WagePaymentMethod.bankTransfer,
        accountId: 'acc-1',
        reference: ' TRX-1 ',
        businessDate: BusinessDate(2026, 5, 10),
        note: ' May wages ',
      );

      expect(write.toJson(), <String, Object?>{
        'method': 'BANK_TRANSFER',
        'accountId': 'acc-1',
        'reference': 'TRX-1',
        'businessDate': '2026-05-10',
        'note': 'May wages',
      });

      expect(
        const PayrollItemPayWrite(
          method: WagePaymentMethod.cash,
          reference: '  ',
          note: '',
        ).toJson(),
        <String, Object?>{'method': 'CASH'},
      );
    });

    test('a payment parses the updated item and its period', () {
      final PayrollPayment payment = PayrollPayment.fromJson(<String, Object?>{
        'item': payrollItemBody(status: 'PAID'),
        'period': payrollPeriodBody(status: 'PAID', paidAt: '2026-05-10T12:00:00.000Z'),
      });

      expect(payment.item.status, PayrollItemStatus.paid);
      expect(payment.item.netAmount, '1025000.00');
      expect(payment.period.status, PayrollStatus.paid);
      expect(payment.period.paidAt, '2026-05-10T12:00:00.000Z');
      expect(() => PayrollPayment.fromJson(<String, Object?>{}), throwsFormatException);
    });
  });

  group('Payroll payment UI (S7.5)', () {
    FakePayroll approvedPayroll() => FakePayroll(
      periods: <Map<String, Object?>>[
        payrollPeriodBody(status: 'APPROVED', confirmedAt: '2026-05-09T10:00:00.000Z'),
      ],
      items: <String, List<Map<String, Object?>>>{
        'pp-1': <Map<String, Object?>>[payrollItemBody()],
      },
    );

    testWidgets('pay is gated by payroll:pay, period status and item status', (tester) async {
      await pumpHr(
        tester,
        payroll: approvedPayroll(),
        permissions: const <String>['hr:read', 'payroll:approve'],
        location: '/more/hr/payroll/pp-1',
      );
      expect(find.byKey(const Key('payroll_pay_pi-1')), findsNothing);
      expect(find.byKey(const Key('payroll_receipt_pi-1')), findsNothing);

      await pumpHr(
        tester,
        payroll: FakePayroll(
          periods: <Map<String, Object?>>[payrollPeriodBody(status: 'CALCULATED')],
          items: <String, List<Map<String, Object?>>>{
            'pp-1': <Map<String, Object?>>[payrollItemBody()],
          },
        ),
        permissions: const <String>['hr:read', 'payroll:pay'],
        location: '/more/hr/payroll/pp-1',
      );
      expect(find.byKey(const Key('payroll_pay_pi-1')), findsNothing);

      await pumpHr(
        tester,
        payroll: FakePayroll(
          periods: <Map<String, Object?>>[payrollPeriodBody(status: 'APPROVED')],
          items: <String, List<Map<String, Object?>>>{
            'pp-1': <Map<String, Object?>>[payrollItemBody(status: 'PAID')],
          },
        ),
        permissions: const <String>['hr:read', 'payroll:pay'],
        location: '/more/hr/payroll/pp-1',
      );
      expect(find.byKey(const Key('payroll_pay_pi-1')), findsNothing);
      expect(find.byKey(const Key('payroll_receipt_pi-1')), findsOneWidget);
    });

    testWidgets('pays once after confirmation, with one key and the contract body', (tester) async {
      final FakePayroll payroll = approvedPayroll();
      final RecordingScreenPrivacy privacy = RecordingScreenPrivacy();
      await pumpHr(
        tester,
        payroll: payroll,
        privacy: privacy,
        permissions: const <String>['hr:read', 'payroll:pay'],
        location: '/more/hr/payroll/pp-1',
      );

      expect(find.byKey(const Key('payroll_pay_pi-1')), findsOneWidget);
      await tester.tap(find.byKey(const Key('payroll_pay_pi-1')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('payroll_pay_submit')), findsOneWidget);
      await tester.tap(find.byKey(const Key('payroll_pay_method_BANK_TRANSFER')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('payroll_pay_account')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CASH-SYP · Main cashbox (SYP)').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('payroll_pay_reference')), 'TRX-1');
      await tester.enterText(find.byKey(const Key('payroll_pay_note')), 'May wages');
      await tester.ensureVisible(find.byKey(const Key('payroll_pay_submit')));
      await tester.tap(find.byKey(const Key('payroll_pay_submit')));
      await tester.tap(find.byKey(const Key('payroll_pay_submit')), warnIfMissed: false);
      // The keyed button shows a progress ring while the sheet awaits the
      // confirmation; pump past the dialog transition instead of settling.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Pay this item?'), findsOneWidget);
      expect(payroll.payCalls, 0);
      expect(payroll.lastPayWrite, isNull);

      await tester.tap(find.byKey(const Key('payroll_pay_confirm')));
      await tester.pumpAndSettle();

      expect(payroll.payCalls, 1);
      expect(payroll.lastPayItemId, 'pi-1');
      expect(payroll.keys, hasLength(1));
      expect(payroll.keys.single, isNotEmpty);
      final PayrollItemPayWrite write = payroll.lastPayWrite!;
      expect(write.method, WagePaymentMethod.bankTransfer);
      expect(write.accountId, 'acc-1');
      expect(write.reference, 'TRX-1');
      expect(write.businessDate!.iso8601, '2026-05-10');
      expect(write.note, 'May wages');
      expect(find.text('The payment was recorded.'), findsOneWidget);
      expect(find.text('Paid'), findsWidgets);
      expect(find.byKey(const Key('payroll_pay_pi-1')), findsNothing);
      expect(find.byKey(const Key('payroll_receipt_pi-1')), findsOneWidget);
      expect(privacy.calls, <bool>[true]);
    });

    testWidgets('tapping the payment date row opens the calendar', (tester) async {
      await pumpHr(
        tester,
        payroll: approvedPayroll(),
        permissions: const <String>['hr:read', 'payroll:pay'],
        location: '/more/hr/payroll/pp-1',
      );

      await tester.tap(find.byKey(const Key('payroll_pay_pi-1')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Payment date'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Payment date'));
      await tester.pumpAndSettle();

      expect(find.byType(DatePickerDialog), findsOneWidget);
    });

    testWidgets('dismissing the confirmation sends nothing', (tester) async {
      final FakePayroll payroll = approvedPayroll();
      await pumpHr(
        tester,
        payroll: payroll,
        permissions: const <String>['hr:read', 'payroll:pay'],
        location: '/more/hr/payroll/pp-1',
      );

      await tester.tap(find.byKey(const Key('payroll_pay_pi-1')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('payroll_pay_submit')));
      await tester.tap(find.byKey(const Key('payroll_pay_submit')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Cancel').last);
      await tester.pumpAndSettle();

      expect(payroll.payCalls, 0);
      expect(payroll.keys, isEmpty);
      expect(find.byKey(const Key('payroll_pay_submit')), findsOneWidget);
    });

    testWidgets('an already-paid refusal shows the contract sentence and refreshes', (
      tester,
    ) async {
      final FakePayroll payroll = approvedPayroll()
        ..payFailure = const BusinessFailure('already_paid');
      await pumpHr(
        tester,
        payroll: payroll,
        permissions: const <String>['hr:read', 'payroll:pay'],
        location: '/more/hr/payroll/pp-1',
      );
      final int before = payroll.getCalls;

      await tester.tap(find.byKey(const Key('payroll_pay_pi-1')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('payroll_pay_submit')));
      await tester.tap(find.byKey(const Key('payroll_pay_submit')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(const Key('payroll_pay_confirm')));
      await tester.pumpAndSettle();

      expect(find.text('The document is already paid'), findsOneWidget);
      expect(payroll.getCalls, greaterThan(before));
      expect(find.byKey(const Key('payroll_pay_submit')), findsNothing);
    });

    testWidgets('a paid item opens its receipt and offers the PDF share', (tester) async {
      final FakePayroll payroll = FakePayroll(
        periods: <Map<String, Object?>>[
          payrollPeriodBody(status: 'PAID', paidAt: '2026-05-10T12:00:00.000Z'),
        ],
        items: <String, List<Map<String, Object?>>>{
          'pp-1': <Map<String, Object?>>[payrollItemBody(status: 'PAID')],
        },
      );
      await pumpHr(
        tester,
        payroll: payroll,
        permissions: const <String>['hr:read', 'payroll:pay'],
        location: '/more/hr/payroll/pp-1',
      );

      await tester.tap(find.byKey(const Key('payroll_receipt_pi-1')));
      await tester.pumpAndSettle();

      expect(find.text('Wage payment receipt'), findsWidgets);
      expect(find.text('Ahmad Khaled'), findsOneWidget);
      expect(find.textContaining('1,025,000.00'), findsWidgets);
      expect(find.text('Payment date'), findsOneWidget);
      expect(find.byKey(const Key('receipt_share_pdf')), findsOneWidget);

      final PayrollItem item = PayrollItem.fromJson(payrollItemBody(status: 'PAID'));
      expect(Decimal.parse(item.netAmount), Decimal.parse('1025000.00'));
    });
  });
}
