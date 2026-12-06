enum RunsListResponseRunsItemStatusValue {
  planned("PLANNED"),
  inProgress("IN_PROGRESS"),
  completed("COMPLETED"),
  cancelled("CANCELLED"),
  reversed("REVERSED");

  const RunsListResponseRunsItemStatusValue(this.value);
  final String value;
}

sealed class RunsListResponseRunsItemStatus {
  const RunsListResponseRunsItemStatus();
  static const planned = RunsListResponseRunsItemStatusKnown(
    RunsListResponseRunsItemStatusValue.planned,
  );
  static const inProgress = RunsListResponseRunsItemStatusKnown(
    RunsListResponseRunsItemStatusValue.inProgress,
  );
  static const completed = RunsListResponseRunsItemStatusKnown(
    RunsListResponseRunsItemStatusValue.completed,
  );
  static const cancelled = RunsListResponseRunsItemStatusKnown(
    RunsListResponseRunsItemStatusValue.cancelled,
  );
  static const reversed = RunsListResponseRunsItemStatusKnown(
    RunsListResponseRunsItemStatusValue.reversed,
  );
  factory RunsListResponseRunsItemStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "RunsListResponseRunsItemStatus");
    }
    for (final value in RunsListResponseRunsItemStatusValue.values) {
      if (value.value == json) return RunsListResponseRunsItemStatusKnown(value);
    }
    return RunsListResponseRunsItemStatusUnknown(json);
  }
  String toJson();
}

final class RunsListResponseRunsItemStatusKnown extends RunsListResponseRunsItemStatus {
  const RunsListResponseRunsItemStatusKnown(this.value);
  final RunsListResponseRunsItemStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is RunsListResponseRunsItemStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(RunsListResponseRunsItemStatusKnown, value);
}

final class RunsListResponseRunsItemStatusUnknown extends RunsListResponseRunsItemStatus {
  const RunsListResponseRunsItemStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is RunsListResponseRunsItemStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(RunsListResponseRunsItemStatusUnknown, rawValue);
}
