enum FinanceExpensesListResponseExpensesItemStatusValue {
  confirmed("CONFIRMED"),
  voided("VOIDED");

  const FinanceExpensesListResponseExpensesItemStatusValue(this.value);
  final String value;
}

sealed class FinanceExpensesListResponseExpensesItemStatus {
  const FinanceExpensesListResponseExpensesItemStatus();
  static const confirmed = FinanceExpensesListResponseExpensesItemStatusKnown(
    FinanceExpensesListResponseExpensesItemStatusValue.confirmed,
  );
  static const voided = FinanceExpensesListResponseExpensesItemStatusKnown(
    FinanceExpensesListResponseExpensesItemStatusValue.voided,
  );
  factory FinanceExpensesListResponseExpensesItemStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "FinanceExpensesListResponseExpensesItemStatus");
    }
    for (final value in FinanceExpensesListResponseExpensesItemStatusValue.values) {
      if (value.value == json) return FinanceExpensesListResponseExpensesItemStatusKnown(value);
    }
    return FinanceExpensesListResponseExpensesItemStatusUnknown(json);
  }
  String toJson();
}

final class FinanceExpensesListResponseExpensesItemStatusKnown
    extends FinanceExpensesListResponseExpensesItemStatus {
  const FinanceExpensesListResponseExpensesItemStatusKnown(this.value);
  final FinanceExpensesListResponseExpensesItemStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is FinanceExpensesListResponseExpensesItemStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(FinanceExpensesListResponseExpensesItemStatusKnown, value);
}

final class FinanceExpensesListResponseExpensesItemStatusUnknown
    extends FinanceExpensesListResponseExpensesItemStatus {
  const FinanceExpensesListResponseExpensesItemStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is FinanceExpensesListResponseExpensesItemStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(FinanceExpensesListResponseExpensesItemStatusUnknown, rawValue);
}
