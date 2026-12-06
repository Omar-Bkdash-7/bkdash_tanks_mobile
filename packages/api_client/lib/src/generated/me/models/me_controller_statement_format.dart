enum MeControllerStatementFormatValue {
  json("JSON"),
  csv("CSV");

  const MeControllerStatementFormatValue(this.value);
  final String value;
}

sealed class MeControllerStatementFormat {
  const MeControllerStatementFormat();
  static const json = MeControllerStatementFormatKnown(MeControllerStatementFormatValue.json);
  static const csv = MeControllerStatementFormatKnown(MeControllerStatementFormatValue.csv);
  factory MeControllerStatementFormat.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "MeControllerStatementFormat");
    }
    for (final value in MeControllerStatementFormatValue.values) {
      if (value.value == json) return MeControllerStatementFormatKnown(value);
    }
    return MeControllerStatementFormatUnknown(json);
  }
  String toJson();
}

final class MeControllerStatementFormatKnown extends MeControllerStatementFormat {
  const MeControllerStatementFormatKnown(this.value);
  final MeControllerStatementFormatValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is MeControllerStatementFormatKnown && other.value == value;
  @override
  int get hashCode => Object.hash(MeControllerStatementFormatKnown, value);
}

final class MeControllerStatementFormatUnknown extends MeControllerStatementFormat {
  const MeControllerStatementFormatUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is MeControllerStatementFormatUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(MeControllerStatementFormatUnknown, rawValue);
}
