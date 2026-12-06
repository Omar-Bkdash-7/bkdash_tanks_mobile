class SupplierPaymentsListResponsePaymentsItemAllocationsItem {
  const SupplierPaymentsListResponsePaymentsItemAllocationsItem({
    required this.allocationId,
    required this.invoiceId,
    required this.amount,
  });

  factory SupplierPaymentsListResponsePaymentsItemAllocationsItem.fromJson(
    Map<String, Object?> json,
  ) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return SupplierPaymentsListResponsePaymentsItemAllocationsItem(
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
