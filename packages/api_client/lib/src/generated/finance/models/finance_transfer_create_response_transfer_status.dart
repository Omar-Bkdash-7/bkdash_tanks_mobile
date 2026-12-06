enum FinanceTransferCreateResponseTransferStatusValue {
  confirmed("CONFIRMED"),
  voided("VOIDED");

  const FinanceTransferCreateResponseTransferStatusValue(this.value);
  final String value;
}

sealed class FinanceTransferCreateResponseTransferStatus {
  const FinanceTransferCreateResponseTransferStatus();
  static const confirmed = FinanceTransferCreateResponseTransferStatusKnown(
    FinanceTransferCreateResponseTransferStatusValue.confirmed,
  );
  static const voided = FinanceTransferCreateResponseTransferStatusKnown(
    FinanceTransferCreateResponseTransferStatusValue.voided,
  );
  factory FinanceTransferCreateResponseTransferStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "FinanceTransferCreateResponseTransferStatus");
    }
    for (final value in FinanceTransferCreateResponseTransferStatusValue.values) {
      if (value.value == json) return FinanceTransferCreateResponseTransferStatusKnown(value);
    }
    return FinanceTransferCreateResponseTransferStatusUnknown(json);
  }
  String toJson();
}

final class FinanceTransferCreateResponseTransferStatusKnown
    extends FinanceTransferCreateResponseTransferStatus {
  const FinanceTransferCreateResponseTransferStatusKnown(this.value);
  final FinanceTransferCreateResponseTransferStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is FinanceTransferCreateResponseTransferStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(FinanceTransferCreateResponseTransferStatusKnown, value);
}

final class FinanceTransferCreateResponseTransferStatusUnknown
    extends FinanceTransferCreateResponseTransferStatus {
  const FinanceTransferCreateResponseTransferStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is FinanceTransferCreateResponseTransferStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(FinanceTransferCreateResponseTransferStatusUnknown, rawValue);
}
