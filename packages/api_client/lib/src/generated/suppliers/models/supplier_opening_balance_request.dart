class SupplierOpeningBalanceRequest {
  const SupplierOpeningBalanceRequest({
    required this.currency,
    required this.amount,
    required this.businessDate,
    this.fxRate,
    this.note,
    this.allowNonEmpty,
  });

  factory SupplierOpeningBalanceRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return SupplierOpeningBalanceRequest(
      currency: json["currency"] as String,
      amount: json["amount"] as String,
      businessDate: json["businessDate"] as String,
      fxRate: json.containsKey("fxRate") ? json["fxRate"] as String : null,
      note: json.containsKey("note") ? json["note"] as String : null,
      allowNonEmpty: json.containsKey("allowNonEmpty") ? json["allowNonEmpty"] as bool : null,
    );
  }

  final String currency;

  final String amount;

  final String businessDate;

  final String? fxRate;

  final String? note;

  final bool? allowNonEmpty;

  static const _knownKeys = <String>{
    "currency",
    "amount",
    "businessDate",
    "fxRate",
    "note",
    "allowNonEmpty",
  };

  Map<String, Object?> toJson() => {
    "currency": this.currency,
    "amount": this.amount,
    "businessDate": this.businessDate,
    if (this.fxRate != null) "fxRate": this.fxRate,
    if (this.note != null) "note": this.note,
    if (this.allowNonEmpty != null) "allowNonEmpty": this.allowNonEmpty,
  };
}
