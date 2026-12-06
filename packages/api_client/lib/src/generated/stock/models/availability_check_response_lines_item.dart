class AvailabilityCheckResponseLinesItem {
  const AvailabilityCheckResponseLinesItem({
    required this.itemId,
    required this.sku,
    required this.onHand,
    required this.reserved,
    required this.available,
    required this.requested,
    required this.sufficient,
  });

  factory AvailabilityCheckResponseLinesItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return AvailabilityCheckResponseLinesItem(
      itemId: json["itemId"] as String,
      sku: json["sku"] as String,
      onHand: json["onHand"] as String,
      reserved: json["reserved"] as String,
      available: json["available"] as String,
      requested: json["requested"] as String,
      sufficient: json["sufficient"] as bool,
    );
  }

  final String itemId;

  final String sku;

  final String onHand;

  final String reserved;

  final String available;

  final String requested;

  final bool sufficient;

  static const _knownKeys = <String>{
    "itemId",
    "sku",
    "onHand",
    "reserved",
    "available",
    "requested",
    "sufficient",
  };

  Map<String, Object?> toJson() => {
    "itemId": this.itemId,
    "sku": this.sku,
    "onHand": this.onHand,
    "reserved": this.reserved,
    "available": this.available,
    "requested": this.requested,
    "sufficient": this.sufficient,
  };
}
