class FinanceExpenseReportRowsItem {
  const FinanceExpenseReportRowsItem({
    required this.code,
    required this.name,
    required this.categoryId,
    required this.amountBase,
  });

  factory FinanceExpenseReportRowsItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("categoryId")) {
      throw ArgumentError("Missing required property: categoryId");
    }
    return FinanceExpenseReportRowsItem(
      code: json["code"] as String,
      name: json["name"] as String,
      categoryId: json["categoryId"] as String?,
      amountBase: json["amountBase"] as String,
    );
  }

  final String code;

  final String name;

  final String? categoryId;

  final String amountBase;

  static const _knownKeys = <String>{"code", "name", "categoryId", "amountBase"};

  Map<String, Object?> toJson() => {
    "code": this.code,
    "name": this.name,
    "categoryId": this.categoryId,
    "amountBase": this.amountBase,
  };
}
