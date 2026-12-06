import 'supplier_statement_response_entries_item_entry_type.dart';

class SupplierStatementResponseEntriesItem {
  const SupplierStatementResponseEntriesItem({
    required this.entryId,
    required this.entryType,
    required this.amount,
    required this.fxRate,
    required this.baseAmount,
    required this.sourceType,
    required this.sourceId,
    required this.reversalOfId,
    required this.businessDate,
    required this.occurredAt,
    required this.note,
  });

  factory SupplierStatementResponseEntriesItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("sourceId")) {
      throw ArgumentError("Missing required property: sourceId");
    }
    if (!json.containsKey("reversalOfId")) {
      throw ArgumentError("Missing required property: reversalOfId");
    }
    if (!json.containsKey("note")) {
      throw ArgumentError("Missing required property: note");
    }
    return SupplierStatementResponseEntriesItem(
      entryId: json["entryId"] as String,
      entryType: SupplierStatementResponseEntriesItemEntryType.fromJson(json["entryType"]),
      amount: json["amount"] as String,
      fxRate: json["fxRate"] as String,
      baseAmount: json["baseAmount"] as String,
      sourceType: json["sourceType"] as String,
      sourceId: json["sourceId"] as String?,
      reversalOfId: json["reversalOfId"] as String?,
      businessDate: json["businessDate"] as String,
      occurredAt: json["occurredAt"] as String,
      note: json["note"] as String?,
    );
  }

  final String entryId;

  final SupplierStatementResponseEntriesItemEntryType entryType;

  final String amount;

  final String fxRate;

  final String baseAmount;

  final String sourceType;

  final String? sourceId;

  final String? reversalOfId;

  final String businessDate;

  final String occurredAt;

  final String? note;

  static const _knownKeys = <String>{
    "entryId",
    "entryType",
    "amount",
    "fxRate",
    "baseAmount",
    "sourceType",
    "sourceId",
    "reversalOfId",
    "businessDate",
    "occurredAt",
    "note",
  };

  Map<String, Object?> toJson() => {
    "entryId": this.entryId,
    "entryType": this.entryType.toJson(),
    "amount": this.amount,
    "fxRate": this.fxRate,
    "baseAmount": this.baseAmount,
    "sourceType": this.sourceType,
    "sourceId": this.sourceId,
    "reversalOfId": this.reversalOfId,
    "businessDate": this.businessDate,
    "occurredAt": this.occurredAt,
    "note": this.note,
  };
}
