class RunCompleteRequest {
  const RunCompleteRequest({this.businessDate, this.expectedVersion});

  factory RunCompleteRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return RunCompleteRequest(
      businessDate: json.containsKey("businessDate") ? json["businessDate"] as String : null,
      expectedVersion: json.containsKey("expectedVersion")
          ? _readJsonInteger(json["expectedVersion"])
          : null,
    );
  }

  final String? businessDate;

  final int? expectedVersion;

  static const _knownKeys = <String>{"businessDate", "expectedVersion"};

  Map<String, Object?> toJson() => {
    if (this.businessDate != null) "businessDate": this.businessDate,
    if (this.expectedVersion != null) "expectedVersion": this.expectedVersion,
  };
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
