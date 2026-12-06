import 'me_controller_me_response_user_role.dart';

class MeControllerMeResponseUser {
  const MeControllerMeResponseUser({
    required this.userId,
    required this.role,
    required this.permissions,
  });

  factory MeControllerMeResponseUser.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return MeControllerMeResponseUser(
      userId: json["userId"] as String,
      role: MeControllerMeResponseUserRole.fromJson(json["role"]),
      permissions: (json["permissions"] as List<Object?>).map((item) => item as String).toList(),
    );
  }

  final String userId;

  final MeControllerMeResponseUserRole role;

  final List<String> permissions;

  static const _knownKeys = <String>{"userId", "role", "permissions"};

  Map<String, Object?> toJson() => {
    "userId": this.userId,
    "role": this.role.toJson(),
    "permissions": this.permissions.map((item) => item).toList(),
  };
}
