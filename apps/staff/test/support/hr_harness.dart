import 'package:bkdash_api_client/bkdash_api_client.dart' show SystemConfig;
import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_staff/app/bootstrap.dart';
import 'package:bkdash_staff/app/providers.dart';
import 'package:bkdash_staff/features/finance/application/accounts_controller.dart';
import 'package:bkdash_staff/features/finance/data/accounts_repository.dart' show AccountsSource;
import 'package:bkdash_staff/features/hr/application/adjustments_controller.dart';
import 'package:bkdash_staff/features/hr/application/attendance_controller.dart';
import 'package:bkdash_staff/features/hr/application/payroll_controller.dart';
import 'package:bkdash_staff/features/hr/application/workers_controller.dart';
import 'package:bkdash_staff/features/hr/data/attendance_repository.dart';
import 'package:bkdash_staff/features/hr/data/payroll_repository.dart';
import 'package:bkdash_staff/features/hr/data/wage_adjustments_repository.dart';
import 'package:bkdash_staff/features/hr/data/workers_repository.dart';
import 'package:bkdash_staff/features/hr/domain/attendance.dart';
import 'package:bkdash_staff/features/hr/domain/payroll.dart';
import 'package:bkdash_staff/features/hr/domain/wage_adjustment.dart';
import 'package:bkdash_staff/features/hr/domain/worker.dart';
import 'package:bkdash_staff/features/hr/presentation/adjustment_form_screen.dart';
import 'package:bkdash_staff/features/hr/presentation/adjustments_screen.dart';
import 'package:bkdash_staff/features/hr/presentation/attendance_screen.dart';
import 'package:bkdash_staff/features/hr/presentation/payroll_period_detail_screen.dart';
import 'package:bkdash_staff/features/hr/presentation/payroll_period_form_screen.dart';
import 'package:bkdash_staff/features/hr/presentation/payroll_periods_screen.dart';
import 'package:bkdash_staff/features/hr/presentation/worker_detail_screen.dart';
import 'package:bkdash_staff/features/hr/presentation/worker_form_screen.dart';
import 'package:bkdash_staff/features/hr/presentation/workers_screen.dart';
import 'package:bkdash_staff/features/privacy/application/privacy_providers.dart';
import 'package:bkdash_staff/features/privacy/domain/screen_privacy.dart';
import 'package:bkdash_staff/features/privacy/presentation/sensitive_screen.dart';
import 'package:bkdash_staff/features/sales/application/invoices_controller.dart';
import 'package:bkdash_staff/features/sales/data/exchange_rates_repository.dart';
import 'package:bkdash_staff/features/sales/domain/official_rates.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'procurement_harness.dart' show FakeAccounts;
import 'staff_harness.dart';

/// One worker in the contract's shape.
Map<String, Object?> workerBody({
  String id = 'w-1',
  String code = 'W-001',
  String fullName = 'Ahmad Khaled',
  String status = 'ACTIVE',
  String payType = 'DAILY',
  String payCurrency = 'SYP',
  String? phone = '0911111111',
  String? jobTitle = 'Worker',
  String? hireDate = '2026-01-01',
  String? terminationDate,
  String? notes = 'Team A',
  String createdAt = '2026-01-01T09:00:00.000Z',
  String updatedAt = '2026-01-01T09:00:00.000Z',
}) => <String, Object?>{
  'workerId': id,
  'code': code,
  'fullName': fullName,
  'phone': phone,
  'jobTitle': jobTitle,
  'hireDate': hireDate,
  'terminationDate': terminationDate,
  'status': status,
  'payType': payType,
  'payCurrency': payCurrency,
  'notes': notes,
  'createdAt': createdAt,
  'updatedAt': updatedAt,
};

/// One effective-dated rate in the contract's shape.
Map<String, Object?> rateBody({
  String id = 'r-1',
  String workerId = 'w-1',
  String rate = '50000.00',
  String currency = 'SYP',
  String effectiveFrom = '2026-01-01',
  String? effectiveTo,
  String? createdBy = 'staff-user-1',
  String createdAt = '2026-01-01T09:00:00.000Z',
}) => <String, Object?>{
  'rateId': id,
  'workerId': workerId,
  'rate': rate,
  'currency': currency,
  'effectiveFrom': effectiveFrom,
  'effectiveTo': effectiveTo,
  'createdBy': createdBy,
  'createdAt': createdAt,
};

/// One attendance record in the contract's shape.
Map<String, Object?> attendanceRecordBody({
  String id = 'att-1',
  String workerId = 'w-1',
  String workDate = '2026-05-10',
  String status = 'PRESENT',
  String overtimeHours = '0',
  String? note,
  String recordedBy = 'staff-user-1',
  String createdAt = '2026-05-10T09:00:00.000Z',
  String updatedAt = '2026-05-10T09:00:00.000Z',
}) => <String, Object?>{
  'attendanceId': id,
  'workerId': workerId,
  'workDate': workDate,
  'status': status,
  'overtimeHours': overtimeHours,
  'note': note,
  'recordedBy': recordedBy,
  'createdAt': createdAt,
  'updatedAt': updatedAt,
};

/// One wage adjustment in the contract's shape.
Map<String, Object?> adjustmentBody({
  String id = 'adj-1',
  String workerId = 'w-1',
  String kind = 'ADVANCE',
  String amount = '50000.00',
  String currency = 'SYP',
  String fxRate = '1',
  String businessDate = '2026-05-10',
  String status = 'ACTIVE',
  String? payrollItemId,
  String? method = 'CASH',
  String? accountId = 'acc-1',
  String? reason = 'Travel',
  String? voidedAt,
  String? voidedBy,
  String? voidReason,
  String createdAt = '2026-05-10T09:00:00.000Z',
  String updatedAt = '2026-05-10T09:00:00.000Z',
}) => <String, Object?>{
  'adjustmentId': id,
  'workerId': workerId,
  'kind': kind,
  'amount': amount,
  'currency': currency,
  'fxRate': fxRate,
  'businessDate': businessDate,
  'status': status,
  'payrollItemId': payrollItemId,
  'method': method,
  'accountId': accountId,
  'reason': reason,
  'voidedAt': voidedAt,
  'voidedBy': voidedBy,
  'voidReason': voidReason,
  'createdAt': createdAt,
  'updatedAt': updatedAt,
};

/// One payroll period in the contract's shape.
Map<String, Object?> payrollPeriodBody({
  String id = 'pp-1',
  String docNo = 'PR-0001',
  String name = 'May payroll',
  String startDate = '2026-05-01',
  String endDate = '2026-05-31',
  String status = 'DRAFT',
  String? confirmedAt,
  String? paidAt,
  int version = 1,
  String createdAt = '2026-05-01T09:00:00.000Z',
  String updatedAt = '2026-05-01T09:00:00.000Z',
}) => <String, Object?>{
  'periodId': id,
  'docNo': docNo,
  'name': name,
  'startDate': startDate,
  'endDate': endDate,
  'status': status,
  'confirmedAt': confirmedAt,
  'paidAt': paidAt,
  'version': version,
  'createdAt': createdAt,
  'updatedAt': updatedAt,
};

/// One payroll item in the contract's shape.
Map<String, Object?> payrollItemBody({
  String id = 'pi-1',
  String periodId = 'pp-1',
  String workerId = 'w-1',
  String payType = 'DAILY',
  String rate = '50000.00',
  String currency = 'SYP',
  String fxRate = '1',
  String daysWorked = '20.000',
  String grossAmount = '1000000.00',
  String overtimeAmount = '0.00',
  String bonusAmount = '50000.00',
  String deductionAmount = '0.00',
  String advanceRecovered = '25000.00',
  String netAmount = '1025000.00',
  String netBase = '1025000.00',
  String status = 'PENDING',
}) => <String, Object?>{
  'itemId': id,
  'periodId': periodId,
  'workerId': workerId,
  'payType': payType,
  'rate': rate,
  'currency': currency,
  'fxRate': fxRate,
  'daysWorked': daysWorked,
  'grossAmount': grossAmount,
  'overtimeAmount': overtimeAmount,
  'bonusAmount': bonusAmount,
  'deductionAmount': deductionAmount,
  'advanceRecovered': advanceRecovered,
  'netAmount': netAmount,
  'netBase': netBase,
  'status': status,
};

/// A workers source over a fixed list that records every request.
final class FakeWorkers implements WorkersSource {
  FakeWorkers({
    List<Map<String, Object?>>? rows,
    Map<String, List<Map<String, Object?>>>? rates,
    this.failure,
    this.createFailure,
    this.updateFailure,
    this.addRateFailure,
  }) : rows = rows ?? <Map<String, Object?>>[workerBody()],
       rateRows = rates ?? <String, List<Map<String, Object?>>>{};

  final List<Map<String, Object?>> rows;
  final Map<String, List<Map<String, Object?>>> rateRows;
  AppFailure? failure;
  AppFailure? createFailure;
  AppFailure? updateFailure;
  AppFailure? addRateFailure;

  int calls = 0;
  String? lastSearch;
  WorkerStatus? lastStatus;
  PayType? lastPayType;
  int lastLimit = 20;
  int lastOffset = 0;
  WorkerWrite? lastCreate;
  WorkerWrite? lastUpdate;
  String? lastUpdatedId;
  WorkerRateWrite? lastRate;
  String? lastRateWorkerId;
  final List<String> keys = <String>[];

  @override
  Future<WorkerPage> list({
    String? search,
    WorkerStatus? status,
    PayType? payType,
    int limit = 20,
    int offset = 0,
  }) async {
    calls++;
    lastSearch = search;
    lastStatus = status;
    lastPayType = payType;
    lastLimit = limit;
    lastOffset = offset;
    final AppFailure? thrown = failure;
    if (thrown != null) throw thrown;
    final String term = (search ?? '').toLowerCase();
    final List<Map<String, Object?>> matched = rows
        .where(
          (row) =>
              (status == null || row['status'] == status.wireName) &&
              (payType == null || row['payType'] == payType.wireName) &&
              (term.isEmpty ||
                  (row['fullName']! as String).toLowerCase().contains(term) ||
                  (row['code']! as String).toLowerCase().contains(term)),
        )
        .toList();
    return WorkerPage.fromJson(<String, Object?>{
      'workers': matched.skip(offset).take(limit).toList(),
      'total': matched.length,
      'limit': limit,
      'offset': offset,
    });
  }

  @override
  Future<Worker> get(String workerId) async {
    final AppFailure? thrown = failure;
    if (thrown != null) throw thrown;
    final Map<String, Object?> row = rows.firstWhere(
      (row) => row['workerId'] == workerId,
      orElse: () => rows.first,
    );
    return Worker.fromJson(row);
  }

  @override
  Future<Worker> create(WorkerWrite write, {required String idempotencyKey}) async {
    lastCreate = write;
    keys.add(idempotencyKey);
    final AppFailure? thrown = createFailure;
    if (thrown != null) throw thrown;
    return Worker.fromJson(
      workerBody(
        id: 'w-new',
        code: write.code,
        fullName: write.fullName,
        status: (write.status ?? WorkerStatus.active).wireName,
        payType: write.payType.wireName,
        payCurrency: write.payCurrency,
        phone: write.phone,
        jobTitle: write.jobTitle,
        hireDate: write.hireDate?.iso8601,
        terminationDate: write.terminationDate?.iso8601,
        notes: write.notes,
      ),
    );
  }

  @override
  Future<Worker> update(
    String workerId,
    WorkerWrite write, {
    required String idempotencyKey,
  }) async {
    lastUpdatedId = workerId;
    lastUpdate = write;
    keys.add(idempotencyKey);
    final AppFailure? thrown = updateFailure;
    if (thrown != null) throw thrown;
    final Map<String, Object?> row = rows.firstWhere(
      (row) => row['workerId'] == workerId,
      orElse: () => rows.first,
    );
    return Worker.fromJson(<String, Object?>{
      ...row,
      'fullName': write.fullName,
      'phone': write.phone,
      'jobTitle': write.jobTitle,
      'hireDate': write.hireDate?.iso8601,
      'terminationDate': write.terminationDate?.iso8601,
      'status': (write.status ?? WorkerStatus.active).wireName,
      'payType': write.payType.wireName,
      'payCurrency': write.payCurrency,
      'notes': write.notes,
    });
  }

  @override
  Future<List<WorkerRate>> rates(String workerId) async {
    final AppFailure? thrown = failure;
    if (thrown != null) throw thrown;
    return <WorkerRate>[
      for (final row in rateRows[workerId] ?? rateRows['*'] ?? const <Map<String, Object?>>[])
        WorkerRate.fromJson(row),
    ];
  }

  @override
  Future<WorkerRate> addRate(
    String workerId,
    WorkerRateWrite write, {
    required String idempotencyKey,
  }) async {
    lastRateWorkerId = workerId;
    lastRate = write;
    keys.add(idempotencyKey);
    final AppFailure? thrown = addRateFailure;
    if (thrown != null) throw thrown;
    return WorkerRate.fromJson(
      rateBody(
        id: 'r-new',
        workerId: workerId,
        rate: write.rate,
        currency: write.currency,
        effectiveFrom: write.effectiveFrom.iso8601,
        effectiveTo: write.effectiveTo?.iso8601,
      ),
    );
  }
}

/// An attendance source over fixed rows that records every request.
final class FakeAttendance implements AttendanceSource {
  FakeAttendance({
    List<Map<String, Object?>>? rows,
    this.listFailure,
    this.recordFailure,
    this.bulkFailure,
  }) : rows = rows ?? <Map<String, Object?>>[];

  final List<Map<String, Object?>> rows;
  Object? listFailure;
  Object? recordFailure;
  Object? bulkFailure;

  int listCalls = 0;
  String? lastWorkerId;
  BusinessDate? lastFrom;
  BusinessDate? lastTo;
  AttendanceStatus? lastStatus;
  int lastLimit = 20;
  int lastOffset = 0;
  AttendanceRecordWrite? lastRecord;
  AttendanceBulkWrite? lastBulk;
  final List<String> keys = <String>[];

  @override
  Future<AttendancePage> list({
    String? workerId,
    BusinessDate? from,
    BusinessDate? to,
    AttendanceStatus? status,
    int limit = 20,
    int offset = 0,
  }) async {
    listCalls++;
    lastWorkerId = workerId;
    lastFrom = from;
    lastTo = to;
    lastStatus = status;
    lastLimit = limit;
    lastOffset = offset;
    final Object? thrown = listFailure;
    if (thrown != null) throw thrown;
    final List<Map<String, Object?>> matched = rows.where((row) {
      final String date = row['workDate']! as String;
      return (workerId == null || row['workerId'] == workerId) &&
          (from == null || date.compareTo(from.iso8601) >= 0) &&
          (to == null || date.compareTo(to.iso8601) <= 0) &&
          (status == null || row['status'] == status.wireName);
    }).toList();
    return AttendancePage.fromJson(<String, Object?>{
      'records': matched.skip(offset).take(limit).toList(),
      'total': matched.length,
      'limit': limit,
      'offset': offset,
    });
  }

  @override
  Future<AttendanceRecord> record(
    AttendanceRecordWrite write, {
    required String idempotencyKey,
  }) async {
    lastRecord = write;
    keys.add(idempotencyKey);
    final Object? thrown = recordFailure;
    if (thrown != null) throw thrown;
    final Map<String, Object?> row = attendanceRecordBody(
      id: 'att-new',
      workerId: write.workerId,
      workDate: write.workDate.iso8601,
      status: write.status.wireName,
      overtimeHours: write.overtimeHours?.trim().isEmpty ?? true
          ? '0'
          : write.overtimeHours!.trim(),
      note: write.note?.trim().isEmpty ?? true ? null : write.note!.trim(),
    );
    rows.add(row);
    return AttendanceRecord.fromJson(row);
  }

  @override
  Future<int> submitBulk(AttendanceBulkWrite write, {required String idempotencyKey}) async {
    lastBulk = write;
    keys.add(idempotencyKey);
    final Object? thrown = bulkFailure;
    if (thrown != null) throw thrown;
    var index = 0;
    for (final record in write.records) {
      index++;
      rows.add(
        attendanceRecordBody(
          id: 'att-bulk-$index',
          workerId: record.workerId,
          workDate: write.workDate.iso8601,
          status: record.status.wireName,
          overtimeHours: record.overtimeHours?.trim().isEmpty ?? true
              ? '0'
              : record.overtimeHours!.trim(),
          note: record.note?.trim().isEmpty ?? true ? null : record.note!.trim(),
        ),
      );
    }
    return write.records.length;
  }
}

/// A wage adjustments source over fixed rows that records every request.
final class FakeAdjustments implements WageAdjustmentsSource {
  FakeAdjustments({List<Map<String, Object?>>? rows, this.listFailure, this.createFailure})
    : rows = rows ?? <Map<String, Object?>>[adjustmentBody()];

  final List<Map<String, Object?>> rows;
  AppFailure? listFailure;
  AppFailure? createFailure;
  AppFailure? voidFailure;

  int listCalls = 0;
  String? lastWorkerId;
  WageAdjustmentKind? lastKind;
  WageAdjustmentStatus? lastStatus;
  BusinessDate? lastFrom;
  BusinessDate? lastTo;
  int lastLimit = 20;
  int lastOffset = 0;
  WageAdjustmentWrite? lastCreate;
  String? lastVoidedId;
  String? lastVoidReason;
  final List<String> keys = <String>[];

  @override
  Future<WageAdjustmentPage> list({
    String? workerId,
    WageAdjustmentKind? kind,
    WageAdjustmentStatus? status,
    BusinessDate? from,
    BusinessDate? to,
    int limit = 20,
    int offset = 0,
  }) async {
    listCalls++;
    lastWorkerId = workerId;
    lastKind = kind;
    lastStatus = status;
    lastFrom = from;
    lastTo = to;
    lastLimit = limit;
    lastOffset = offset;
    final AppFailure? thrown = listFailure;
    if (thrown != null) throw thrown;
    final List<Map<String, Object?>> matched = rows.where((row) {
      final String date = row['businessDate']! as String;
      return (workerId == null || row['workerId'] == workerId) &&
          (kind == null || row['kind'] == kind.wireName) &&
          (status == null || row['status'] == status.wireName) &&
          (from == null || date.compareTo(from.iso8601) >= 0) &&
          (to == null || date.compareTo(to.iso8601) <= 0);
    }).toList();
    return WageAdjustmentPage.fromJson(<String, Object?>{
      'adjustments': matched.skip(offset).take(limit).toList(),
      'total': matched.length,
      'limit': limit,
      'offset': offset,
    });
  }

  @override
  Future<WageAdjustment> create(WageAdjustmentWrite write, {required String idempotencyKey}) async {
    lastCreate = write;
    keys.add(idempotencyKey);
    final AppFailure? thrown = createFailure;
    if (thrown != null) throw thrown;
    return WageAdjustment.fromJson(
      adjustmentBody(
        id: 'adj-new',
        workerId: write.workerId,
        kind: write.kind.wireName,
        amount: write.amount,
        currency: write.currency,
        fxRate: write.fxRate,
        businessDate: write.businessDate.iso8601,
        method: write.method?.wireName,
        accountId: write.accountId,
        reason: write.reason,
      ),
    );
  }

  @override
  Future<WageAdjustment> voidAdjustment(
    String adjustmentId, {
    required String reason,
    required String idempotencyKey,
  }) async {
    lastVoidedId = adjustmentId;
    lastVoidReason = reason;
    keys.add(idempotencyKey);
    final AppFailure? thrown = voidFailure;
    if (thrown != null) throw thrown;
    final Map<String, Object?> row = rows.firstWhere(
      (row) => row['adjustmentId'] == adjustmentId,
      orElse: () => rows.first,
    );
    return WageAdjustment.fromJson(<String, Object?>{
      ...row,
      'status': 'VOIDED',
      'voidReason': reason,
      'voidedAt': '2026-05-10T10:00:00.000Z',
      'voidedBy': 'staff-user-1',
    });
  }
}

/// A payroll source over mutable period rows and item lists.
final class FakePayroll implements PayrollSource {
  FakePayroll({
    List<Map<String, Object?>>? periods,
    Map<String, List<Map<String, Object?>>>? items,
    this.listFailure,
    this.getFailure,
    this.createFailure,
  }) : _periods = <String, Map<String, Object?>>{
         for (final row in periods ?? <Map<String, Object?>>[payrollPeriodBody()])
           row['periodId']! as String: Map<String, Object?>.of(row),
       },
       _items = <String, List<Map<String, Object?>>>{
         for (final entry in (items ?? const <String, List<Map<String, Object?>>>{}).entries)
           entry.key: <Map<String, Object?>>[
             for (final item in entry.value) Map<String, Object?>.of(item),
           ],
       };

  final Map<String, Map<String, Object?>> _periods;
  final Map<String, List<Map<String, Object?>>> _items;
  AppFailure? listFailure;
  AppFailure? getFailure;
  AppFailure? createFailure;
  AppFailure? calculateFailure;
  AppFailure? approveFailure;
  AppFailure? cancelFailure;
  AppFailure? payFailure;

  int listCalls = 0;
  PayrollStatus? lastStatus;
  int lastLimit = 20;
  int lastOffset = 0;
  int getCalls = 0;
  String? lastGetId;
  PayrollCreateWrite? lastCreate;
  String? lastCalculateId;
  Map<String, String>? lastFxRates;
  String? lastApproveId;
  String? lastCancelId;
  String? lastCancelReason;
  String? lastPayItemId;
  PayrollItemPayWrite? lastPayWrite;
  int payCalls = 0;
  final List<String> keys = <String>[];

  Map<String, Object?> _period(String periodId) {
    final Map<String, Object?>? row = _periods[periodId];
    if (row == null) throw const BusinessFailure('not_found');
    return row;
  }

  PayrollPeriod _parsed(String periodId) => PayrollPeriod.fromJson(_period(periodId));

  @override
  Future<PayrollPeriodPage> list({PayrollStatus? status, int limit = 20, int offset = 0}) async {
    listCalls++;
    lastStatus = status;
    lastLimit = limit;
    lastOffset = offset;
    final AppFailure? thrown = listFailure;
    if (thrown != null) throw thrown;
    final List<Map<String, Object?>> matched = _periods.values
        .where((row) => status == null || row['status'] == status.wireName)
        .toList();
    return PayrollPeriodPage.fromJson(<String, Object?>{
      'periods': matched.skip(offset).take(limit).toList(),
      'total': matched.length,
      'limit': limit,
      'offset': offset,
    });
  }

  @override
  Future<PayrollPeriodDetail> get(String periodId) async {
    getCalls++;
    lastGetId = periodId;
    final AppFailure? thrown = getFailure;
    if (thrown != null) throw thrown;
    return PayrollPeriodDetail.fromJson(<String, Object?>{
      'period': _period(periodId),
      'items': _items[periodId] ?? const <Map<String, Object?>>[],
    });
  }

  @override
  Future<PayrollPeriod> create(PayrollCreateWrite write, {required String idempotencyKey}) async {
    lastCreate = write;
    keys.add(idempotencyKey);
    final AppFailure? thrown = createFailure;
    if (thrown != null) throw thrown;
    _periods['pp-new'] = payrollPeriodBody(
      id: 'pp-new',
      docNo: 'PR-0002',
      name: write.name,
      startDate: write.startDate.iso8601,
      endDate: write.endDate.iso8601,
    );
    return _parsed('pp-new');
  }

  @override
  Future<PayrollCalculation> calculate(
    String periodId, {
    required Map<String, String> fxRates,
    required String idempotencyKey,
  }) async {
    lastCalculateId = periodId;
    lastFxRates = fxRates;
    keys.add(idempotencyKey);
    final AppFailure? thrown = calculateFailure;
    if (thrown != null) throw thrown;
    final Map<String, Object?> row = _period(periodId);
    row['status'] = 'CALCULATED';
    row['version'] = (row['version']! as int) + 1;
    final PayrollPeriodDetail detail = PayrollPeriodDetail.fromJson(<String, Object?>{
      'period': row,
      'items': _items[periodId] ?? const <Map<String, Object?>>[],
    });
    return PayrollCalculation(
      period: _parsed(periodId),
      itemCount: detail.items.length,
      totalNetBase: detail.totalNetBase(),
    );
  }

  @override
  Future<PayrollPeriod> approve(String periodId, {required String idempotencyKey}) async {
    lastApproveId = periodId;
    keys.add(idempotencyKey);
    final AppFailure? thrown = approveFailure;
    if (thrown != null) throw thrown;
    final Map<String, Object?> row = _period(periodId);
    row['status'] = 'APPROVED';
    row['confirmedAt'] = '2026-05-10T10:00:00.000Z';
    row['version'] = (row['version']! as int) + 1;
    return _parsed(periodId);
  }

  @override
  Future<PayrollPeriod> cancel(
    String periodId, {
    required String reason,
    required String idempotencyKey,
  }) async {
    lastCancelId = periodId;
    lastCancelReason = reason;
    keys.add(idempotencyKey);
    final AppFailure? thrown = cancelFailure;
    if (thrown != null) throw thrown;
    final Map<String, Object?> row = _period(periodId);
    row['status'] = 'CANCELLED';
    row['version'] = (row['version']! as int) + 1;
    return _parsed(periodId);
  }

  @override
  Future<PayrollPayment> payItem(
    String itemId,
    PayrollItemPayWrite write, {
    required String idempotencyKey,
  }) async {
    payCalls++;
    lastPayItemId = itemId;
    lastPayWrite = write;
    keys.add(idempotencyKey);
    final AppFailure? thrown = payFailure;
    if (thrown != null) throw thrown;
    String? periodId;
    Map<String, Object?>? target;
    for (final entry in _items.entries) {
      for (final item in entry.value) {
        if (item['itemId'] == itemId) {
          periodId = entry.key;
          target = item;
        }
      }
    }
    if (periodId == null || target == null) throw const BusinessFailure('not_found');
    final Map<String, Object?> period = _period(periodId);
    if (target['status'] == 'PAID') throw const BusinessFailure('already_paid');
    if (period['status'] != 'APPROVED') throw const BusinessFailure('not_approved');
    target['status'] = 'PAID';
    final bool stillPending = _items[periodId]!.any((item) => item['status'] == 'PENDING');
    if (!stillPending) {
      period['status'] = 'PAID';
      period['paidAt'] = '2026-05-10T12:00:00.000Z';
      period['version'] = (period['version']! as int) + 1;
    }
    return PayrollPayment(item: PayrollItem.fromJson(target), period: _parsed(periodId));
  }
}

/// A stand-in for the platform screen-privacy flag that records transitions.
final class RecordingScreenPrivacy implements ScreenPrivacy {
  final List<bool> calls = <bool>[];

  @override
  Future<void> setSecure(bool secure) async => calls.add(secure);
}

/// Mounts the HR routes over a real session, theme, localizations and an
/// in-memory draft store, so permissions, routing and pulls behave as in the
/// app.
OfficialRates _hrDefaultRates() => OfficialRates.fromJson(<String, Object?>{
  'baseCurrency': 'SYP',
  'rates': <Map<String, Object?>>[
    <String, Object?>{
      'currency': 'USD',
      'rate': '12500',
      'effectiveAt': '2026-01-01T00:00:00.000Z',
    },
  ],
});

final class _FakeExchangeRates implements ExchangeRatesSource {
  _FakeExchangeRates(this.rates);

  final OfficialRates rates;

  @override
  Future<OfficialRates> current() async => rates;
}

Future<GoRouter> pumpHr(
  WidgetTester tester, {
  String location = '/more/hr',
  FakeWorkers? workers,
  FakeAttendance? attendance,
  FakeAdjustments? adjustments,
  FakePayroll? payroll,
  AccountsSource? accounts,
  OfficialRates? rates,
  SystemConfig? config,
  List<String> permissions = const <String>['hr:read', 'hr:write'],
  Size size = const Size(900, 2400),
  DateTime? now,
  bool resetPreferences = true,
  RecordingScreenPrivacy? privacy,
  bool wrapSensitive = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final AuthModule module = staffAuthModule(session: staffSession(permissions: permissions));
  addTearDown(module.dispose);
  await module.controller.restore();
  if (resetPreferences) SharedPreferences.setMockInitialValues(<String, Object>{});
  final RecordingScreenPrivacy recording = privacy ?? RecordingScreenPrivacy();

  final GoRouter router = GoRouter(
    initialLocation: location,
    routes: <RouteBase>[
      GoRoute(
        path: '/more/hr',
        builder: (context, state) => _sensitive(
          wrapSensitive,
          state.uri.queryParameters['action'] == 'attendance'
              ? const AttendanceScreen()
              : const WorkersScreen(),
        ),
        routes: <RouteBase>[
          GoRoute(
            path: 'workers/new',
            builder: (context, state) => _sensitive(wrapSensitive, const WorkerFormScreen()),
          ),
          GoRoute(
            path: 'workers/:workerId',
            builder: (context, state) => _sensitive(
              wrapSensitive,
              WorkerDetailScreen(workerId: state.pathParameters['workerId']!),
            ),
            routes: <RouteBase>[
              GoRoute(
                path: 'edit',
                builder: (context, state) => _sensitive(
                  wrapSensitive,
                  WorkerFormScreen(workerId: state.pathParameters['workerId']),
                ),
              ),
            ],
          ),
          GoRoute(
            path: 'attendance',
            builder: (context, state) => _sensitive(wrapSensitive, const AttendanceScreen()),
          ),
          GoRoute(
            path: 'adjustments',
            builder: (context, state) => _sensitive(wrapSensitive, const WageAdjustmentsScreen()),
            routes: <RouteBase>[
              GoRoute(
                path: 'new',
                builder: (context, state) =>
                    _sensitive(wrapSensitive, const AdjustmentFormScreen()),
              ),
            ],
          ),
          GoRoute(
            path: 'payroll',
            builder: (context, state) => _sensitive(wrapSensitive, const PayrollPeriodsScreen()),
            routes: <RouteBase>[
              GoRoute(
                path: 'new',
                builder: (context, state) =>
                    _sensitive(wrapSensitive, const PayrollPeriodFormScreen()),
              ),
              GoRoute(
                path: ':periodId',
                builder: (context, state) => _sensitive(
                  wrapSensitive,
                  PayrollPeriodDetailScreen(periodId: state.pathParameters['periodId']!),
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        authModuleProvider.overrideWithValue(module),
        workersRepositoryProvider.overrideWithValue(workers ?? FakeWorkers()),
        attendanceRepositoryProvider.overrideWithValue(attendance ?? FakeAttendance()),
        wageAdjustmentsRepositoryProvider.overrideWithValue(adjustments ?? FakeAdjustments()),
        payrollRepositoryProvider.overrideWithValue(payroll ?? FakePayroll()),
        accountsRepositoryProvider.overrideWith((ref) => accounts ?? FakeAccounts()),
        exchangeRatesRepositoryProvider.overrideWithValue(
          _FakeExchangeRates(rates ?? _hrDefaultRates()),
        ),
        systemConfigProvider.overrideWith((ref) async => config ?? staffTestConfig()),
        clockProvider.overrideWithValue(FixedClock(now ?? DateTime.utc(2026, 5, 10, 9))),
        screenPrivacyProvider.overrideWithValue(recording),
      ],
      child: MaterialApp.router(
        theme: BkdTheme.light(brand: BkdBrand.staff),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

Widget _sensitive(bool wrap, Widget child) => wrap ? SensitiveScreen(child: child) : child;
