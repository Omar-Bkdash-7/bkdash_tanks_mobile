enum SalesReportsControllerReceivablesAgingResponseBucketsItemBucketValue {
  notDue("NOT_DUE"),
  due130("DUE_1_30"),
  due3160("DUE_31_60"),
  due6190("DUE_61_90"),
  due90Plus("DUE_90_PLUS");

  const SalesReportsControllerReceivablesAgingResponseBucketsItemBucketValue(this.value);
  final String value;
}

sealed class SalesReportsControllerReceivablesAgingResponseBucketsItemBucket {
  const SalesReportsControllerReceivablesAgingResponseBucketsItemBucket();
  static const notDue = SalesReportsControllerReceivablesAgingResponseBucketsItemBucketKnown(
    SalesReportsControllerReceivablesAgingResponseBucketsItemBucketValue.notDue,
  );
  static const due130 = SalesReportsControllerReceivablesAgingResponseBucketsItemBucketKnown(
    SalesReportsControllerReceivablesAgingResponseBucketsItemBucketValue.due130,
  );
  static const due3160 = SalesReportsControllerReceivablesAgingResponseBucketsItemBucketKnown(
    SalesReportsControllerReceivablesAgingResponseBucketsItemBucketValue.due3160,
  );
  static const due6190 = SalesReportsControllerReceivablesAgingResponseBucketsItemBucketKnown(
    SalesReportsControllerReceivablesAgingResponseBucketsItemBucketValue.due6190,
  );
  static const due90Plus = SalesReportsControllerReceivablesAgingResponseBucketsItemBucketKnown(
    SalesReportsControllerReceivablesAgingResponseBucketsItemBucketValue.due90Plus,
  );
  factory SalesReportsControllerReceivablesAgingResponseBucketsItemBucket.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(
        json,
        "SalesReportsControllerReceivablesAgingResponseBucketsItemBucket",
      );
    }
    for (final value
        in SalesReportsControllerReceivablesAgingResponseBucketsItemBucketValue.values) {
      if (value.value == json)
        return SalesReportsControllerReceivablesAgingResponseBucketsItemBucketKnown(value);
    }
    return SalesReportsControllerReceivablesAgingResponseBucketsItemBucketUnknown(json);
  }
  String toJson();
}

final class SalesReportsControllerReceivablesAgingResponseBucketsItemBucketKnown
    extends SalesReportsControllerReceivablesAgingResponseBucketsItemBucket {
  const SalesReportsControllerReceivablesAgingResponseBucketsItemBucketKnown(this.value);
  final SalesReportsControllerReceivablesAgingResponseBucketsItemBucketValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is SalesReportsControllerReceivablesAgingResponseBucketsItemBucketKnown &&
      other.value == value;
  @override
  int get hashCode =>
      Object.hash(SalesReportsControllerReceivablesAgingResponseBucketsItemBucketKnown, value);
}

final class SalesReportsControllerReceivablesAgingResponseBucketsItemBucketUnknown
    extends SalesReportsControllerReceivablesAgingResponseBucketsItemBucket {
  const SalesReportsControllerReceivablesAgingResponseBucketsItemBucketUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is SalesReportsControllerReceivablesAgingResponseBucketsItemBucketUnknown &&
      other.rawValue == rawValue;
  @override
  int get hashCode =>
      Object.hash(SalesReportsControllerReceivablesAgingResponseBucketsItemBucketUnknown, rawValue);
}
