import 'package:bkdash_core/bkdash_core.dart';

/// The adjustment kinds the contract defines.
enum WageAdjustmentKind {
  advance('ADVANCE'),
  deduction('DEDUCTION'),
  bonus('BONUS'),
  overtimePay('OVERTIME_PAY');

  const WageAdjustmentKind(this.wireName);

  final String wireName;

  static WageAdjustmentKind parse(Object? value) {
    for (final kind in WageAdjustmentKind.values) {
      if (kind.wireName == value) return kind;
    }
    throw FormatException('unknown wage adjustment kind: $value');
  }
}

enum WageAdjustmentStatus {
  active('ACTIVE'),
  applied('APPLIED'),
  voided('VOIDED');

  const WageAdjustmentStatus(this.wireName);

  final String wireName;

  static WageAdjustmentStatus parse(Object? value) {
    for (final status in WageAdjustmentStatus.values) {
      if (status.wireName == value) return status;
    }
    throw FormatException('unknown wage adjustment status: $value');
  }
}

/// How an advance was paid out.
enum WagePaymentMethod {
  cash('CASH'),
  bankTransfer('BANK_TRANSFER'),
  other('OTHER');

  const WagePaymentMethod(this.wireName);

  final String wireName;

  static WagePaymentMethod parse(Object? value) {
    for (final method in WagePaymentMethod.values) {
      if (method.wireName == value) return method;
    }
    throw FormatException('unknown wage payment method: $value');
  }
}

/// One advance, deduction, bonus or overtime payment.
final class WageAdjustment {
  const WageAdjustment({
    required this.adjustmentId,
    required this.workerId,
    required this.kind,
    required this.amount,
    required this.currency,
    required this.fxRate,
    required this.businessDate,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.payrollItemId,
    this.method,
    this.accountId,
    this.reason,
    this.voidedAt,
    this.voidedBy,
    this.voidReason,
  });

  factory WageAdjustment.fromJson(Map<String, Object?> json) {
    final String? method = _optionalString(json, 'method');
    return WageAdjustment(
      adjustmentId: _string(json, 'adjustmentId'),
      workerId: _string(json, 'workerId'),
      kind: WageAdjustmentKind.parse(json['kind']),
      amount: _string(json, 'amount'),
      currency: _string(json, 'currency'),
      fxRate: _string(json, 'fxRate'),
      businessDate: BusinessDate.parse(_string(json, 'businessDate')),
      status: WageAdjustmentStatus.parse(json['status']),
      payrollItemId: _optionalString(json, 'payrollItemId'),
      method: method == null ? null : WagePaymentMethod.parse(method),
      accountId: _optionalString(json, 'accountId'),
      reason: _optionalString(json, 'reason'),
      voidedAt: _optionalString(json, 'voidedAt'),
      voidedBy: _optionalString(json, 'voidedBy'),
      voidReason: _optionalString(json, 'voidReason'),
      createdAt: _string(json, 'createdAt'),
      updatedAt: _string(json, 'updatedAt'),
    );
  }

  final String adjustmentId;
  final String workerId;
  final WageAdjustmentKind kind;
  final String amount;
  final String currency;
  final String fxRate;
  final BusinessDate businessDate;
  final WageAdjustmentStatus status;
  final String? payrollItemId;
  final WagePaymentMethod? method;
  final String? accountId;
  final String? reason;
  final String? voidedAt;
  final String? voidedBy;
  final String? voidReason;
  final String createdAt;
  final String updatedAt;

  bool get isVoided => status == WageAdjustmentStatus.voided;
}

/// One page of wage adjustments.
final class WageAdjustmentPage {
  const WageAdjustmentPage({
    required this.adjustments,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory WageAdjustmentPage.fromJson(Map<String, Object?> json) {
    final Object? rows = json['adjustments'];
    if (rows is! List<Object?>) {
      throw const FormatException('wage adjustments must be a list');
    }
    return WageAdjustmentPage(
      adjustments: <WageAdjustment>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            WageAdjustment.fromJson(row)
          else
            throw const FormatException('a wage adjustment row must be an object'),
      ],
      total: _int(json, 'total'),
      limit: _int(json, 'limit'),
      offset: _int(json, 'offset'),
    );
  }

  final List<WageAdjustment> adjustments;
  final int total;
  final int limit;
  final int offset;
}

/// The `POST /v1/wage-adjustments` body.
///
/// An advance carries how the money left (method and optional account); a
/// deduction, bonus or overtime payment carries neither.
final class WageAdjustmentWrite {
  const WageAdjustmentWrite({
    required this.workerId,
    required this.kind,
    required this.amount,
    required this.currency,
    required this.fxRate,
    required this.businessDate,
    this.method,
    this.accountId,
    this.reason,
  });

  /// The contract's amount shape: dec(18,2).
  static final RegExp amountPattern = RegExp(r'^\d{1,16}(\.\d{1,2})?$');

  /// The contract's fx shape: dec(18,6).
  static final RegExp fxRatePattern = RegExp(r'^\d{1,12}(\.\d{1,6})?$');

  final String workerId;
  final WageAdjustmentKind kind;
  final String amount;
  final String currency;
  final String fxRate;
  final BusinessDate businessDate;
  final WagePaymentMethod? method;
  final String? accountId;
  final String? reason;

  Map<String, Object?> toJson() {
    final String? trimmedReason = reason?.trim();
    return <String, Object?>{
      'workerId': workerId,
      'kind': kind.wireName,
      'amount': amount,
      'currency': currency,
      'fxRate': fxRate,
      'businessDate': businessDate.iso8601,
      if (method != null) 'method': method!.wireName,
      if (accountId != null) 'accountId': accountId,
      if (trimmedReason != null && trimmedReason.isNotEmpty) 'reason': trimmedReason,
    };
  }
}

String _string(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('wage adjustment.$key must be a non-empty string, got $value');
}

String? _optionalString(Map<String, Object?> map, String key) {
  if (!map.containsKey(key)) {
    throw FormatException('wage adjustment.$key must be present, even when null');
  }
  final Object? value = map[key];
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException('wage adjustment.$key must be a string or null, got $value');
}

int _int(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is int) return value;
  throw FormatException('wage adjustment.$key must be an integer, got $value');
}
