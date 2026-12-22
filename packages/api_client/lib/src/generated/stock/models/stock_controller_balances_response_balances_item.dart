import 'stock_controller_balances_response_balances_item_type.dart';

class StockControllerBalancesResponseBalancesItem {
  const StockControllerBalancesResponseBalancesItem({
    required this.itemId,
    required this.sku,
    required this.name,
    required this.nameEn,
    required this.type,
    required this.unitCode,
    required this.unitName,
    this.imageKey,
    this.imageUrl,
    required this.onHand,
    required this.reserved,
    required this.available,
    required this.minStockLevel,
    required this.lowStock,
    required this.lastMovementAt,
    this.avgCostBase,
    this.valueBase,
  });

  factory StockControllerBalancesResponseBalancesItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("nameEn")) {
      throw ArgumentError("Missing required property: nameEn");
    }
    if (!json.containsKey("minStockLevel")) {
      throw ArgumentError("Missing required property: minStockLevel");
    }
    if (!json.containsKey("lastMovementAt")) {
      throw ArgumentError("Missing required property: lastMovementAt");
    }
    return StockControllerBalancesResponseBalancesItem(
      itemId: json["itemId"] as String,
      sku: json["sku"] as String,
      name: json["name"] as String,
      nameEn: json["nameEn"] as String?,
      type: StockControllerBalancesResponseBalancesItemType.fromJson(json["type"]),
      unitCode: json["unitCode"] as String,
      unitName: json["unitName"] as String,
      imageKey: json.containsKey("imageKey") ? json["imageKey"] as String? : null,
      imageUrl: json.containsKey("imageUrl") ? json["imageUrl"] as String? : null,
      onHand: json["onHand"] as String,
      reserved: json["reserved"] as String,
      available: json["available"] as String,
      minStockLevel: json["minStockLevel"] as String?,
      lowStock: json["lowStock"] as bool,
      lastMovementAt: json["lastMovementAt"] as String?,
      avgCostBase: json.containsKey("avgCostBase") ? json["avgCostBase"] as String : null,
      valueBase: json.containsKey("valueBase") ? json["valueBase"] as String : null,
    );
  }

  final String itemId;

  final String sku;

  final String name;

  final String? nameEn;

  final StockControllerBalancesResponseBalancesItemType type;

  final String unitCode;

  final String unitName;

  final String? imageKey;

  final String? imageUrl;

  final String onHand;

  final String reserved;

  final String available;

  final String? minStockLevel;

  final bool lowStock;

  final String? lastMovementAt;

  final String? avgCostBase;

  final String? valueBase;

  static const _knownKeys = <String>{
    "itemId",
    "sku",
    "name",
    "nameEn",
    "type",
    "unitCode",
    "unitName",
    "imageKey",
    "imageUrl",
    "onHand",
    "reserved",
    "available",
    "minStockLevel",
    "lowStock",
    "lastMovementAt",
    "avgCostBase",
    "valueBase",
  };

  Map<String, Object?> toJson() => {
    "itemId": this.itemId,
    "sku": this.sku,
    "name": this.name,
    "nameEn": this.nameEn,
    "type": this.type.toJson(),
    "unitCode": this.unitCode,
    "unitName": this.unitName,
    if (this.imageKey != null) "imageKey": this.imageKey,
    if (this.imageUrl != null) "imageUrl": this.imageUrl,
    "onHand": this.onHand,
    "reserved": this.reserved,
    "available": this.available,
    "minStockLevel": this.minStockLevel,
    "lowStock": this.lowStock,
    "lastMovementAt": this.lastMovementAt,
    if (this.avgCostBase != null) "avgCostBase": this.avgCostBase,
    if (this.valueBase != null) "valueBase": this.valueBase,
  };
}
