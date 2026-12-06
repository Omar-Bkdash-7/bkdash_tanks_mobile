class SupplierPaymentsControllerCreateRequestAllocationsItem {
  const SupplierPaymentsControllerCreateRequestAllocationsItem({
    required this.invoiceId,
    required this.amount,
  });

  factory SupplierPaymentsControllerCreateRequestAllocationsItem.fromJson(
    Map<String, Object?> json,
  ) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return SupplierPaymentsControllerCreateRequestAllocationsItem(
      invoiceId: json["invoiceId"] as String,
      amount: json["amount"] as String,
    );
  }

  final String invoiceId;

  final String amount;

  static const _knownKeys = <String>{"invoiceId", "amount"};

  Map<String, Object?> toJson() => {"invoiceId": this.invoiceId, "amount": this.amount};
}
