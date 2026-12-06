class SupplierPaymentCreateResponsePaymentAllocationsItem {
  const SupplierPaymentCreateResponsePaymentAllocationsItem({
    required this.allocationId,
    required this.invoiceId,
    required this.amount,
  });

  factory SupplierPaymentCreateResponsePaymentAllocationsItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return SupplierPaymentCreateResponsePaymentAllocationsItem(
      allocationId: json["allocationId"] as String,
      invoiceId: json["invoiceId"] as String,
      amount: json["amount"] as String,
    );
  }

  final String allocationId;

  final String invoiceId;

  final String amount;

  static const _knownKeys = <String>{"allocationId", "invoiceId", "amount"};

  Map<String, Object?> toJson() => {
    "allocationId": this.allocationId,
    "invoiceId": this.invoiceId,
    "amount": this.amount,
  };
}
