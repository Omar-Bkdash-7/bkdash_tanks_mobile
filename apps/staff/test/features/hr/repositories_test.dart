import 'dart:convert';
import 'dart:typed_data';

import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_staff/features/hr/data/attendance_repository.dart';
import 'package:bkdash_staff/features/hr/data/payroll_repository.dart';
import 'package:bkdash_staff/features/hr/data/wage_adjustments_repository.dart';
import 'package:bkdash_staff/features/hr/data/workers_repository.dart';
import 'package:bkdash_staff/features/hr/domain/attendance.dart';
import 'package:bkdash_staff/features/hr/domain/payroll.dart';
import 'package:bkdash_staff/features/hr/domain/wage_adjustment.dart';
import 'package:bkdash_staff/features/hr/domain/worker.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/hr_harness.dart';

/// Answers every request with one fixed body and keeps the request for the
/// route, body and idempotency checks.
final class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.answer);

  Object? Function(RequestOptions options) answer;
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final Object? body = answer(options);
    if (body is ResponseBody) return body;
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Dio _dio(_FakeAdapter adapter) {
  final Dio dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
  dio.httpClientAdapter = adapter;
  return dio;
}

void _expectKeyed(RequestOptions request, String key) {
  expect(request.headers[Idempotency.header], key);
  expect(request.extra[Idempotency.extraKey], key);
}

void main() {
  group('WorkersRepository', () {
    test('writes send one key in the header and in the request extra', () async {
      final _FakeAdapter adapter = _FakeAdapter((options) {
        if (options.path.endsWith('/rates')) {
          return <String, Object?>{'rate': rateBody(id: 'r-new')};
        }
        return <String, Object?>{'worker': workerBody()};
      });
      final WorkersRepository repository = WorkersRepository(_dio(adapter));
      const WorkerWrite write = WorkerWrite(
        code: 'W-010',
        fullName: 'Sara Ali',
        payType: PayType.monthly,
        payCurrency: 'USD',
      );

      await repository.create(write, idempotencyKey: 'workers-create-key');
      await repository.update('w-1', write, idempotencyKey: 'workers-update-key');
      await repository.addRate(
        'w-1',
        WorkerRateWrite(rate: '55000', currency: 'SYP', effectiveFrom: BusinessDate(2026, 5, 10)),
        idempotencyKey: 'workers-rate-key',
      );

      expect(adapter.requests, hasLength(3));
      expect(adapter.requests[0].method, 'POST');
      expect(adapter.requests[0].path, '/v1/workers');
      expect(adapter.requests[0].data, write.toJson(includeNulls: false));
      _expectKeyed(adapter.requests[0], 'workers-create-key');
      expect(adapter.requests[1].method, 'PATCH');
      expect(adapter.requests[1].path, '/v1/workers/w-1');
      expect(adapter.requests[1].data, write.toJson(includeNulls: true));
      _expectKeyed(adapter.requests[1], 'workers-update-key');
      expect(adapter.requests[2].method, 'POST');
      expect(adapter.requests[2].path, '/v1/workers/w-1/rates');
      _expectKeyed(adapter.requests[2], 'workers-rate-key');
    });
  });

  group('AttendanceRepository', () {
    test('record and bulk send one key in the header and in the request extra', () async {
      final _FakeAdapter adapter = _FakeAdapter((options) {
        if (options.path == '/v1/attendance/bulk') {
          return <String, Object?>{'recorded': 2};
        }
        return <String, Object?>{'record': attendanceRecordBody()};
      });
      final AttendanceRepository repository = AttendanceRepository(_dio(adapter));
      final AttendanceRecordWrite record = AttendanceRecordWrite(
        workerId: 'w-1',
        workDate: BusinessDate(2026, 5, 10),
        status: AttendanceStatus.present,
      );

      await repository.record(record, idempotencyKey: 'attendance-record-key');
      final int count = await repository.submitBulk(
        AttendanceBulkWrite(
          workDate: BusinessDate(2026, 5, 10),
          records: <AttendanceRecordWrite>[record],
        ),
        idempotencyKey: 'attendance-bulk-key',
      );

      expect(count, 2);
      expect(adapter.requests[0].method, 'POST');
      expect(adapter.requests[0].path, '/v1/attendance');
      expect(adapter.requests[0].data, record.toJson());
      _expectKeyed(adapter.requests[0], 'attendance-record-key');
      expect(adapter.requests[1].method, 'POST');
      expect(adapter.requests[1].path, '/v1/attendance/bulk');
      _expectKeyed(adapter.requests[1], 'attendance-bulk-key');
    });
  });

  group('WageAdjustmentsRepository', () {
    test('create and void send one key in the header and in the request extra', () async {
      final _FakeAdapter adapter = _FakeAdapter(
        (_) => <String, Object?>{'adjustment': adjustmentBody()},
      );
      final WageAdjustmentsRepository repository = WageAdjustmentsRepository(_dio(adapter));
      final WageAdjustmentWrite write = WageAdjustmentWrite(
        workerId: 'w-1',
        kind: WageAdjustmentKind.advance,
        amount: '50000.00',
        currency: 'SYP',
        fxRate: '1',
        businessDate: BusinessDate(2026, 5, 10),
        method: WagePaymentMethod.cash,
        accountId: 'acc-1',
      );

      await repository.create(write, idempotencyKey: 'adjustment-create-key');
      await repository.voidAdjustment(
        'adj-1',
        reason: 'wrong amount',
        idempotencyKey: 'adjustment-void-key',
      );

      expect(adapter.requests, hasLength(2));
      expect(adapter.requests[0].method, 'POST');
      expect(adapter.requests[0].path, '/v1/wage-adjustments');
      expect(adapter.requests[0].data, write.toJson());
      _expectKeyed(adapter.requests[0], 'adjustment-create-key');
      expect(adapter.requests[1].method, 'POST');
      expect(adapter.requests[1].path, '/v1/wage-adjustments/adj-1/void');
      expect(adapter.requests[1].data, <String, Object?>{'reason': 'wrong amount'});
      _expectKeyed(adapter.requests[1], 'adjustment-void-key');
    });
  });

  group('PayrollRepository', () {
    test('every write sends one key in the header and in the request extra', () async {
      final _FakeAdapter adapter = _FakeAdapter((options) {
        if (options.path.endsWith('/calculate')) {
          return <String, Object?>{
            'period': payrollPeriodBody(status: 'CALCULATED'),
            'items': 1,
            'totalNetBase': '1025000.00',
          };
        }
        if (options.path.endsWith('/pay')) {
          return <String, Object?>{
            'item': payrollItemBody(status: 'PAID'),
            'period': payrollPeriodBody(status: 'PAID'),
          };
        }
        return <String, Object?>{'period': payrollPeriodBody()};
      });
      final PayrollRepository repository = PayrollRepository(_dio(adapter));

      await repository.create(
        PayrollCreateWrite(
          name: 'May payroll',
          startDate: BusinessDate(2026, 5, 1),
          endDate: BusinessDate(2026, 5, 31),
        ),
        idempotencyKey: 'payroll-create-key',
      );
      final PayrollCalculation calculation = await repository.calculate(
        'pp-1',
        fxRates: <String, String>{'USD': '15000'},
        idempotencyKey: 'payroll-calc-key',
      );
      await repository.approve('pp-1', idempotencyKey: 'payroll-approve-key');
      await repository.cancel('pp-1', reason: 'wrong month', idempotencyKey: 'payroll-cancel-key');
      final PayrollPayment payment = await repository.payItem(
        'pi-1',
        const PayrollItemPayWrite(method: WagePaymentMethod.cash, accountId: 'acc-1'),
        idempotencyKey: 'payroll-pay-key',
      );

      expect(calculation.itemCount, 1);
      expect(payment.item.status, PayrollItemStatus.paid);
      expect(adapter.requests, hasLength(5));
      expect(adapter.requests[0].method, 'POST');
      expect(adapter.requests[0].path, '/v1/payroll');
      _expectKeyed(adapter.requests[0], 'payroll-create-key');
      expect(adapter.requests[1].method, 'POST');
      expect(adapter.requests[1].path, '/v1/payroll/pp-1/calculate');
      expect(adapter.requests[1].data, <String, Object?>{
        'fxRates': <String, String>{'USD': '15000'},
      });
      _expectKeyed(adapter.requests[1], 'payroll-calc-key');
      expect(adapter.requests[2].method, 'POST');
      expect(adapter.requests[2].path, '/v1/payroll/pp-1/approve');
      _expectKeyed(adapter.requests[2], 'payroll-approve-key');
      expect(adapter.requests[3].method, 'POST');
      expect(adapter.requests[3].path, '/v1/payroll/pp-1/cancel');
      expect(adapter.requests[3].data, <String, Object?>{'reason': 'wrong month'});
      _expectKeyed(adapter.requests[3], 'payroll-cancel-key');
      expect(adapter.requests[4].method, 'POST');
      expect(adapter.requests[4].path, '/v1/payroll/items/pi-1/pay');
      expect(adapter.requests[4].data, <String, Object?>{'method': 'CASH', 'accountId': 'acc-1'});
      _expectKeyed(adapter.requests[4], 'payroll-pay-key');
    });
  });
}
