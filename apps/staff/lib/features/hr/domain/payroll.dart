import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_money/bkdash_money.dart';

import 'wage_adjustment.dart';
import 'worker.dart';

enum PayrollStatus {
  draft('DRAFT'),
  calculated('CALCULATED'),
  approved('APPROVED'),
  paid('PAID'),
  cancelled('CANCELLED');

  const PayrollStatus(this.wireName);

  final String wireName;

  static PayrollStatus parse(Object? value) {
    for (final status in PayrollStatus.values) {
      if (status.wireName == value) return status;
    }
    throw FormatException('unknown payroll status: $value');
  }
}

enum PayrollItemStatus {
  pending('PENDING'),
  paid('PAID');

  const PayrollItemStatus(this.wireName);

  final String wireName;

  static PayrollItemStatus parse(Object? value) {
    for (final status in PayrollItemStatus.values) {
      if (status.wireName == value) return status;
    }
    throw FormatException('unknown payroll item status: $value');
  }
}

/// One payroll period (S7.4).
final class PayrollPeriod {
  const PayrollPeriod({
    required this.periodId,
    required this.docNo,
    required this.name,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    this.confirmedAt,
    this.paidAt,
  });

  factory PayrollPeriod.fromJson(Map<String, Object?> json) {
    return PayrollPeriod(
      periodId: _string(json, 'periodId'),
      docNo: _string(json, 'docNo'),
      name: _string(json, 'name'),
      startDate: BusinessDate.parse(_string(json, 'startDate')),
      endDate: BusinessDate.parse(_string(json, 'endDate')),
      status: PayrollStatus.parse(json['status']),
      confirmedAt: _optionalString(json, 'confirmedAt'),
      paidAt: _optionalString(json, 'paidAt'),
      version: _int(json, 'version'),
      createdAt: _string(json, 'createdAt'),
      updatedAt: _string(json, 'updatedAt'),
    );
  }

  final String periodId;
  final String docNo;
  final String name;
  final BusinessDate startDate;
  final BusinessDate endDate;
  final PayrollStatus status;
  final String? confirmedAt;
  final String? paidAt;
  final int version;
  final String createdAt;
  final String updatedAt;
}

/// One item of a calculated payroll snapshot.
final class PayrollItem {
  const PayrollItem({
    required this.itemId,
    required this.periodId,
    required this.workerId,
    required this.payType,
    required this.rate,
    required this.currency,
    required this.fxRate,
    required this.daysWorked,
    required this.grossAmount,
    required this.overtimeAmount,
    required this.bonusAmount,
    required this.deductionAmount,
    required this.advanceRecovered,
    required this.netAmount,
    required this.netBase,
    required this.status,
  });

  factory PayrollItem.fromJson(Map<String, Object?> json) {
    return PayrollItem(
      itemId: _string(json, 'itemId'),
      periodId: _string(json, 'periodId'),
      workerId: _string(json, 'workerId'),
      payType: PayType.parse(json['payType']),
      rate: _string(json, 'rate'),
      currency: _string(json, 'currency'),
      fxRate: _string(json, 'fxRate'),
      daysWorked: _string(json, 'daysWorked'),
      grossAmount: _string(json, 'grossAmount'),
      overtimeAmount: _string(json, 'overtimeAmount'),
      bonusAmount: _string(json, 'bonusAmount'),
      deductionAmount: _string(json, 'deductionAmount'),
      advanceRecovered: _string(json, 'advanceRecovered'),
      netAmount: _string(json, 'netAmount'),
      netBase: _string(json, 'netBase'),
      status: PayrollItemStatus.parse(json['status']),
    );
  }

  final String itemId;
  final String periodId;
  final String workerId;
  final PayType payType;
  final String rate;
  final String currency;
  final String fxRate;
  final String daysWorked;
  final String grossAmount;
  final String overtimeAmount;
  final String bonusAmount;
  final String deductionAmount;
  final String advanceRecovered;
  final String netAmount;
  final String netBase;
  final PayrollItemStatus status;
}

/// One period with its calculated items.
final class PayrollPeriodDetail {
  const PayrollPeriodDetail({required this.period, required this.items});

  factory PayrollPeriodDetail.fromJson(Map<String, Object?> json) {
    final Object? row = json['period'];
    if (row is! Map<String, Object?>) {
      throw const FormatException('payroll detail must carry a period');
    }
    final Object? rows = json['items'];
    if (rows is! List<Object?>) {
      throw const FormatException('payroll items must be a list');
    }
    return PayrollPeriodDetail(
      period: PayrollPeriod.fromJson(row),
      items: <PayrollItem>[
        for (final item in rows)
          if (item is Map<String, Object?>)
            PayrollItem.fromJson(item)
          else
            throw const FormatException('a payroll item must be an object'),
      ],
    );
  }

  final PayrollPeriod period;
  final List<PayrollItem> items;

  /// The sum of each currency's net pay, keyed by its ISO code.
  ///
  /// Amounts are summed as decimals, never doubles, so a total matches the
  /// contract's strings.
  Map<String, String> netTotalsByCurrency() {
    final Map<String, Decimal> sums = <String, Decimal>{};
    for (final item in items) {
      final Decimal amount = Decimal.parse(item.netAmount);
      sums[item.currency] = (sums[item.currency] ?? Decimal.zero) + amount;
    }
    final List<String> currencies = sums.keys.toList(growable: false)..sort();
    return <String, String>{
      for (final currency in currencies) currency: sums[currency]!.toString(),
    };
  }

  /// The sum of the items' net amounts in the base currency.
  String totalNetBase() {
    Decimal total = Decimal.zero;
    for (final item in items) {
      total = total + Decimal.parse(item.netBase);
    }
    return total.toString();
  }
}

/// One page of payroll periods.
final class PayrollPeriodPage {
  const PayrollPeriodPage({
    required this.periods,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory PayrollPeriodPage.fromJson(Map<String, Object?> json) {
    final Object? rows = json['periods'];
    if (rows is! List<Object?>) {
      throw const FormatException('payroll periods must be a list');
    }
    return PayrollPeriodPage(
      periods: <PayrollPeriod>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            PayrollPeriod.fromJson(row)
          else
            throw const FormatException('a payroll period row must be an object'),
      ],
      total: _int(json, 'total'),
      limit: _int(json, 'limit'),
      offset: _int(json, 'offset'),
    );
  }

  final List<PayrollPeriod> periods;
  final int total;
  final int limit;
  final int offset;
}

/// The `POST /v1/payroll` body.
final class PayrollCreateWrite {
  const PayrollCreateWrite({required this.name, required this.startDate, required this.endDate});

  final String name;
  final BusinessDate startDate;
  final BusinessDate endDate;

  Map<String, Object?> toJson() => <String, Object?>{
    'name': name,
    'startDate': startDate.iso8601,
    'endDate': endDate.iso8601,
  };
}

/// One wage payment (S7.5): the method and the optional account, reference,
/// date and note of `POST /v1/payroll/items/:itemId/pay`.
final class PayrollItemPayWrite {
  const PayrollItemPayWrite({
    required this.method,
    this.accountId,
    this.reference,
    this.businessDate,
    this.note,
  });

  final WagePaymentMethod method;
  final String? accountId;
  final String? reference;
  final BusinessDate? businessDate;
  final String? note;

  Map<String, Object?> toJson() {
    final String? reference = _trimmed(this.reference);
    final String? note = _trimmed(this.note);
    return <String, Object?>{
      'method': method.wireName,
      if (accountId != null && accountId!.isNotEmpty) 'accountId': accountId,
      'reference': ?reference,
      if (businessDate != null) 'businessDate': businessDate!.iso8601,
      'note': ?note,
    };
  }
}

/// The answer of paying one item: the updated item and its period.
final class PayrollPayment {
  const PayrollPayment({required this.item, required this.period});

  factory PayrollPayment.fromJson(Map<String, Object?> json) {
    final Object? item = json['item'];
    final Object? period = json['period'];
    if (item is! Map<String, Object?> || period is! Map<String, Object?>) {
      throw const FormatException('payroll payment must carry item and period');
    }
    return PayrollPayment(item: PayrollItem.fromJson(item), period: PayrollPeriod.fromJson(period));
  }

  final PayrollItem item;
  final PayrollPeriod period;
}

/// The answer of calculating a period: its snapshot, the item count and the
/// total in the base currency.
final class PayrollCalculation {
  const PayrollCalculation({
    required this.period,
    required this.itemCount,
    required this.totalNetBase,
  });

  final PayrollPeriod period;
  final int itemCount;
  final String totalNetBase;
}

String? _trimmed(String? value) {
  final String trimmed = value?.trim() ?? '';
  return trimmed.isEmpty ? null : trimmed;
}

String _string(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('payroll.$key must be a non-empty string, got $value');
}

String? _optionalString(Map<String, Object?> map, String key) {
  if (!map.containsKey(key)) {
    throw FormatException('payroll.$key must be present, even when null');
  }
  final Object? value = map[key];
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException('payroll.$key must be a string or null, got $value');
}

int _int(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is int) return value;
  throw FormatException('payroll.$key must be an integer, got $value');
}
