import 'sales_returns_list_response_returns_item_lines_item_condition.dart';

class SalesReturnsListResponseReturnsItemLinesItem {
  const SalesReturnsListResponseReturnsItemLinesItem({
    required this.lineId,
    required this.invoiceLineId,
    required this.itemId,
    required this.itemSku,
    required this.itemName,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
    required this.condition,
  });

  factory SalesReturnsListResponseReturnsItemLinesItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return SalesReturnsListResponseReturnsItemLinesItem(
      lineId: json["lineId"] as String,
      invoiceLineId: json["invoiceLineId"] as String,
      itemId: json["itemId"] as String,
      itemSku: json["itemSku"] as String,
      itemName: json["itemName"] as String,
      quantity: json["quantity"] as String,
      unitPrice: json["unitPrice"] as String,
      lineTotal: json["lineTotal"] as String,
      condition: SalesReturnsListResponseReturnsItemLinesItemCondition.fromJson(json["condition"]),
    );
  }

  final String lineId;

  final String invoiceLineId;

  final String itemId;

  final String itemSku;

  final String itemName;

  final String quantity;

  final String unitPrice;

  final String lineTotal;

  final SalesReturnsListResponseReturnsItemLinesItemCondition condition;

  static const _knownKeys = <String>{
    "lineId",
    "invoiceLineId",
    "itemId",
    "itemSku",
    "itemName",
    "quantity",
    "unitPrice",
    "lineTotal",
    "condition",
  };

  Map<String, Object?> toJson() => {
    "lineId": this.lineId,
    "invoiceLineId": this.invoiceLineId,
    "itemId": this.itemId,
    "itemSku": this.itemSku,
    "itemName": this.itemName,
    "quantity": this.quantity,
    "unitPrice": this.unitPrice,
    "lineTotal": this.lineTotal,
    "condition": this.condition.toJson(),
  };
}
