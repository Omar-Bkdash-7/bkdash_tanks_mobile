class AuthControllerRegisterResponse {
  const AuthControllerRegisterResponse({
    required this.userId,
    this.additionalProperties = const {},
  });

  factory AuthControllerRegisterResponse.fromJson(Map<String, Object?> json) =>
      AuthControllerRegisterResponse(
        userId: json["userId"] as String,
        additionalProperties: {
          for (final entry in json.entries)
            if (!_knownKeys.contains(entry.key)) entry.key: entry.value,
        },
      );

  final String userId;

  static const _knownKeys = <String>{"userId"};

  final Map<String, Object?> additionalProperties;

  Map<String, Object?> toJson() => {
    for (final entry in additionalProperties.entries)
      if (!_knownKeys.contains(entry.key)) entry.key: entry.value,
    "userId": this.userId,
  };
}
