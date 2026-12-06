enum RunCreateResponseRunInventoryStatusValue {
  notRequired("NOT_REQUIRED"),
  pending("PENDING"),
  applied("APPLIED"),
  failed("FAILED");

  const RunCreateResponseRunInventoryStatusValue(this.value);
  final String value;
}

sealed class RunCreateResponseRunInventoryStatus {
  const RunCreateResponseRunInventoryStatus();
  static const notRequired = RunCreateResponseRunInventoryStatusKnown(
    RunCreateResponseRunInventoryStatusValue.notRequired,
  );
  static const pending = RunCreateResponseRunInventoryStatusKnown(
    RunCreateResponseRunInventoryStatusValue.pending,
  );
  static const applied = RunCreateResponseRunInventoryStatusKnown(
    RunCreateResponseRunInventoryStatusValue.applied,
  );
  static const failed = RunCreateResponseRunInventoryStatusKnown(
    RunCreateResponseRunInventoryStatusValue.failed,
  );
  factory RunCreateResponseRunInventoryStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "RunCreateResponseRunInventoryStatus");
    }
    for (final value in RunCreateResponseRunInventoryStatusValue.values) {
      if (value.value == json) return RunCreateResponseRunInventoryStatusKnown(value);
    }
    return RunCreateResponseRunInventoryStatusUnknown(json);
  }
  String toJson();
}

final class RunCreateResponseRunInventoryStatusKnown extends RunCreateResponseRunInventoryStatus {
  const RunCreateResponseRunInventoryStatusKnown(this.value);
  final RunCreateResponseRunInventoryStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is RunCreateResponseRunInventoryStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(RunCreateResponseRunInventoryStatusKnown, value);
}

final class RunCreateResponseRunInventoryStatusUnknown extends RunCreateResponseRunInventoryStatus {
  const RunCreateResponseRunInventoryStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is RunCreateResponseRunInventoryStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(RunCreateResponseRunInventoryStatusUnknown, rawValue);
}
