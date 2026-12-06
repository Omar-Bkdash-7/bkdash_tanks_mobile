class StockControllerAvailabilityRequestLinesItem {
  const StockControllerAvailabilityRequestLinesItem({required this.itemId, required this.quantity});

  factory StockControllerAvailabilityRequestLinesItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return StockControllerAvailabilityRequestLinesItem(
      itemId: json["itemId"] as String,
      quantity: json["quantity"] as String,
    );
  }

  final String itemId;

  final String quantity;

  static const _knownKeys = <String>{"itemId", "quantity"};

  Map<String, Object?> toJson() => {"itemId": this.itemId, "quantity": this.quantity};
}
