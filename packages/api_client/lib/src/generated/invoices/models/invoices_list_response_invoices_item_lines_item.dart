class InvoicesListResponseInvoicesItemLinesItem {
  const InvoicesListResponseInvoicesItemLinesItem({
    required this.lineId,
    required this.orderLineId,
    required this.lineNo,
    required this.itemId,
    required this.itemSku,
    required this.itemName,
    required this.unitCode,
    required this.quantity,
    required this.unitPrice,
    required this.discountAmount,
    required this.lineTotal,
    required this.unitCostBase,
    required this.returnedQty,
  });

  factory InvoicesListResponseInvoicesItemLinesItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("orderLineId")) {
      throw ArgumentError("Missing required property: orderLineId");
    }
    if (!json.containsKey("unitCostBase")) {
      throw ArgumentError("Missing required property: unitCostBase");
    }
    return InvoicesListResponseInvoicesItemLinesItem(
      lineId: json["lineId"] as String,
      orderLineId: json["orderLineId"] as String?,
      lineNo: _readJsonInteger(json["lineNo"]),
      itemId: json["itemId"] as String,
      itemSku: json["itemSku"] as String,
      itemName: json["itemName"] as String,
      unitCode: json["unitCode"] as String,
      quantity: json["quantity"] as String,
      unitPrice: json["unitPrice"] as String,
      discountAmount: json["discountAmount"] as String,
      lineTotal: json["lineTotal"] as String,
      unitCostBase: json["unitCostBase"] as String?,
      returnedQty: json["returnedQty"] as String,
    );
  }

  final String lineId;

  final String? orderLineId;

  final int lineNo;

  final String itemId;

  final String itemSku;

  final String itemName;

  final String unitCode;

  final String quantity;

  final String unitPrice;

  final String discountAmount;

  final String lineTotal;

  final String? unitCostBase;

  final String returnedQty;

  static const _knownKeys = <String>{
    "lineId",
    "orderLineId",
    "lineNo",
    "itemId",
    "itemSku",
    "itemName",
    "unitCode",
    "quantity",
    "unitPrice",
    "discountAmount",
    "lineTotal",
    "unitCostBase",
    "returnedQty",
  };

  Map<String, Object?> toJson() => {
    "lineId": this.lineId,
    "orderLineId": this.orderLineId,
    "lineNo": this.lineNo,
    "itemId": this.itemId,
    "itemSku": this.itemSku,
    "itemName": this.itemName,
    "unitCode": this.unitCode,
    "quantity": this.quantity,
    "unitPrice": this.unitPrice,
    "discountAmount": this.discountAmount,
    "lineTotal": this.lineTotal,
    "unitCostBase": this.unitCostBase,
    "returnedQty": this.returnedQty,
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
