import 'supplier_payments_list_response_payments_item_allocations_item.dart';
import 'supplier_payments_list_response_payments_item_method.dart';
import 'supplier_payments_list_response_payments_item_status.dart';

class SupplierPaymentsListResponsePaymentsItem {
  const SupplierPaymentsListResponsePaymentsItem({
    required this.paymentId,
    required this.docNo,
    required this.supplierId,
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
    required this.unallocated,
    required this.voidedAt,
    required this.voidedBy,
    required this.voidReason,
    required this.allocations,
  });

  factory SupplierPaymentsListResponsePaymentsItem.fromJson(Map<String, Object?> json) {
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
    return SupplierPaymentsListResponsePaymentsItem(
      paymentId: json["paymentId"] as String,
      docNo: json["docNo"] as String,
      supplierId: json["supplierId"] as String,
      status: SupplierPaymentsListResponsePaymentsItemStatus.fromJson(json["status"]),
      paymentDate: json["paymentDate"] as String,
      tenderCurrency: json["tenderCurrency"] as String,
      tenderAmount: json["tenderAmount"] as String,
      fxRate: json["fxRate"] as String,
      baseAmount: json["baseAmount"] as String,
      settleCurrency: json["settleCurrency"] as String,
      settleAmount: json["settleAmount"] as String,
      method: SupplierPaymentsListResponsePaymentsItemMethod.fromJson(json["method"]),
      accountId: json["accountId"] as String?,
      reference: json["reference"] as String?,
      note: json["note"] as String?,
      unallocated: json["unallocated"] as String,
      voidedAt: json["voidedAt"] as String?,
      voidedBy: json["voidedBy"] as String?,
      voidReason: json["voidReason"] as String?,
      allocations: (json["allocations"] as List<Object?>)
          .map(
            (item) => SupplierPaymentsListResponsePaymentsItemAllocationsItem.fromJson(
              item as Map<String, Object?>,
            ),
          )
          .toList(),
    );
  }

  final String paymentId;

  final String docNo;

  final String supplierId;

  final SupplierPaymentsListResponsePaymentsItemStatus status;

  final String paymentDate;

  final String tenderCurrency;

  final String tenderAmount;

  final String fxRate;

  final String baseAmount;

  final String settleCurrency;

  final String settleAmount;

  final SupplierPaymentsListResponsePaymentsItemMethod method;

  final String? accountId;

  final String? reference;

  final String? note;

  final String unallocated;

  final String? voidedAt;

  final String? voidedBy;

  final String? voidReason;

  final List<SupplierPaymentsListResponsePaymentsItemAllocationsItem> allocations;

  static const _knownKeys = <String>{
    "paymentId",
    "docNo",
    "supplierId",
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
    "unallocated",
    "voidedAt",
    "voidedBy",
    "voidReason",
    "allocations",
  };

  Map<String, Object?> toJson() => {
    "paymentId": this.paymentId,
    "docNo": this.docNo,
    "supplierId": this.supplierId,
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
    "unallocated": this.unallocated,
    "voidedAt": this.voidedAt,
    "voidedBy": this.voidedBy,
    "voidReason": this.voidReason,
    "allocations": this.allocations.map((item) => item.toJson()).toList(),
  };
}
