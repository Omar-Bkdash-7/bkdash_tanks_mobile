import 'payroll_period_calculate_response_period_status.dart';

class PayrollPeriodCalculateResponsePeriod {
  const PayrollPeriodCalculateResponsePeriod({
    required this.periodId,
    required this.docNo,
    required this.name,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.confirmedAt,
    required this.paidAt,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PayrollPeriodCalculateResponsePeriod.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("confirmedAt")) {
      throw ArgumentError("Missing required property: confirmedAt");
    }
    if (!json.containsKey("paidAt")) {
      throw ArgumentError("Missing required property: paidAt");
    }
    return PayrollPeriodCalculateResponsePeriod(
      periodId: json["periodId"] as String,
      docNo: json["docNo"] as String,
      name: json["name"] as String,
      startDate: json["startDate"] as String,
      endDate: json["endDate"] as String,
      status: PayrollPeriodCalculateResponsePeriodStatus.fromJson(json["status"]),
      confirmedAt: json["confirmedAt"] == null
          ? null
          : DateTime.parse(json["confirmedAt"] as String).toUtc(),
      paidAt: json["paidAt"] == null ? null : DateTime.parse(json["paidAt"] as String).toUtc(),
      version: _readJsonInteger(json["version"]),
      createdAt: DateTime.parse(json["createdAt"] as String).toUtc(),
      updatedAt: DateTime.parse(json["updatedAt"] as String).toUtc(),
    );
  }

  final String periodId;

  final String docNo;

  final String name;

  final String startDate;

  final String endDate;

  final PayrollPeriodCalculateResponsePeriodStatus status;

  final DateTime? confirmedAt;

  final DateTime? paidAt;

  final int version;

  final DateTime createdAt;

  final DateTime updatedAt;

  static const _knownKeys = <String>{
    "periodId",
    "docNo",
    "name",
    "startDate",
    "endDate",
    "status",
    "confirmedAt",
    "paidAt",
    "version",
    "createdAt",
    "updatedAt",
  };

  Map<String, Object?> toJson() => {
    "periodId": this.periodId,
    "docNo": this.docNo,
    "name": this.name,
    "startDate": this.startDate,
    "endDate": this.endDate,
    "status": this.status.toJson(),
    "confirmedAt": this.confirmedAt?.toUtc().toIso8601String(),
    "paidAt": this.paidAt?.toUtc().toIso8601String(),
    "version": this.version,
    "createdAt": this.createdAt.toUtc().toIso8601String(),
    "updatedAt": this.updatedAt.toUtc().toIso8601String(),
  };
}

int _readJsonInteger(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is double && value.isFinite && value == value.toInt()) {
    return value.toInt();
  }
  throw FormatException('Expected a JSON integer.', value);
}
