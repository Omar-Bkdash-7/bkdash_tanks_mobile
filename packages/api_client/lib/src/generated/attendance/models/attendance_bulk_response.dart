class AttendanceBulkResponse {
  const AttendanceBulkResponse({required this.recorded});

  factory AttendanceBulkResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return AttendanceBulkResponse(recorded: _readJsonInteger(json["recorded"]));
  }

  final int recorded;

  static const _knownKeys = <String>{"recorded"};

  Map<String, Object?> toJson() => {"recorded": this.recorded};
}

int _readJsonInteger(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is double && value.isFinite && value == value.toInt()) {
    return value.toInt();
  }
  throw FormatException('Expected a JSON integer.', value);
}
