import 'sales_payments_controller_create_request_allocations_item.dart';
import 'sales_payments_controller_create_request_method.dart';

class SalesPaymentsControllerCreateRequest {
  const SalesPaymentsControllerCreateRequest({
    required this.customerId,
    this.paymentDate,
    required this.tenderCurrency,
    required this.tenderAmount,
    this.fxRate,
    required this.settleCurrency,
    this.settleAmount,
    required this.method,
    this.accountId,
    this.reference,
    this.note,
    this.allocations,
  });

  factory SalesPaymentsControllerCreateRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return SalesPaymentsControllerCreateRequest(
      customerId: json["customerId"] as String,
      paymentDate: json.containsKey("paymentDate") ? json["paymentDate"] as String : null,
      tenderCurrency: json["tenderCurrency"] as String,
      tenderAmount: json["tenderAmount"] as String,
      fxRate: json.containsKey("fxRate") ? json["fxRate"] as String : null,
      settleCurrency: json["settleCurrency"] as String,
      settleAmount: json.containsKey("settleAmount") ? json["settleAmount"] as String : null,
      method: SalesPaymentsControllerCreateRequestMethod.fromJson(json["method"]),
      accountId: json.containsKey("accountId") ? json["accountId"] as String : null,
      reference: json.containsKey("reference") ? json["reference"] as String : null,
      note: json.containsKey("note") ? json["note"] as String : null,
      allocations: json.containsKey("allocations")
          ? (json["allocations"] as List<Object?>)
                .map(
                  (item) => SalesPaymentsControllerCreateRequestAllocationsItem.fromJson(
                    item as Map<String, Object?>,
                  ),
                )
                .toList()
          : null,
    );
  }

  final String customerId;

  final String? paymentDate;

  final String tenderCurrency;

  final String tenderAmount;

  final String? fxRate;

  final String settleCurrency;

  final String? settleAmount;

  final SalesPaymentsControllerCreateRequestMethod method;

  final String? accountId;

  final String? reference;

  final String? note;

  final List<SalesPaymentsControllerCreateRequestAllocationsItem>? allocations;

  static const _knownKeys = <String>{
    "customerId",
    "paymentDate",
    "tenderCurrency",
    "tenderAmount",
    "fxRate",
    "settleCurrency",
    "settleAmount",
    "method",
    "accountId",
    "reference",
    "note",
    "allocations",
  };

  Map<String, Object?> toJson() => {
    "customerId": this.customerId,
    if (this.paymentDate != null) "paymentDate": this.paymentDate,
    "tenderCurrency": this.tenderCurrency,
    "tenderAmount": this.tenderAmount,
    if (this.fxRate != null) "fxRate": this.fxRate,
    "settleCurrency": this.settleCurrency,
    if (this.settleAmount != null) "settleAmount": this.settleAmount,
    "method": this.method.toJson(),
    if (this.accountId != null) "accountId": this.accountId,
    if (this.reference != null) "reference": this.reference,
    if (this.note != null) "note": this.note,
    if (this.allocations != null)
      "allocations": this.allocations?.map((item) => item.toJson()).toList(),
  };
}
