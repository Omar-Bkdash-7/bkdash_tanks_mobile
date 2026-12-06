class ConfigControllerGetResponsePagination {
  const ConfigControllerGetResponsePagination({required this.defaultLimit, required this.maxLimit});

  factory ConfigControllerGetResponsePagination.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return ConfigControllerGetResponsePagination(
      defaultLimit: _readJsonInteger(json["defaultLimit"]),
      maxLimit: _readJsonInteger(json["maxLimit"]),
    );
  }

  final int defaultLimit;

  final int maxLimit;

  static const _knownKeys = <String>{"defaultLimit", "maxLimit"};

  Map<String, Object?> toJson() => {"defaultLimit": this.defaultLimit, "maxLimit": this.maxLimit};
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
