class AuthControllerLogout400 {
  const AuthControllerLogout400({
    required this.code,
    required this.message,
    this.details,
    required this.correlationId,
    this.additionalProperties = const {},
  });

  factory AuthControllerLogout400.fromJson(Map<String, Object?> json) => AuthControllerLogout400(
    code: json["code"] as String,
    message: json["message"] as String,
    details: json.containsKey("details")
        ? (json["details"] as Map<String, Object?>).map((key, item) => MapEntry(key, item))
        : null,
    correlationId: json["correlationId"] as String,
    additionalProperties: {
      for (final entry in json.entries)
        if (!_knownKeys.contains(entry.key)) entry.key: entry.value,
    },
  );

  final String code;

  final String message;

  final Map<String, Object?>? details;

  final String correlationId;

  static const _knownKeys = <String>{"code", "message", "details", "correlationId"};

  final Map<String, Object?> additionalProperties;

  Map<String, Object?> toJson() => {
    for (final entry in additionalProperties.entries)
      if (!_knownKeys.contains(entry.key)) entry.key: entry.value,
    "code": this.code,
    "message": this.message,
    if (this.details != null) "details": this.details?.map((key, item) => MapEntry(key, item)),
    "correlationId": this.correlationId,
  };
}
