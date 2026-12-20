enum StockControllerLedgerSortValue {
  occurredAtDesc("occurredAt_desc"),
  occurredAtAsc("occurredAt_asc");

  const StockControllerLedgerSortValue(this.value);
  final String value;
}

sealed class StockControllerLedgerSort {
  const StockControllerLedgerSort();
  static const occurredAtDesc = StockControllerLedgerSortKnown(
    StockControllerLedgerSortValue.occurredAtDesc,
  );
  static const occurredAtAsc = StockControllerLedgerSortKnown(
    StockControllerLedgerSortValue.occurredAtAsc,
  );
  factory StockControllerLedgerSort.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "StockControllerLedgerSort");
    }
    for (final value in StockControllerLedgerSortValue.values) {
      if (value.value == json) return StockControllerLedgerSortKnown(value);
    }
    return StockControllerLedgerSortUnknown(json);
  }
  String toJson();
}

final class StockControllerLedgerSortKnown extends StockControllerLedgerSort {
  const StockControllerLedgerSortKnown(this.value);
  final StockControllerLedgerSortValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) => other is StockControllerLedgerSortKnown && other.value == value;
  @override
  int get hashCode => Object.hash(StockControllerLedgerSortKnown, value);
}

final class StockControllerLedgerSortUnknown extends StockControllerLedgerSort {
  const StockControllerLedgerSortUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is StockControllerLedgerSortUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(StockControllerLedgerSortUnknown, rawValue);
}
