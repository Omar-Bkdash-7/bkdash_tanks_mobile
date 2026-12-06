enum FinanceTransfersListResponseTransfersItemStatusValue {
  confirmed("CONFIRMED"),
  voided("VOIDED");

  const FinanceTransfersListResponseTransfersItemStatusValue(this.value);
  final String value;
}

sealed class FinanceTransfersListResponseTransfersItemStatus {
  const FinanceTransfersListResponseTransfersItemStatus();
  static const confirmed = FinanceTransfersListResponseTransfersItemStatusKnown(
    FinanceTransfersListResponseTransfersItemStatusValue.confirmed,
  );
  static const voided = FinanceTransfersListResponseTransfersItemStatusKnown(
    FinanceTransfersListResponseTransfersItemStatusValue.voided,
  );
  factory FinanceTransfersListResponseTransfersItemStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "FinanceTransfersListResponseTransfersItemStatus");
    }
    for (final value in FinanceTransfersListResponseTransfersItemStatusValue.values) {
      if (value.value == json) return FinanceTransfersListResponseTransfersItemStatusKnown(value);
    }
    return FinanceTransfersListResponseTransfersItemStatusUnknown(json);
  }
  String toJson();
}

final class FinanceTransfersListResponseTransfersItemStatusKnown
    extends FinanceTransfersListResponseTransfersItemStatus {
  const FinanceTransfersListResponseTransfersItemStatusKnown(this.value);
  final FinanceTransfersListResponseTransfersItemStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is FinanceTransfersListResponseTransfersItemStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(FinanceTransfersListResponseTransfersItemStatusKnown, value);
}

final class FinanceTransfersListResponseTransfersItemStatusUnknown
    extends FinanceTransfersListResponseTransfersItemStatus {
  const FinanceTransfersListResponseTransfersItemStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is FinanceTransfersListResponseTransfersItemStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(FinanceTransfersListResponseTransfersItemStatusUnknown, rawValue);
}
