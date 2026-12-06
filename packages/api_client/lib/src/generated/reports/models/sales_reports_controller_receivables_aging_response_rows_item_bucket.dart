enum SalesReportsControllerReceivablesAgingResponseRowsItemBucketValue {
  notDue("NOT_DUE"),
  due130("DUE_1_30"),
  due3160("DUE_31_60"),
  due6190("DUE_61_90"),
  due90Plus("DUE_90_PLUS");

  const SalesReportsControllerReceivablesAgingResponseRowsItemBucketValue(this.value);
  final String value;
}

sealed class SalesReportsControllerReceivablesAgingResponseRowsItemBucket {
  const SalesReportsControllerReceivablesAgingResponseRowsItemBucket();
  static const notDue = SalesReportsControllerReceivablesAgingResponseRowsItemBucketKnown(
    SalesReportsControllerReceivablesAgingResponseRowsItemBucketValue.notDue,
  );
  static const due130 = SalesReportsControllerReceivablesAgingResponseRowsItemBucketKnown(
    SalesReportsControllerReceivablesAgingResponseRowsItemBucketValue.due130,
  );
  static const due3160 = SalesReportsControllerReceivablesAgingResponseRowsItemBucketKnown(
    SalesReportsControllerReceivablesAgingResponseRowsItemBucketValue.due3160,
  );
  static const due6190 = SalesReportsControllerReceivablesAgingResponseRowsItemBucketKnown(
    SalesReportsControllerReceivablesAgingResponseRowsItemBucketValue.due6190,
  );
  static const due90Plus = SalesReportsControllerReceivablesAgingResponseRowsItemBucketKnown(
    SalesReportsControllerReceivablesAgingResponseRowsItemBucketValue.due90Plus,
  );
  factory SalesReportsControllerReceivablesAgingResponseRowsItemBucket.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(
        json,
        "SalesReportsControllerReceivablesAgingResponseRowsItemBucket",
      );
    }
    for (final value in SalesReportsControllerReceivablesAgingResponseRowsItemBucketValue.values) {
      if (value.value == json)
        return SalesReportsControllerReceivablesAgingResponseRowsItemBucketKnown(value);
    }
    return SalesReportsControllerReceivablesAgingResponseRowsItemBucketUnknown(json);
  }
  String toJson();
}

final class SalesReportsControllerReceivablesAgingResponseRowsItemBucketKnown
    extends SalesReportsControllerReceivablesAgingResponseRowsItemBucket {
  const SalesReportsControllerReceivablesAgingResponseRowsItemBucketKnown(this.value);
  final SalesReportsControllerReceivablesAgingResponseRowsItemBucketValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is SalesReportsControllerReceivablesAgingResponseRowsItemBucketKnown &&
      other.value == value;
  @override
  int get hashCode =>
      Object.hash(SalesReportsControllerReceivablesAgingResponseRowsItemBucketKnown, value);
}

final class SalesReportsControllerReceivablesAgingResponseRowsItemBucketUnknown
    extends SalesReportsControllerReceivablesAgingResponseRowsItemBucket {
  const SalesReportsControllerReceivablesAgingResponseRowsItemBucketUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is SalesReportsControllerReceivablesAgingResponseRowsItemBucketUnknown &&
      other.rawValue == rawValue;
  @override
  int get hashCode =>
      Object.hash(SalesReportsControllerReceivablesAgingResponseRowsItemBucketUnknown, rawValue);
}
