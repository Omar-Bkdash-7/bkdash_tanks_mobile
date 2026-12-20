enum ExpensesControllerListSortValue {
  expenseDateDesc("expenseDate_desc"),
  expenseDateAsc("expenseDate_asc"),
  amountDesc("amount_desc"),
  amountAsc("amount_asc");

  const ExpensesControllerListSortValue(this.value);
  final String value;
}

sealed class ExpensesControllerListSort {
  const ExpensesControllerListSort();
  static const expenseDateDesc = ExpensesControllerListSortKnown(
    ExpensesControllerListSortValue.expenseDateDesc,
  );
  static const expenseDateAsc = ExpensesControllerListSortKnown(
    ExpensesControllerListSortValue.expenseDateAsc,
  );
  static const amountDesc = ExpensesControllerListSortKnown(
    ExpensesControllerListSortValue.amountDesc,
  );
  static const amountAsc = ExpensesControllerListSortKnown(
    ExpensesControllerListSortValue.amountAsc,
  );
  factory ExpensesControllerListSort.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "ExpensesControllerListSort");
    }
    for (final value in ExpensesControllerListSortValue.values) {
      if (value.value == json) return ExpensesControllerListSortKnown(value);
    }
    return ExpensesControllerListSortUnknown(json);
  }
  String toJson();
}

final class ExpensesControllerListSortKnown extends ExpensesControllerListSort {
  const ExpensesControllerListSortKnown(this.value);
  final ExpensesControllerListSortValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is ExpensesControllerListSortKnown && other.value == value;
  @override
  int get hashCode => Object.hash(ExpensesControllerListSortKnown, value);
}

final class ExpensesControllerListSortUnknown extends ExpensesControllerListSort {
  const ExpensesControllerListSortUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is ExpensesControllerListSortUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(ExpensesControllerListSortUnknown, rawValue);
}
