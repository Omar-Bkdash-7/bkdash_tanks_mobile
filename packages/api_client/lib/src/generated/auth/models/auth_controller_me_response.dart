import 'auth_controller_me_response_role.dart';

class AuthControllerMeResponse {
  const AuthControllerMeResponse({
    required this.sub,
    required this.role,
    required this.permissions,
    required this.sid,
    this.additionalProperties = const {},
  });

  factory AuthControllerMeResponse.fromJson(Map<String, Object?> json) => AuthControllerMeResponse(
    sub: json["sub"] as String,
    role: AuthControllerMeResponseRole.fromJson(json["role"]),
    permissions: (json["permissions"] as List<Object?>).map((item) => item as String).toList(),
    sid: json["sid"] as String,
    additionalProperties: {
      for (final entry in json.entries)
        if (!_knownKeys.contains(entry.key)) entry.key: entry.value,
    },
  );

  final String sub;

  final AuthControllerMeResponseRole role;

  final List<String> permissions;

  final String sid;

  static const _knownKeys = <String>{"sub", "role", "permissions", "sid"};

  final Map<String, Object?> additionalProperties;

  Map<String, Object?> toJson() => {
    for (final entry in additionalProperties.entries)
      if (!_knownKeys.contains(entry.key)) entry.key: entry.value,
    "sub": this.sub,
    "role": this.role.toJson(),
    "permissions": this.permissions.map((item) => item).toList(),
    "sid": this.sid,
  };
}
