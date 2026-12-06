import 'finance_transfers_list_response_transfers_item_status.dart';

class FinanceTransfersListResponseTransfersItem {
  const FinanceTransfersListResponseTransfersItem({
    required this.transferId,
    required this.docNo,
    required this.fromAccountId,
    required this.toAccountId,
    required this.fromCurrency,
    required this.toCurrency,
    required this.fromAmount,
    required this.toAmount,
    required this.fxRate,
    required this.transferDate,
    required this.status,
    required this.note,
    required this.voidedAt,
    required this.createdAt,
  });

  factory FinanceTransfersListResponseTransfersItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("note")) {
      throw ArgumentError("Missing required property: note");
    }
    if (!json.containsKey("voidedAt")) {
      throw ArgumentError("Missing required property: voidedAt");
    }
    return FinanceTransfersListResponseTransfersItem(
      transferId: json["transferId"] as String,
      docNo: json["docNo"] as String,
      fromAccountId: json["fromAccountId"] as String,
      toAccountId: json["toAccountId"] as String,
      fromCurrency: json["fromCurrency"] as String,
      toCurrency: json["toCurrency"] as String,
      fromAmount: json["fromAmount"] as String,
      toAmount: json["toAmount"] as String,
      fxRate: json["fxRate"] as String,
      transferDate: json["transferDate"] as String,
      status: FinanceTransfersListResponseTransfersItemStatus.fromJson(json["status"]),
      note: json["note"] as String?,
      voidedAt: json["voidedAt"] == null
          ? null
          : DateTime.parse(json["voidedAt"] as String).toUtc(),
      createdAt: DateTime.parse(json["createdAt"] as String).toUtc(),
    );
  }

  final String transferId;

  final String docNo;

  final String fromAccountId;

  final String toAccountId;

  final String fromCurrency;

  final String toCurrency;

  final String fromAmount;

  final String toAmount;

  final String fxRate;

  final String transferDate;

  final FinanceTransfersListResponseTransfersItemStatus status;

  final String? note;

  final DateTime? voidedAt;

  final DateTime createdAt;

  static const _knownKeys = <String>{
    "transferId",
    "docNo",
    "fromAccountId",
    "toAccountId",
    "fromCurrency",
    "toCurrency",
    "fromAmount",
    "toAmount",
    "fxRate",
    "transferDate",
    "status",
    "note",
    "voidedAt",
    "createdAt",
  };

  Map<String, Object?> toJson() => {
    "transferId": this.transferId,
    "docNo": this.docNo,
    "fromAccountId": this.fromAccountId,
    "toAccountId": this.toAccountId,
    "fromCurrency": this.fromCurrency,
    "toCurrency": this.toCurrency,
    "fromAmount": this.fromAmount,
    "toAmount": this.toAmount,
    "fxRate": this.fxRate,
    "transferDate": this.transferDate,
    "status": this.status.toJson(),
    "note": this.note,
    "voidedAt": this.voidedAt?.toUtc().toIso8601String(),
    "createdAt": this.createdAt.toUtc().toIso8601String(),
  };
}
