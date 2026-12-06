class UsersControllerSetPermissionsResponse {
  const UsersControllerSetPermissionsResponse({
    required this.userId,
    required this.permissions,
    this.additionalProperties = const {},
  });

  factory UsersControllerSetPermissionsResponse.fromJson(Map<String, Object?> json) =>
      UsersControllerSetPermissionsResponse(
        userId: json["userId"] as String,
        permissions: (json["permissions"] as List<Object?>).map((item) => item as String).toList(),
        additionalProperties: {
          for (final entry in json.entries)
            if (!_knownKeys.contains(entry.key)) entry.key: entry.value,
        },
      );

  final String userId;

  final List<String> permissions;

  static const _knownKeys = <String>{"userId", "permissions"};

  final Map<String, Object?> additionalProperties;

  Map<String, Object?> toJson() => {
    for (final entry in additionalProperties.entries)
      if (!_knownKeys.contains(entry.key)) entry.key: entry.value,
    "userId": this.userId,
    "permissions": this.permissions.map((item) => item).toList(),
  };
}
