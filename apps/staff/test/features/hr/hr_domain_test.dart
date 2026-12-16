import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:bkdash_staff/app/routes.dart';
import 'package:bkdash_staff/features/hr/data/attendance_draft_store.dart';
import 'package:bkdash_staff/features/hr/domain/attendance.dart';
import 'package:bkdash_staff/features/hr/domain/payroll.dart';
import 'package:bkdash_staff/features/hr/domain/wage_adjustment.dart';
import 'package:bkdash_staff/features/hr/domain/worker.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/hr_harness.dart';

void main() {
  group('S7.1 worker domain', () {
    test('parses a worker and fails loudly on a contract break', () {
      final Worker worker = Worker.fromJson(workerBody());

      expect(worker.workerId, 'w-1');
      expect(worker.status, WorkerStatus.active);
      expect(worker.payType, PayType.daily);
      expect(worker.hireDate?.iso8601, '2026-01-01');

      final Map<String, Object?> missingNullable = Map<String, Object?>.of(workerBody())
        ..remove('phone');
      expect(() => Worker.fromJson(missingNullable), throwsFormatException);
      expect(() => Worker.fromJson(workerBody(status: 'GONE')), throwsFormatException);
    });

    test('create omits absent optionals while update clears with null and no code', () {
      const WorkerWrite write = WorkerWrite(
        code: 'W-010',
        fullName: 'Sara Ali',
        payType: PayType.monthly,
        payCurrency: 'USD',
      );

      final Map<String, Object?> create = write.toJson(includeNulls: false);
      expect(create['code'], 'W-010');
      expect(create.containsKey('phone'), isFalse);
      expect(create.containsKey('notes'), isFalse);
      expect(create['payType'], 'MONTHLY');

      final Map<String, Object?> update = write.toJson(includeNulls: true);
      expect(update.containsKey('code'), isFalse);
      expect(update.containsKey('phone'), isTrue);
      expect(update['phone'], isNull);
      expect(update.containsKey('terminationDate'), isTrue);
    });

    test('a worker rate period sends only the fields the contract takes', () {
      final WorkerRateWrite write = WorkerRateWrite(
        rate: '60000.00',
        currency: 'SYP',
        effectiveFrom: BusinessDate.parse('2026-03-01'),
      );

      expect(write.toJson(), <String, Object?>{
        'rate': '60000.00',
        'currency': 'SYP',
        'effectiveFrom': '2026-03-01',
      });
    });
  });

  group('S7.2 attendance domain', () {
    test('a single record and a bulk day trim their optional fields', () {
      final AttendanceRecordWrite record = AttendanceRecordWrite(
        workerId: 'w-1',
        workDate: BusinessDate.parse('2026-05-10'),
        status: AttendanceStatus.halfDay,
        overtimeHours: ' 2.5 ',
        note: '  half shift  ',
      );

      expect(record.toJson(), <String, Object?>{
        'workerId': 'w-1',
        'workDate': '2026-05-10',
        'status': 'HALF_DAY',
        'overtimeHours': '2.5',
        'note': 'half shift',
      });

      final AttendanceBulkWrite bulk = AttendanceBulkWrite(
        workDate: BusinessDate.parse('2026-05-10'),
        records: <AttendanceRecordWrite>[
          AttendanceRecordWrite(
            workerId: 'w-2',
            workDate: BusinessDate.parse('2026-05-10'),
            status: AttendanceStatus.absent,
          ),
        ],
      );
      final Map<String, Object?> body = bulk.toJson();
      expect(body['workDate'], '2026-05-10');
      final Map<String, Object?> first =
          (body['records']! as List<Object?>).single! as Map<String, Object?>;
      expect(first, <String, Object?>{'workerId': 'w-2', 'status': 'ABSENT'});
    });

    test('a draft record round-trips and drops empty extras', () {
      final AttendanceDraftRecord record = const AttendanceDraftRecord().withDate(
        BusinessDate.parse('2026-05-10'),
        const <String, AttendanceDraftEntry>{
          'w-1': AttendanceDraftEntry(
            status: AttendanceStatus.present,
            overtimeHours: ' ',
            note: '',
          ),
          'w-2': AttendanceDraftEntry(
            status: AttendanceStatus.paidLeave,
            overtimeHours: '1.5',
            note: 'Eid',
          ),
        },
      );

      final AttendanceDraftRecord decoded = AttendanceDraftRecord.fromJson(record.toJson());
      expect(decoded.days.keys, <String>['2026-05-10']);
      final Map<String, AttendanceDraftEntry> day = decoded.forDate(
        BusinessDate.parse('2026-05-10'),
      );
      expect(day['w-1']!.status, AttendanceStatus.present);
      expect(day['w-1']!.overtimeHours, isNull);
      expect(day['w-1']!.note, isNull);
      expect(day['w-2']!.overtimeHours, '1.5');
      expect(day['w-2']!.note, 'Eid');

      final AttendanceDraftRecord cleared = record.withDate(
        BusinessDate.parse('2026-05-10'),
        const <String, AttendanceDraftEntry>{},
      );
      expect(cleared.isEmpty, isTrue);
    });

    test('a draft record keeps only the newest work dates', () {
      AttendanceDraftRecord record = const AttendanceDraftRecord();
      final AttendanceDraftEntry entry = AttendanceDraftEntry(status: AttendanceStatus.present);
      for (int day = 1; day <= AttendanceDraftRecord.maxDays + 1; day++) {
        record = record.withDate(
          BusinessDate(2026, 1, 1).addDays(day - 1),
          <String, AttendanceDraftEntry>{'w-1': entry},
        );
      }

      expect(record.days, hasLength(AttendanceDraftRecord.maxDays));
      expect(record.days.containsKey('2026-01-01'), isFalse);
      expect(record.days.containsKey('2026-01-02'), isTrue);
      expect(record.days.containsKey('2026-02-01'), isTrue);

      // Re-marking an existing date never evicts a newer one.
      final AttendanceDraftRecord updated = record.withDate(
        BusinessDate(2026, 1, 2),
        <String, AttendanceDraftEntry>{
          'w-1': entry,
          'w-2': AttendanceDraftEntry(status: AttendanceStatus.absent),
        },
      );
      expect(updated.days, hasLength(AttendanceDraftRecord.maxDays));
      expect(updated.forDate(BusinessDate(2026, 1, 2)), hasLength(2));
      expect(updated.days.containsKey('2026-02-01'), isTrue);
    });

    test('refuses an unknown attendance status', () {
      expect(() => AttendanceStatus.parse('SLEEPING'), throwsFormatException);
      expect(AttendanceStatus.tryParse('SLEEPING'), isNull);
    });
  });

  group('S7.3 wage adjustment domain', () {
    test('an advance sends its method and account; other kinds send neither', () {
      final WageAdjustmentWrite advance = WageAdjustmentWrite(
        workerId: 'w-1',
        kind: WageAdjustmentKind.advance,
        amount: '50000.50',
        currency: 'SYP',
        fxRate: '1',
        businessDate: BusinessDate.parse('2026-05-10'),
        method: WagePaymentMethod.cash,
        accountId: 'acc-1',
        reason: '  Travel  ',
      );

      expect(advance.toJson(), <String, Object?>{
        'workerId': 'w-1',
        'kind': 'ADVANCE',
        'amount': '50000.50',
        'currency': 'SYP',
        'fxRate': '1',
        'businessDate': '2026-05-10',
        'method': 'CASH',
        'accountId': 'acc-1',
        'reason': 'Travel',
      });

      final WageAdjustmentWrite bonus = WageAdjustmentWrite(
        workerId: 'w-2',
        kind: WageAdjustmentKind.bonus,
        amount: '100.00',
        currency: 'USD',
        fxRate: '15000',
        businessDate: BusinessDate.parse('2026-05-10'),
      );
      final Map<String, Object?> body = bonus.toJson();
      expect(body.containsKey('method'), isFalse);
      expect(body.containsKey('accountId'), isFalse);
      expect(body.containsKey('reason'), isFalse);
    });

    test('parses the adjustment state and rejects an unknown kind', () {
      final WageAdjustment adjustment = WageAdjustment.fromJson(
        adjustmentBody(status: 'APPLIED', payrollItemId: 'pi-1'),
      );
      expect(adjustment.kind, WageAdjustmentKind.advance);
      expect(adjustment.status, WageAdjustmentStatus.applied);
      expect(adjustment.payrollItemId, 'pi-1');
      expect(WageAdjustment.fromJson(adjustmentBody(status: 'VOIDED')).isVoided, isTrue);
      expect(() => WageAdjustment.fromJson(adjustmentBody(kind: 'LOAN')), throwsFormatException);
      expect(WageAdjustment.fromJson(adjustmentBody(method: null)).method, isNull);
      final Map<String, Object?> missingMethod = Map<String, Object?>.of(adjustmentBody())
        ..remove('method');
      expect(() => WageAdjustment.fromJson(missingMethod), throwsFormatException);
    });
  });

  group('S7.4 payroll domain', () {
    test('parses a period and a snapshot item', () {
      final PayrollPeriod period = PayrollPeriod.fromJson(payrollPeriodBody(status: 'CALCULATED'));
      expect(period.status, PayrollStatus.calculated);
      expect(period.startDate.iso8601, '2026-05-01');
      expect(period.version, 1);

      final PayrollItem item = PayrollItem.fromJson(payrollItemBody());
      expect(item.payType, PayType.daily);
      expect(item.status, PayrollItemStatus.pending);
      expect(item.netAmount, '1025000.00');
      expect(
        () => PayrollPeriod.fromJson(payrollPeriodBody(status: 'OPEN')),
        throwsFormatException,
      );
    });

    test('sums net pay per currency and in the base currency as decimals', () {
      final PayrollPeriodDetail detail = PayrollPeriodDetail.fromJson(<String, Object?>{
        'period': payrollPeriodBody(status: 'CALCULATED'),
        'items': <Map<String, Object?>>[
          payrollItemBody(netAmount: '100.50', netBase: '100.50'),
          payrollItemBody(
            id: 'pi-2',
            workerId: 'w-2',
            currency: 'SYP',
            netAmount: '200.25',
            netBase: '200.25',
          ),
          payrollItemBody(
            id: 'pi-3',
            workerId: 'w-3',
            currency: 'USD',
            netAmount: '50.00',
            netBase: '750000.00',
          ),
        ],
      });

      final Map<String, String> totals = detail.netTotalsByCurrency();
      expect(totals.keys, <String>['SYP', 'USD']);
      expect(Decimal.parse(totals['SYP']!), Decimal.parse('300.75'));
      expect(Decimal.parse(totals['USD']!), Decimal.parse('50'));
      expect(Decimal.parse(detail.totalNetBase()), Decimal.parse('750300.75'));
    });

    test('a create body carries the name and dates only', () {
      final PayrollCreateWrite write = PayrollCreateWrite(
        name: 'May payroll',
        startDate: BusinessDate.parse('2026-05-01'),
        endDate: BusinessDate.parse('2026-05-31'),
      );
      expect(write.toJson(), <String, Object?>{
        'name': 'May payroll',
        'startDate': '2026-05-01',
        'endDate': '2026-05-31',
      });
    });
  });

  group('HR routes', () {
    test('every HR target survives the login redirect', () {
      final List<String> targets = <String>[
        AppRoutes.hr,
        AppRoutes.workerNew,
        AppRoutes.worker('w-1'),
        AppRoutes.workerEdit('w-1'),
        AppRoutes.attendance,
        AppRoutes.wageAdjustments,
        AppRoutes.wageAdjustmentNew,
        AppRoutes.payroll,
        AppRoutes.payrollNew,
        AppRoutes.payrollPeriod('pp-1'),
        '${AppRoutes.hr}?action=attendance',
      ];
      for (final target in targets) {
        expect(AppRoutes.intendedTarget(target), target);
      }
      expect(AppRoutes.intendedTarget('/more/hr/../login'), isNull);
      expect(AppRoutes.intendedTarget('/more/hrx'), isNull);
    });
  });
}
