enum FinanceExpenseCreateResponseExpenseStatusValue {
  confirmed("CONFIRMED"),
  voided("VOIDED");

  const FinanceExpenseCreateResponseExpenseStatusValue(this.value);
  final String value;
}

sealed class FinanceExpenseCreateResponseExpenseStatus {
  const FinanceExpenseCreateResponseExpenseStatus();
  static const confirmed = FinanceExpenseCreateResponseExpenseStatusKnown(
    FinanceExpenseCreateResponseExpenseStatusValue.confirmed,
  );
  static const voided = FinanceExpenseCreateResponseExpenseStatusKnown(
    FinanceExpenseCreateResponseExpenseStatusValue.voided,
  );
  factory FinanceExpenseCreateResponseExpenseStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "FinanceExpenseCreateResponseExpenseStatus");
    }
    for (final value in FinanceExpenseCreateResponseExpenseStatusValue.values) {
      if (value.value == json) return FinanceExpenseCreateResponseExpenseStatusKnown(value);
    }
    return FinanceExpenseCreateResponseExpenseStatusUnknown(json);
  }
  String toJson();
}

final class FinanceExpenseCreateResponseExpenseStatusKnown
    extends FinanceExpenseCreateResponseExpenseStatus {
  const FinanceExpenseCreateResponseExpenseStatusKnown(this.value);
  final FinanceExpenseCreateResponseExpenseStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is FinanceExpenseCreateResponseExpenseStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(FinanceExpenseCreateResponseExpenseStatusKnown, value);
}

final class FinanceExpenseCreateResponseExpenseStatusUnknown
    extends FinanceExpenseCreateResponseExpenseStatus {
  const FinanceExpenseCreateResponseExpenseStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is FinanceExpenseCreateResponseExpenseStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(FinanceExpenseCreateResponseExpenseStatusUnknown, rawValue);
}
