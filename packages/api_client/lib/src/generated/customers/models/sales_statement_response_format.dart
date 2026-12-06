enum SalesStatementResponseFormatValue {
  json("JSON"),
  csv("CSV");

  const SalesStatementResponseFormatValue(this.value);
  final String value;
}

sealed class SalesStatementResponseFormat {
  const SalesStatementResponseFormat();
  static const json = SalesStatementResponseFormatKnown(SalesStatementResponseFormatValue.json);
  static const csv = SalesStatementResponseFormatKnown(SalesStatementResponseFormatValue.csv);
  factory SalesStatementResponseFormat.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "SalesStatementResponseFormat");
    }
    for (final value in SalesStatementResponseFormatValue.values) {
      if (value.value == json) return SalesStatementResponseFormatKnown(value);
    }
    return SalesStatementResponseFormatUnknown(json);
  }
  String toJson();
}

final class SalesStatementResponseFormatKnown extends SalesStatementResponseFormat {
  const SalesStatementResponseFormatKnown(this.value);
  final SalesStatementResponseFormatValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is SalesStatementResponseFormatKnown && other.value == value;
  @override
  int get hashCode => Object.hash(SalesStatementResponseFormatKnown, value);
}

final class SalesStatementResponseFormatUnknown extends SalesStatementResponseFormat {
  const SalesStatementResponseFormatUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is SalesStatementResponseFormatUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(SalesStatementResponseFormatUnknown, rawValue);
}
