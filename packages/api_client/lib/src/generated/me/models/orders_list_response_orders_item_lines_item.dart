class OrdersListResponseOrdersItemLinesItem {
  const OrdersListResponseOrdersItemLinesItem({
    required this.lineId,
    required this.lineNo,
    required this.itemId,
    required this.itemSku,
    required this.itemName,
    required this.unitCode,
    required this.quantity,
    required this.unitPrice,
    required this.discountAmount,
    required this.lineTotal,
    required this.invoicedQty,
  });

  factory OrdersListResponseOrdersItemLinesItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return OrdersListResponseOrdersItemLinesItem(
      lineId: json["lineId"] as String,
      lineNo: _readJsonInteger(json["lineNo"]),
      itemId: json["itemId"] as String,
      itemSku: json["itemSku"] as String,
      itemName: json["itemName"] as String,
      unitCode: json["unitCode"] as String,
      quantity: json["quantity"] as String,
      unitPrice: json["unitPrice"] as String,
      discountAmount: json["discountAmount"] as String,
      lineTotal: json["lineTotal"] as String,
      invoicedQty: json["invoicedQty"] as String,
    );
  }

  final String lineId;

  final int lineNo;

  final String itemId;

  final String itemSku;

  final String itemName;

  final String unitCode;

  final String quantity;

  final String unitPrice;

  final String discountAmount;

  final String lineTotal;

  final String invoicedQty;

  static const _knownKeys = <String>{
    "lineId",
    "lineNo",
    "itemId",
    "itemSku",
    "itemName",
    "unitCode",
    "quantity",
    "unitPrice",
    "discountAmount",
    "lineTotal",
    "invoicedQty",
  };

  Map<String, Object?> toJson() => {
    "lineId": this.lineId,
    "lineNo": this.lineNo,
    "itemId": this.itemId,
    "itemSku": this.itemSku,
    "itemName": this.itemName,
    "unitCode": this.unitCode,
    "quantity": this.quantity,
    "unitPrice": this.unitPrice,
    "discountAmount": this.discountAmount,
    "lineTotal": this.lineTotal,
    "invoicedQty": this.invoicedQty,
  };
}

int _readJsonInteger(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is double && value.isFinite && value == value.toInt()) {
    return value.toInt();
  }
  throw FormatException('Expected a JSON integer.', value);
}
