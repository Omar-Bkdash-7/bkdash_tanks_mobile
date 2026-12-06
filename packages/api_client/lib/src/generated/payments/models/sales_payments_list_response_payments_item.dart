import 'sales_payments_list_response_payments_item_allocations_item.dart';
import 'sales_payments_list_response_payments_item_method.dart';
import 'sales_payments_list_response_payments_item_status.dart';

class SalesPaymentsListResponsePaymentsItem {
  const SalesPaymentsListResponsePaymentsItem({
    required this.paymentId,
    required this.receiptNo,
    required this.customerId,
    required this.status,
    required this.paymentDate,
    required this.tenderCurrency,
    required this.tenderAmount,
    required this.fxRate,
    required this.baseAmount,
    required this.settleCurrency,
    required this.settleAmount,
    required this.method,
    required this.accountId,
    required this.reference,
    required this.note,
    required this.receivedBy,
    required this.unallocated,
    required this.voidedAt,
    required this.voidedBy,
    required this.voidReason,
    required this.allocations,
  });

  factory SalesPaymentsListResponsePaymentsItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("accountId")) {
      throw ArgumentError("Missing required property: accountId");
    }
    if (!json.containsKey("reference")) {
      throw ArgumentError("Missing required property: reference");
    }
    if (!json.containsKey("note")) {
      throw ArgumentError("Missing required property: note");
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
    return SalesPaymentsListResponsePaymentsItem(
      paymentId: json["paymentId"] as String,
      receiptNo: json["receiptNo"] as String,
      customerId: json["customerId"] as String,
      status: SalesPaymentsListResponsePaymentsItemStatus.fromJson(json["status"]),
      paymentDate: json["paymentDate"] as String,
      tenderCurrency: json["tenderCurrency"] as String,
      tenderAmount: json["tenderAmount"] as String,
      fxRate: json["fxRate"] as String,
      baseAmount: json["baseAmount"] as String,
      settleCurrency: json["settleCurrency"] as String,
      settleAmount: json["settleAmount"] as String,
      method: SalesPaymentsListResponsePaymentsItemMethod.fromJson(json["method"]),
      accountId: json["accountId"] as String?,
      reference: json["reference"] as String?,
      note: json["note"] as String?,
      receivedBy: json["receivedBy"] as String,
      unallocated: json["unallocated"] as String,
      voidedAt: json["voidedAt"] as String?,
      voidedBy: json["voidedBy"] as String?,
      voidReason: json["voidReason"] as String?,
      allocations: (json["allocations"] as List<Object?>)
          .map(
            (item) => SalesPaymentsListResponsePaymentsItemAllocationsItem.fromJson(
              item as Map<String, Object?>,
            ),
          )
          .toList(),
    );
  }

  final String paymentId;

  final String receiptNo;

  final String customerId;

  final SalesPaymentsListResponsePaymentsItemStatus status;

  final String paymentDate;

  final String tenderCurrency;

  final String tenderAmount;

  final String fxRate;

  final String baseAmount;

  final String settleCurrency;

  final String settleAmount;

  final SalesPaymentsListResponsePaymentsItemMethod method;

  final String? accountId;

  final String? reference;

  final String? note;

  final String receivedBy;

  final String unallocated;

  final String? voidedAt;

  final String? voidedBy;

  final String? voidReason;

  final List<SalesPaymentsListResponsePaymentsItemAllocationsItem> allocations;

  static const _knownKeys = <String>{
    "paymentId",
    "receiptNo",
    "customerId",
    "status",
    "paymentDate",
    "tenderCurrency",
    "tenderAmount",
    "fxRate",
    "baseAmount",
    "settleCurrency",
    "settleAmount",
    "method",
    "accountId",
    "reference",
    "note",
    "receivedBy",
    "unallocated",
    "voidedAt",
    "voidedBy",
    "voidReason",
    "allocations",
  };

  Map<String, Object?> toJson() => {
    "paymentId": this.paymentId,
    "receiptNo": this.receiptNo,
    "customerId": this.customerId,
    "status": this.status.toJson(),
    "paymentDate": this.paymentDate,
    "tenderCurrency": this.tenderCurrency,
    "tenderAmount": this.tenderAmount,
    "fxRate": this.fxRate,
    "baseAmount": this.baseAmount,
    "settleCurrency": this.settleCurrency,
    "settleAmount": this.settleAmount,
    "method": this.method.toJson(),
    "accountId": this.accountId,
    "reference": this.reference,
    "note": this.note,
    "receivedBy": this.receivedBy,
    "unallocated": this.unallocated,
    "voidedAt": this.voidedAt,
    "voidedBy": this.voidedBy,
    "voidReason": this.voidReason,
    "allocations": this.allocations.map((item) => item.toJson()).toList(),
  };
}
