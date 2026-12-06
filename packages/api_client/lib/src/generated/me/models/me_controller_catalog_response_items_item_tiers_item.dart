class MeControllerCatalogResponseItemsItemTiersItem {
  const MeControllerCatalogResponseItemsItemTiersItem({
    required this.minQty,
    required this.unitPrice,
  });

  factory MeControllerCatalogResponseItemsItemTiersItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return MeControllerCatalogResponseItemsItemTiersItem(
      minQty: json["minQty"] as String,
      unitPrice: json["unitPrice"] as String,
    );
  }

  final String minQty;

  final String unitPrice;

  static const _knownKeys = <String>{"minQty", "unitPrice"};

  Map<String, Object?> toJson() => {"minQty": this.minQty, "unitPrice": this.unitPrice};
}
