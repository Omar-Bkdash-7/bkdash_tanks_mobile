import 'ledger_list_response_movements_item_source_type.dart';
import 'ledger_list_response_movements_item_type.dart';

class LedgerListResponseMovementsItem {
  const LedgerListResponseMovementsItem({
    required this.movementId,
    required this.itemId,
    required this.sku,
    required this.name,
    required this.type,
    required this.quantity,
    required this.balanceAfter,
    required this.sourceType,
    required this.sourceId,
    required this.sourceLineId,
    required this.reversalOfId,
    required this.businessDate,
    required this.occurredAt,
    required this.note,
    this.unitCostBase,
    this.valueBase,
    this.avgCostAfter,
  });

  factory LedgerListResponseMovementsItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("sourceLineId")) {
      throw ArgumentError("Missing required property: sourceLineId");
    }
    if (!json.containsKey("reversalOfId")) {
      throw ArgumentError("Missing required property: reversalOfId");
    }
    if (!json.containsKey("note")) {
      throw ArgumentError("Missing required property: note");
    }
    return LedgerListResponseMovementsItem(
      movementId: json["movementId"] as String,
      itemId: json["itemId"] as String,
      sku: json["sku"] as String,
      name: json["name"] as String,
      type: LedgerListResponseMovementsItemType.fromJson(json["type"]),
      quantity: json["quantity"] as String,
      balanceAfter: json["balanceAfter"] as String,
      sourceType: LedgerListResponseMovementsItemSourceType.fromJson(json["sourceType"]),
      sourceId: json["sourceId"] as String,
      sourceLineId: json["sourceLineId"] as String?,
      reversalOfId: json["reversalOfId"] as String?,
      businessDate: json["businessDate"] as String,
      occurredAt: json["occurredAt"] as String,
      note: json["note"] as String?,
      unitCostBase: json.containsKey("unitCostBase") ? json["unitCostBase"] as String : null,
      valueBase: json.containsKey("valueBase") ? json["valueBase"] as String : null,
      avgCostAfter: json.containsKey("avgCostAfter") ? json["avgCostAfter"] as String : null,
    );
  }

  final String movementId;

  final String itemId;

  final String sku;

  final String name;

  final LedgerListResponseMovementsItemType type;

  final String quantity;

  final String balanceAfter;

  final LedgerListResponseMovementsItemSourceType sourceType;

  final String sourceId;

  final String? sourceLineId;

  final String? reversalOfId;

  final String businessDate;

  final String occurredAt;

  final String? note;

  final String? unitCostBase;

  final String? valueBase;

  final String? avgCostAfter;

  static const _knownKeys = <String>{
    "movementId",
    "itemId",
    "sku",
    "name",
    "type",
    "quantity",
    "balanceAfter",
    "sourceType",
    "sourceId",
    "sourceLineId",
    "reversalOfId",
    "businessDate",
    "occurredAt",
    "note",
    "unitCostBase",
    "valueBase",
    "avgCostAfter",
  };

  Map<String, Object?> toJson() => {
    "movementId": this.movementId,
    "itemId": this.itemId,
    "sku": this.sku,
    "name": this.name,
    "type": this.type.toJson(),
    "quantity": this.quantity,
    "balanceAfter": this.balanceAfter,
    "sourceType": this.sourceType.toJson(),
    "sourceId": this.sourceId,
    "sourceLineId": this.sourceLineId,
    "reversalOfId": this.reversalOfId,
    "businessDate": this.businessDate,
    "occurredAt": this.occurredAt,
    "note": this.note,
    if (this.unitCostBase != null) "unitCostBase": this.unitCostBase,
    if (this.valueBase != null) "valueBase": this.valueBase,
    if (this.avgCostAfter != null) "avgCostAfter": this.avgCostAfter,
  };
}
