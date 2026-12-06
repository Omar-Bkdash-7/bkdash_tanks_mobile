class InvoicesControllerConfirmRequest {
  const InvoicesControllerConfirmRequest({this.overrideCredit, this.expectedVersion});

  factory InvoicesControllerConfirmRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return InvoicesControllerConfirmRequest(
      overrideCredit: json.containsKey("overrideCredit") ? json["overrideCredit"] as bool : null,
      expectedVersion: json.containsKey("expectedVersion")
          ? _readJsonInteger(json["expectedVersion"])
          : null,
    );
  }

  final bool? overrideCredit;

  final int? expectedVersion;

  static const _knownKeys = <String>{"overrideCredit", "expectedVersion"};

  Map<String, Object?> toJson() => {
    if (this.overrideCredit != null) "overrideCredit": this.overrideCredit,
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
