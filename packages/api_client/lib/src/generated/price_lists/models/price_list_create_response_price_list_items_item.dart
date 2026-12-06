class PriceListCreateResponsePriceListItemsItem {
  const PriceListCreateResponsePriceListItemsItem({
    required this.itemId,
    required this.itemSku,
    required this.itemName,
    required this.currency,
    required this.minQty,
    required this.unitPrice,
    required this.updatedAt,
  });

  factory PriceListCreateResponsePriceListItemsItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return PriceListCreateResponsePriceListItemsItem(
      itemId: json["itemId"] as String,
      itemSku: json["itemSku"] as String,
      itemName: json["itemName"] as String,
      currency: json["currency"] as String,
      minQty: json["minQty"] as String,
      unitPrice: json["unitPrice"] as String,
      updatedAt: DateTime.parse(json["updatedAt"] as String).toUtc(),
    );
  }

  final String itemId;

  final String itemSku;

  final String itemName;

  final String currency;

  final String minQty;

  final String unitPrice;

  final DateTime updatedAt;

  static const _knownKeys = <String>{
    "itemId",
    "itemSku",
    "itemName",
    "currency",
    "minQty",
    "unitPrice",
    "updatedAt",
  };

  Map<String, Object?> toJson() => {
    "itemId": this.itemId,
    "itemSku": this.itemSku,
    "itemName": this.itemName,
    "currency": this.currency,
    "minQty": this.minQty,
    "unitPrice": this.unitPrice,
    "updatedAt": this.updatedAt.toUtc().toIso8601String(),
  };
}
