enum TransfersControllerListSortValue {
  transferDateDesc("transferDate_desc"),
  transferDateAsc("transferDate_asc"),
  amountDesc("amount_desc"),
  amountAsc("amount_asc");

  const TransfersControllerListSortValue(this.value);
  final String value;
}

sealed class TransfersControllerListSort {
  const TransfersControllerListSort();
  static const transferDateDesc = TransfersControllerListSortKnown(
    TransfersControllerListSortValue.transferDateDesc,
  );
  static const transferDateAsc = TransfersControllerListSortKnown(
    TransfersControllerListSortValue.transferDateAsc,
  );
  static const amountDesc = TransfersControllerListSortKnown(
    TransfersControllerListSortValue.amountDesc,
  );
  static const amountAsc = TransfersControllerListSortKnown(
    TransfersControllerListSortValue.amountAsc,
  );
  factory TransfersControllerListSort.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "TransfersControllerListSort");
    }
    for (final value in TransfersControllerListSortValue.values) {
      if (value.value == json) return TransfersControllerListSortKnown(value);
    }
    return TransfersControllerListSortUnknown(json);
  }
  String toJson();
}

final class TransfersControllerListSortKnown extends TransfersControllerListSort {
  const TransfersControllerListSortKnown(this.value);
  final TransfersControllerListSortValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is TransfersControllerListSortKnown && other.value == value;
  @override
  int get hashCode => Object.hash(TransfersControllerListSortKnown, value);
}

final class TransfersControllerListSortUnknown extends TransfersControllerListSort {
  const TransfersControllerListSortUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is TransfersControllerListSortUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(TransfersControllerListSortUnknown, rawValue);
}
