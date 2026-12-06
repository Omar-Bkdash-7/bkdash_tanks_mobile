class UsersControllerSetPermissionsRequest {
  const UsersControllerSetPermissionsRequest({
    /// FULL replacement; an empty array revokes everything
    required this.permissions,
  });

  factory UsersControllerSetPermissionsRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return UsersControllerSetPermissionsRequest(
      permissions: (json["permissions"] as List<Object?>).map((item) => item as String).toList(),
    );
  }

  /// FULL replacement; an empty array revokes everything
  final List<String> permissions;

  static const _knownKeys = <String>{"permissions"};

  Map<String, Object?> toJson() => {"permissions": this.permissions.map((item) => item).toList()};
}
