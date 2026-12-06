import 'wage_adjustment_create_request_kind.dart';
import 'wage_adjustment_create_request_method.dart';

class WageAdjustmentCreateRequest {
  const WageAdjustmentCreateRequest({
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

  factory WageAdjustmentCreateRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return WageAdjustmentCreateRequest(
      workerId: json["workerId"] as String,
      kind: WageAdjustmentCreateRequestKind.fromJson(json["kind"]),
      amount: json["amount"] as String,
      currency: json["currency"] as String,
      fxRate: json["fxRate"] as String,
      businessDate: json["businessDate"] as String,
      method: json.containsKey("method")
          ? WageAdjustmentCreateRequestMethod.fromJson(json["method"])
          : null,
      accountId: json.containsKey("accountId") ? json["accountId"] as String : null,
      reason: json.containsKey("reason") ? json["reason"] as String : null,
    );
  }

  final String workerId;

  final WageAdjustmentCreateRequestKind kind;

  final String amount;

  final String currency;

  final String fxRate;

  final String businessDate;

  final WageAdjustmentCreateRequestMethod? method;

  final String? accountId;

  final String? reason;

  static const _knownKeys = <String>{
    "workerId",
    "kind",
    "amount",
    "currency",
    "fxRate",
    "businessDate",
    "method",
    "accountId",
    "reason",
  };

  Map<String, Object?> toJson() => {
    "workerId": this.workerId,
    "kind": this.kind.toJson(),
    "amount": this.amount,
    "currency": this.currency,
    "fxRate": this.fxRate,
    "businessDate": this.businessDate,
    if (this.method != null) "method": this.method?.toJson(),
    if (this.accountId != null) "accountId": this.accountId,
    if (this.reason != null) "reason": this.reason,
  };
}
