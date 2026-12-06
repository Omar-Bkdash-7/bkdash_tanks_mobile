class PurchaseInvoicesControllerUpdateRequestLinesItem {
  const PurchaseInvoicesControllerUpdateRequestLinesItem({
    required this.itemId,
    required this.quantity,
    required this.unitPrice,
    this.discountAmount,
  });

  factory PurchaseInvoicesControllerUpdateRequestLinesItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return PurchaseInvoicesControllerUpdateRequestLinesItem(
      itemId: json["itemId"] as String,
      quantity: json["quantity"] as String,
      unitPrice: json["unitPrice"] as String,
      discountAmount: json.containsKey("discountAmount") ? json["discountAmount"] as String : null,
    );
  }

  final String itemId;

  final String quantity;

  final String unitPrice;

  final String? discountAmount;

  static const _knownKeys = <String>{"itemId", "quantity", "unitPrice", "discountAmount"};

  Map<String, Object?> toJson() => {
    "itemId": this.itemId,
    "quantity": this.quantity,
    "unitPrice": this.unitPrice,
    if (this.discountAmount != null) "discountAmount": this.discountAmount,
  };
}
