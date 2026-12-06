class InvoicesControllerCreateRequestLinesItem {
  const InvoicesControllerCreateRequestLinesItem({
    required this.itemId,
    required this.quantity,
    this.unitPrice,
    this.discountAmount,
  });

  factory InvoicesControllerCreateRequestLinesItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return InvoicesControllerCreateRequestLinesItem(
      itemId: json["itemId"] as String,
      quantity: json["quantity"] as String,
      unitPrice: json.containsKey("unitPrice") ? json["unitPrice"] as String : null,
      discountAmount: json.containsKey("discountAmount") ? json["discountAmount"] as String : null,
    );
  }

  final String itemId;

  final String quantity;

  final String? unitPrice;

  final String? discountAmount;

  static const _knownKeys = <String>{"itemId", "quantity", "unitPrice", "discountAmount"};

  Map<String, Object?> toJson() => {
    "itemId": this.itemId,
    "quantity": this.quantity,
    if (this.unitPrice != null) "unitPrice": this.unitPrice,
    if (this.discountAmount != null) "discountAmount": this.discountAmount,
  };
}
