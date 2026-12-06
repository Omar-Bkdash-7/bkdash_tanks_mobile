enum RunCreateResponseRunStatusValue {
  planned("PLANNED"),
  inProgress("IN_PROGRESS"),
  completed("COMPLETED"),
  cancelled("CANCELLED"),
  reversed("REVERSED");

  const RunCreateResponseRunStatusValue(this.value);
  final String value;
}

sealed class RunCreateResponseRunStatus {
  const RunCreateResponseRunStatus();
  static const planned = RunCreateResponseRunStatusKnown(RunCreateResponseRunStatusValue.planned);
  static const inProgress = RunCreateResponseRunStatusKnown(
    RunCreateResponseRunStatusValue.inProgress,
  );
  static const completed = RunCreateResponseRunStatusKnown(
    RunCreateResponseRunStatusValue.completed,
  );
  static const cancelled = RunCreateResponseRunStatusKnown(
    RunCreateResponseRunStatusValue.cancelled,
  );
  static const reversed = RunCreateResponseRunStatusKnown(RunCreateResponseRunStatusValue.reversed);
  factory RunCreateResponseRunStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "RunCreateResponseRunStatus");
    }
    for (final value in RunCreateResponseRunStatusValue.values) {
      if (value.value == json) return RunCreateResponseRunStatusKnown(value);
    }
    return RunCreateResponseRunStatusUnknown(json);
  }
  String toJson();
}

final class RunCreateResponseRunStatusKnown extends RunCreateResponseRunStatus {
  const RunCreateResponseRunStatusKnown(this.value);
  final RunCreateResponseRunStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is RunCreateResponseRunStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(RunCreateResponseRunStatusKnown, value);
}

final class RunCreateResponseRunStatusUnknown extends RunCreateResponseRunStatus {
  const RunCreateResponseRunStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is RunCreateResponseRunStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(RunCreateResponseRunStatusUnknown, rawValue);
}
