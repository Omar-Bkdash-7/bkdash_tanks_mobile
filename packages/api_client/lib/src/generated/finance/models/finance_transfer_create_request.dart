class FinanceTransferCreateRequest {
  const FinanceTransferCreateRequest({
    required this.fromAccountId,
    required this.toAccountId,
    required this.fromAmount,
    this.fxRate,
    required this.transferDate,
    this.note,
  });

  factory FinanceTransferCreateRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return FinanceTransferCreateRequest(
      fromAccountId: json["fromAccountId"] as String,
      toAccountId: json["toAccountId"] as String,
      fromAmount: json["fromAmount"] as String,
      fxRate: json.containsKey("fxRate") ? json["fxRate"] as String : null,
      transferDate: json["transferDate"] as String,
      note: json.containsKey("note") ? json["note"] as String : null,
    );
  }

  final String fromAccountId;

  final String toAccountId;

  final String fromAmount;

  final String? fxRate;

  final String transferDate;

  final String? note;

  static const _knownKeys = <String>{
    "fromAccountId",
    "toAccountId",
    "fromAmount",
    "fxRate",
    "transferDate",
    "note",
  };

  Map<String, Object?> toJson() => {
    "fromAccountId": this.fromAccountId,
    "toAccountId": this.toAccountId,
    "fromAmount": this.fromAmount,
    if (this.fxRate != null) "fxRate": this.fxRate,
    "transferDate": this.transferDate,
    if (this.note != null) "note": this.note,
  };
}
