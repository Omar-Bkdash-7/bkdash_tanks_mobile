import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';

import '../domain/attendance.dart';
import '../domain/payroll.dart';
import '../domain/wage_adjustment.dart';
import '../domain/worker.dart';

String workerStatusLabel(AppLocalizations l10n, WorkerStatus status) => switch (status) {
  WorkerStatus.active => l10n.workers_statusActive,
  WorkerStatus.inactive => l10n.workers_statusInactive,
  WorkerStatus.terminated => l10n.workers_statusTerminated,
};

BkdTone workerStatusTone(WorkerStatus status) => switch (status) {
  WorkerStatus.active => BkdTone.success,
  WorkerStatus.inactive => BkdTone.neutral,
  WorkerStatus.terminated => BkdTone.danger,
};

String payTypeLabel(AppLocalizations l10n, PayType type) => switch (type) {
  PayType.daily => l10n.workers_payTypeDaily,
  PayType.monthly => l10n.workers_payTypeMonthly,
};

String attendanceStatusLabel(AppLocalizations l10n, AttendanceStatus status) => switch (status) {
  AttendanceStatus.present => l10n.attendance_present,
  AttendanceStatus.absent => l10n.attendance_absent,
  AttendanceStatus.halfDay => l10n.attendance_halfDay,
  AttendanceStatus.paidLeave => l10n.attendance_paidLeave,
  AttendanceStatus.unpaidLeave => l10n.attendance_unpaidLeave,
  AttendanceStatus.holiday => l10n.attendance_holiday,
};

BkdTone attendanceStatusTone(AttendanceStatus status) => switch (status) {
  AttendanceStatus.present => BkdTone.success,
  AttendanceStatus.absent => BkdTone.danger,
  AttendanceStatus.halfDay => BkdTone.warning,
  AttendanceStatus.paidLeave || AttendanceStatus.holiday => BkdTone.info,
  AttendanceStatus.unpaidLeave => BkdTone.neutral,
};

String adjustmentKindLabel(AppLocalizations l10n, WageAdjustmentKind kind) => switch (kind) {
  WageAdjustmentKind.advance => l10n.adjustments_kindAdvance,
  WageAdjustmentKind.deduction => l10n.adjustments_kindDeduction,
  WageAdjustmentKind.bonus => l10n.adjustments_kindBonus,
  WageAdjustmentKind.overtimePay => l10n.adjustments_kindOvertimePay,
};

String adjustmentStatusLabel(AppLocalizations l10n, WageAdjustmentStatus status) =>
    switch (status) {
      WageAdjustmentStatus.active => l10n.adjustments_statusActive,
      WageAdjustmentStatus.applied => l10n.adjustments_statusApplied,
      WageAdjustmentStatus.voided => l10n.adjustments_statusVoided,
    };

BkdTone adjustmentStatusTone(WageAdjustmentStatus status) => switch (status) {
  WageAdjustmentStatus.active => BkdTone.info,
  WageAdjustmentStatus.applied => BkdTone.success,
  WageAdjustmentStatus.voided => BkdTone.neutral,
};

String paymentMethodLabel(AppLocalizations l10n, WagePaymentMethod method) => switch (method) {
  WagePaymentMethod.cash => l10n.adjustments_methodCash,
  WagePaymentMethod.bankTransfer => l10n.adjustments_methodBankTransfer,
  WagePaymentMethod.other => l10n.adjustments_methodOther,
};

String payrollStatusLabel(AppLocalizations l10n, PayrollStatus status) => switch (status) {
  PayrollStatus.draft => l10n.payroll_statusDraft,
  PayrollStatus.calculated => l10n.payroll_statusCalculated,
  PayrollStatus.approved => l10n.payroll_statusApproved,
  PayrollStatus.paid => l10n.payroll_statusPaid,
  PayrollStatus.cancelled => l10n.payroll_statusCancelled,
};

BkdTone payrollStatusTone(PayrollStatus status) => switch (status) {
  PayrollStatus.draft => BkdTone.neutral,
  PayrollStatus.calculated => BkdTone.warning,
  PayrollStatus.approved => BkdTone.info,
  PayrollStatus.paid => BkdTone.success,
  PayrollStatus.cancelled => BkdTone.danger,
};

String payrollItemStatusLabel(AppLocalizations l10n, PayrollItemStatus status) => switch (status) {
  PayrollItemStatus.pending => l10n.payroll_itemPending,
  PayrollItemStatus.paid => l10n.payroll_itemPaid,
};

BkdTone payrollItemStatusTone(PayrollItemStatus status) => switch (status) {
  PayrollItemStatus.pending => BkdTone.warning,
  PayrollItemStatus.paid => BkdTone.success,
};
