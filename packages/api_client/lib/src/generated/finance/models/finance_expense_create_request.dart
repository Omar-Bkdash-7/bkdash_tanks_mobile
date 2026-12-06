class FinanceExpenseCreateRequest {
  const FinanceExpenseCreateRequest({
    required this.categoryId,
    required this.accountId,
    required this.description,
    this.payee,
    required this.amount,
    required this.currency,
    this.fxRate = "1",
    required this.expenseDate,
    this.reference,
    this.equipmentId,
  });

  factory FinanceExpenseCreateRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return FinanceExpenseCreateRequest(
      categoryId: json["categoryId"] as String,
      accountId: json["accountId"] as String,
      description: json["description"] as String,
      payee: json.containsKey("payee") ? json["payee"] as String : null,
      amount: json["amount"] as String,
      currency: json["currency"] as String,
      fxRate: json.containsKey("fxRate") ? json["fxRate"] as String : "1",
      expenseDate: json["expenseDate"] as String,
      reference: json.containsKey("reference") ? json["reference"] as String : null,
      equipmentId: json.containsKey("equipmentId") ? json["equipmentId"] as String : null,
    );
  }

  final String categoryId;

  final String accountId;

  final String description;

  final String? payee;

  final String amount;

  final String currency;

  final String fxRate;

  final String expenseDate;

  final String? reference;

  final String? equipmentId;

  static const _knownKeys = <String>{
    "categoryId",
    "accountId",
    "description",
    "payee",
    "amount",
    "currency",
    "fxRate",
    "expenseDate",
    "reference",
    "equipmentId",
  };

  Map<String, Object?> toJson() => {
    "categoryId": this.categoryId,
    "accountId": this.accountId,
    "description": this.description,
    if (this.payee != null) "payee": this.payee,
    "amount": this.amount,
    "currency": this.currency,
    "fxRate": this.fxRate,
    "expenseDate": this.expenseDate,
    if (this.reference != null) "reference": this.reference,
    if (this.equipmentId != null) "equipmentId": this.equipmentId,
  };
}
