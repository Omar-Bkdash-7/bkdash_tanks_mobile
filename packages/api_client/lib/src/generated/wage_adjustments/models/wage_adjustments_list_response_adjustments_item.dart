import 'wage_adjustments_list_response_adjustments_item_kind.dart';
import 'wage_adjustments_list_response_adjustments_item_method.dart';
import 'wage_adjustments_list_response_adjustments_item_status.dart';

class WageAdjustmentsListResponseAdjustmentsItem {
  const WageAdjustmentsListResponseAdjustmentsItem({
    required this.adjustmentId,
    required this.workerId,
    required this.kind,
    required this.amount,
    required this.currency,
    required this.fxRate,
    required this.businessDate,
    required this.status,
    required this.payrollItemId,
    required this.method,
    required this.accountId,
    required this.reason,
    required this.voidedAt,
    required this.voidedBy,
    required this.voidReason,
    required this.createdAt,
    required this.updatedAt,
  });

  factory WageAdjustmentsListResponseAdjustmentsItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("payrollItemId")) {
      throw ArgumentError("Missing required property: payrollItemId");
    }
    if (!json.containsKey("accountId")) {
      throw ArgumentError("Missing required property: accountId");
    }
    if (!json.containsKey("reason")) {
      throw ArgumentError("Missing required property: reason");
    }
    if (!json.containsKey("voidedAt")) {
      throw ArgumentError("Missing required property: voidedAt");
    }
    if (!json.containsKey("voidedBy")) {
      throw ArgumentError("Missing required property: voidedBy");
    }
    if (!json.containsKey("voidReason")) {
      throw ArgumentError("Missing required property: voidReason");
    }
    return WageAdjustmentsListResponseAdjustmentsItem(
      adjustmentId: json["adjustmentId"] as String,
      workerId: json["workerId"] as String,
      kind: WageAdjustmentsListResponseAdjustmentsItemKind.fromJson(json["kind"]),
      amount: json["amount"] as String,
      currency: json["currency"] as String,
      fxRate: json["fxRate"] as String,
      businessDate: json["businessDate"] as String,
      status: WageAdjustmentsListResponseAdjustmentsItemStatus.fromJson(json["status"]),
      payrollItemId: json["payrollItemId"] as String?,
      method: WageAdjustmentsListResponseAdjustmentsItemMethod.fromJson(json["method"]),
      accountId: json["accountId"] as String?,
      reason: json["reason"] as String?,
      voidedAt: json["voidedAt"] == null
          ? null
          : DateTime.parse(json["voidedAt"] as String).toUtc(),
      voidedBy: json["voidedBy"] as String?,
      voidReason: json["voidReason"] as String?,
      createdAt: DateTime.parse(json["createdAt"] as String).toUtc(),
      updatedAt: DateTime.parse(json["updatedAt"] as String).toUtc(),
    );
  }

  final String adjustmentId;

  final String workerId;

  final WageAdjustmentsListResponseAdjustmentsItemKind kind;

  final String amount;

  final String currency;

  final String fxRate;

  final String businessDate;

  final WageAdjustmentsListResponseAdjustmentsItemStatus status;

  final String? payrollItemId;

  final WageAdjustmentsListResponseAdjustmentsItemMethod method;

  final String? accountId;

  final String? reason;

  final DateTime? voidedAt;

  final String? voidedBy;

  final String? voidReason;

  final DateTime createdAt;

  final DateTime updatedAt;

  static const _knownKeys = <String>{
    "adjustmentId",
    "workerId",
    "kind",
    "amount",
    "currency",
    "fxRate",
    "businessDate",
    "status",
    "payrollItemId",
    "method",
    "accountId",
    "reason",
    "voidedAt",
    "voidedBy",
    "voidReason",
    "createdAt",
    "updatedAt",
  };

  Map<String, Object?> toJson() => {
    "adjustmentId": this.adjustmentId,
    "workerId": this.workerId,
    "kind": this.kind.toJson(),
    "amount": this.amount,
    "currency": this.currency,
    "fxRate": this.fxRate,
    "businessDate": this.businessDate,
    "status": this.status.toJson(),
    "payrollItemId": this.payrollItemId,
    "method": this.method.toJson(),
    "accountId": this.accountId,
    "reason": this.reason,
    "voidedAt": this.voidedAt?.toUtc().toIso8601String(),
    "voidedBy": this.voidedBy,
    "voidReason": this.voidReason,
    "createdAt": this.createdAt.toUtc().toIso8601String(),
    "updatedAt": this.updatedAt.toUtc().toIso8601String(),
  };
}
