import 'users_controller_list_response_users_item_locale.dart';
import 'users_controller_list_response_users_item_role.dart';
import 'users_controller_list_response_users_item_status.dart';

class UsersControllerListResponseUsersItem {
  const UsersControllerListResponseUsersItem({
    required this.id,
    required this.email,
    required this.phone,
    required this.fullName,
    required this.role,
    required this.status,
    required this.locale,
    required this.permissions,
    this.additionalProperties = const {},
  });

  factory UsersControllerListResponseUsersItem.fromJson(Map<String, Object?> json) =>
      UsersControllerListResponseUsersItem(
        id: json["id"] as String,
        email: json["email"] as String,
        phone: json["phone"] as String,
        fullName: json["fullName"] as String,
        role: UsersControllerListResponseUsersItemRole.fromJson(json["role"]),
        status: UsersControllerListResponseUsersItemStatus.fromJson(json["status"]),
        locale: UsersControllerListResponseUsersItemLocale.fromJson(json["locale"]),
        permissions: (json["permissions"] as List<Object?>).map((item) => item as String).toList(),
        additionalProperties: {
          for (final entry in json.entries)
            if (!_knownKeys.contains(entry.key)) entry.key: entry.value,
        },
      );

  final String id;

  final String email;

  final String phone;

  final String fullName;

  final UsersControllerListResponseUsersItemRole role;

  final UsersControllerListResponseUsersItemStatus status;

  final UsersControllerListResponseUsersItemLocale locale;

  final List<String> permissions;

  static const _knownKeys = <String>{
    "id",
    "email",
    "phone",
    "fullName",
    "role",
    "status",
    "locale",
    "permissions",
  };

  final Map<String, Object?> additionalProperties;

  Map<String, Object?> toJson() => {
    for (final entry in additionalProperties.entries)
      if (!_knownKeys.contains(entry.key)) entry.key: entry.value,
    "id": this.id,
    "email": this.email,
    "phone": this.phone,
    "fullName": this.fullName,
    "role": this.role.toJson(),
    "status": this.status.toJson(),
    "locale": this.locale.toJson(),
    "permissions": this.permissions.map((item) => item).toList(),
  };
}
