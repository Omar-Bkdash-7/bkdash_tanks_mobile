class InvoicesControllerCancelRequest {
  const InvoicesControllerCancelRequest({this.reason, this.expectedVersion});

  factory InvoicesControllerCancelRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return InvoicesControllerCancelRequest(
      reason: json.containsKey("reason") ? json["reason"] as String : null,
      expectedVersion: json.containsKey("expectedVersion")
          ? _readJsonInteger(json["expectedVersion"])
          : null,
    );
  }

  final String? reason;

  final int? expectedVersion;

  static const _knownKeys = <String>{"reason", "expectedVersion"};

  Map<String, Object?> toJson() => {
    if (this.reason != null) "reason": this.reason,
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
