class ErrorEnvelope {
  const ErrorEnvelope({
    /// The stable machine key to branch on. See docs/openapi/error-codes.json.
    required this.code,

    /// English human-readable text, for logs and support.
    required this.message,

    /// Optional, code-specific. For a validation failure: one entry per field, { path (dotted), code, message } — `code` is a catalogued field code.
    this.details,

    /// Ties the response to the server logs; quote it in a bug report.
    required this.correlationId,
    this.additionalProperties = const {},
  });

  factory ErrorEnvelope.fromJson(Map<String, Object?> json) => ErrorEnvelope(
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

  /// The stable machine key to branch on. See docs/openapi/error-codes.json.
  final String code;

  /// English human-readable text, for logs and support.
  final String message;

  /// Optional, code-specific. For a validation failure: one entry per field, { path (dotted), code, message } — `code` is a catalogued field code.
  final Map<String, Object?>? details;

  /// Ties the response to the server logs; quote it in a bug report.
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
