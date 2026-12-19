import 'package:bkdash_core/bkdash_core.dart';

/// The account roles the users route answers (S9.1).
enum AdminUserRole {
  admin('ADMIN', Role.admin),
  staff('STAFF', Role.staff),
  customer('CUSTOMER', Role.customer);

  const AdminUserRole(this.wireName, this.role);

  final String wireName;

  /// The app-wide role of this account.
  final Role role;

  static AdminUserRole parse(Object? value) {
    for (final role in AdminUserRole.values) {
      if (role.wireName == value) return role;
    }
    throw FormatException('unknown user role: $value');
  }
}

/// The account status of `GET /v1/users` and `PATCH /v1/users/:id/status`.
enum UserStatus {
  pending('PENDING'),
  active('ACTIVE'),
  suspended('SUSPENDED');

  const UserStatus(this.wireName);

  final String wireName;

  static UserStatus parse(Object? value) {
    for (final status in UserStatus.values) {
      if (status.wireName == value) return status;
    }
    throw FormatException('unknown user status: $value');
  }
}

/// One row of `GET /v1/users` (S9.1).
///
/// The list sends the EFFECTIVE permission set: the rows for a STAFF account,
/// empty for an ADMIN (implicit catalogue) and a CUSTOMER (none). `lastLoginAt`
/// is shown when the server includes it; the contract does not promise it.
final class AdminUser {
  const AdminUser({
    required this.id,
    required this.email,
    required this.phone,
    required this.fullName,
    required this.role,
    required this.status,
    required this.locale,
    required this.permissions,
    this.lastLoginAt,
  });

  factory AdminUser.fromJson(Map<String, Object?> json) {
    final Object? rows = json['permissions'];
    if (rows is! List<Object?>) {
      throw const FormatException('user.permissions must be a list');
    }
    return AdminUser(
      id: _string(json, 'id'),
      email: _string(json, 'email'),
      phone: _string(json, 'phone'),
      fullName: _string(json, 'fullName'),
      role: AdminUserRole.parse(json['role']),
      status: UserStatus.parse(json['status']),
      locale: _string(json, 'locale'),
      permissions: Permission.parseAll(rows.whereType<String>()),
      lastLoginAt: _optionalString(json['lastLoginAt']),
    );
  }

  final String id;
  final String email;
  final String phone;
  final String fullName;
  final AdminUserRole role;
  final UserStatus status;
  final String locale;

  /// The effective permission rows of a STAFF account.
  final Set<Permission> permissions;

  /// ISO-8601 instant when the server provides it.
  final String? lastLoginAt;
}

/// One page of users.
final class AdminUserPage {
  const AdminUserPage({
    required this.users,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory AdminUserPage.fromJson(Map<String, Object?> json) {
    final Object? rows = json['users'];
    if (rows is! List<Object?>) {
      throw const FormatException('users must be a list');
    }
    return AdminUserPage(
      users: <AdminUser>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            AdminUser.fromJson(row)
          else
            throw const FormatException('a user row must be an object'),
      ],
      total: _int(json, 'total'),
      limit: _int(json, 'limit'),
      offset: _int(json, 'offset'),
    );
  }

  final List<AdminUser> users;
  final int total;
  final int limit;
  final int offset;
}

/// The create staff user body of `POST /v1/users` (S9.1).
///
/// The contract requires a phone in E.164; `permissions` is sent for a STAFF
/// account only, because an ADMIN holds the whole catalogue implicitly.
final class AdminUserCreate {
  const AdminUserCreate({
    required this.email,
    required this.phone,
    required this.fullName,
    required this.role,
    required this.locale,
    this.permissions = const <Permission>{},
  });

  /// The contract's E.164 shape: a plus and 8..15 digits.
  static final RegExp phonePattern = RegExp(r'^\+[1-9]\d{7,14}$');

  final String email;
  final String phone;
  final String fullName;
  final AdminUserRole role;

  /// `ar` or `en`.
  final String locale;
  final Set<Permission> permissions;

  Map<String, Object?> toJson() => <String, Object?>{
    'email': email,
    'phone': phone,
    'fullName': fullName,
    'role': role.wireName,
    'locale': locale,
    if (role == AdminUserRole.staff) 'permissions': sortedPermissionNames(permissions),
  };
}

/// The wire order the saved permission list uses: the catalogue order.
List<String> sortedPermissionNames(Iterable<Permission> permissions) {
  final Set<Permission> selected = permissions.toSet();
  return <String>[
    for (final permission in Permission.values)
      if (selected.contains(permission)) permission.wireName,
  ];
}

String _string(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('user.$key must be a non-empty string, got $value');
}

String? _optionalString(Object? value) {
  if (value == null) return null;
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('user.lastLoginAt must be a string or null, got $value');
}

int _int(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is int) return value;
  throw FormatException('user.$key must be an integer, got $value');
}
