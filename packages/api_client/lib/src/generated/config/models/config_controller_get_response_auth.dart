class ConfigControllerGetResponseAuth {
  const ConfigControllerGetResponseAuth({
    required this.accessTokenTtlSeconds,
    this.otpResendIntervalSeconds,
  });

  factory ConfigControllerGetResponseAuth.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return ConfigControllerGetResponseAuth(
      accessTokenTtlSeconds: _readJsonInteger(json["accessTokenTtlSeconds"]),
      otpResendIntervalSeconds: json.containsKey("otpResendIntervalSeconds")
          ? _readJsonInteger(json["otpResendIntervalSeconds"])
          : null,
    );
  }

  final int accessTokenTtlSeconds;

  final int? otpResendIntervalSeconds;

  static const _knownKeys = <String>{"accessTokenTtlSeconds", "otpResendIntervalSeconds"};

  Map<String, Object?> toJson() => {
    "accessTokenTtlSeconds": this.accessTokenTtlSeconds,
    if (this.otpResendIntervalSeconds != null)
      "otpResendIntervalSeconds": this.otpResendIntervalSeconds,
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
