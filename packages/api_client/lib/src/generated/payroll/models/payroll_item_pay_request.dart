import 'payroll_item_pay_request_method.dart';

class PayrollItemPayRequest {
  const PayrollItemPayRequest({
    required this.method,
    this.accountId,
    this.reference,
    this.businessDate,
    this.note,
  });

  factory PayrollItemPayRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return PayrollItemPayRequest(
      method: PayrollItemPayRequestMethod.fromJson(json["method"]),
      accountId: json.containsKey("accountId") ? json["accountId"] as String : null,
      reference: json.containsKey("reference") ? json["reference"] as String : null,
      businessDate: json.containsKey("businessDate") ? json["businessDate"] as String : null,
      note: json.containsKey("note") ? json["note"] as String : null,
    );
  }

  final PayrollItemPayRequestMethod method;

  final String? accountId;

  final String? reference;

  final String? businessDate;

  final String? note;

  static const _knownKeys = <String>{"method", "accountId", "reference", "businessDate", "note"};

  Map<String, Object?> toJson() => {
    "method": this.method.toJson(),
    if (this.accountId != null) "accountId": this.accountId,
    if (this.reference != null) "reference": this.reference,
    if (this.businessDate != null) "businessDate": this.businessDate,
    if (this.note != null) "note": this.note,
  };
}
