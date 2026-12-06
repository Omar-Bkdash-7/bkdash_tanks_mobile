enum RunsListResponseRunsItemInventoryStatusValue {
  notRequired("NOT_REQUIRED"),
  pending("PENDING"),
  applied("APPLIED"),
  failed("FAILED");

  const RunsListResponseRunsItemInventoryStatusValue(this.value);
  final String value;
}

sealed class RunsListResponseRunsItemInventoryStatus {
  const RunsListResponseRunsItemInventoryStatus();
  static const notRequired = RunsListResponseRunsItemInventoryStatusKnown(
    RunsListResponseRunsItemInventoryStatusValue.notRequired,
  );
  static const pending = RunsListResponseRunsItemInventoryStatusKnown(
    RunsListResponseRunsItemInventoryStatusValue.pending,
  );
  static const applied = RunsListResponseRunsItemInventoryStatusKnown(
    RunsListResponseRunsItemInventoryStatusValue.applied,
  );
  static const failed = RunsListResponseRunsItemInventoryStatusKnown(
    RunsListResponseRunsItemInventoryStatusValue.failed,
  );
  factory RunsListResponseRunsItemInventoryStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "RunsListResponseRunsItemInventoryStatus");
    }
    for (final value in RunsListResponseRunsItemInventoryStatusValue.values) {
      if (value.value == json) return RunsListResponseRunsItemInventoryStatusKnown(value);
    }
    return RunsListResponseRunsItemInventoryStatusUnknown(json);
  }
  String toJson();
}

final class RunsListResponseRunsItemInventoryStatusKnown
    extends RunsListResponseRunsItemInventoryStatus {
  const RunsListResponseRunsItemInventoryStatusKnown(this.value);
  final RunsListResponseRunsItemInventoryStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is RunsListResponseRunsItemInventoryStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(RunsListResponseRunsItemInventoryStatusKnown, value);
}

final class RunsListResponseRunsItemInventoryStatusUnknown
    extends RunsListResponseRunsItemInventoryStatus {
  const RunsListResponseRunsItemInventoryStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is RunsListResponseRunsItemInventoryStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(RunsListResponseRunsItemInventoryStatusUnknown, rawValue);
}
