import 'users_controller_create_request_locale.dart';
import 'users_controller_create_request_role.dart';

class UsersControllerCreateRequest {
  const UsersControllerCreateRequest({
    required this.email,

    /// E.164
    required this.phone,
    required this.fullName,
    this.role = UsersControllerCreateRequestRole.staff,
    this.locale,

    /// STAFF only; ADMIN holds the whole catalog implicitly
    this.permissions,
  });

  factory UsersControllerCreateRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return UsersControllerCreateRequest(
      email: json["email"] as String,
      phone: json["phone"] as String,
      fullName: json["fullName"] as String,
      role: json.containsKey("role")
          ? UsersControllerCreateRequestRole.fromJson(json["role"])
          : UsersControllerCreateRequestRole.staff,
      locale: json.containsKey("locale")
          ? UsersControllerCreateRequestLocale.fromJson(json["locale"])
          : null,
      permissions: json.containsKey("permissions")
          ? (json["permissions"] as List<Object?>).map((item) => item as String).toList()
          : null,
    );
  }

  final String email;

  /// E.164
  final String phone;

  final String fullName;

  final UsersControllerCreateRequestRole role;

  final UsersControllerCreateRequestLocale? locale;

  /// STAFF only; ADMIN holds the whole catalog implicitly
  final List<String>? permissions;

  static const _knownKeys = <String>{"email", "phone", "fullName", "role", "locale", "permissions"};

  Map<String, Object?> toJson() => {
    "email": this.email,
    "phone": this.phone,
    "fullName": this.fullName,
    "role": this.role.toJson(),
    if (this.locale != null) "locale": this.locale?.toJson(),
    if (this.permissions != null) "permissions": this.permissions?.map((item) => item).toList(),
  };
}
