class PriceListsControllerCreateRequestItemsItem {
  const PriceListsControllerCreateRequestItemsItem({
    required this.itemId,
    required this.currency,
    this.minQty = "1",
    required this.unitPrice,
  });

  factory PriceListsControllerCreateRequestItemsItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return PriceListsControllerCreateRequestItemsItem(
      itemId: json["itemId"] as String,
      currency: json["currency"] as String,
      minQty: json.containsKey("minQty") ? json["minQty"] as String : "1",
      unitPrice: json["unitPrice"] as String,
    );
  }

  final String itemId;

  final String currency;

  final String minQty;

  final String unitPrice;

  static const _knownKeys = <String>{"itemId", "currency", "minQty", "unitPrice"};

  Map<String, Object?> toJson() => {
    "itemId": this.itemId,
    "currency": this.currency,
    "minQty": this.minQty,
    "unitPrice": this.unitPrice,
  };
}
