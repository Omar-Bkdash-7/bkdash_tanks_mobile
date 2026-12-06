class SalesPaymentsListResponsePaymentsItemAllocationsItem {
  const SalesPaymentsListResponsePaymentsItemAllocationsItem({
    required this.allocationId,
    required this.invoiceId,
    required this.invoiceNo,
    required this.amount,
  });

  factory SalesPaymentsListResponsePaymentsItemAllocationsItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return SalesPaymentsListResponsePaymentsItemAllocationsItem(
      allocationId: json["allocationId"] as String,
      invoiceId: json["invoiceId"] as String,
      invoiceNo: json["invoiceNo"] as String,
      amount: json["amount"] as String,
    );
  }

  final String allocationId;

  final String invoiceId;

  final String invoiceNo;

  final String amount;

  static const _knownKeys = <String>{"allocationId", "invoiceId", "invoiceNo", "amount"};

  Map<String, Object?> toJson() => {
    "allocationId": this.allocationId,
    "invoiceId": this.invoiceId,
    "invoiceNo": this.invoiceNo,
    "amount": this.amount,
  };
}
