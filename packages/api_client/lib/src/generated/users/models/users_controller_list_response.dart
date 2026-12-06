import 'users_controller_list_response_users_item.dart';

class UsersControllerListResponse {
  const UsersControllerListResponse({
    required this.users,
    required this.total,
    required this.limit,
    required this.offset,
    this.additionalProperties = const {},
  });

  factory UsersControllerListResponse.fromJson(Map<String, Object?> json) =>
      UsersControllerListResponse(
        users: (json["users"] as List<Object?>)
            .map(
              (item) => UsersControllerListResponseUsersItem.fromJson(item as Map<String, Object?>),
            )
            .toList(),
        total: _readJsonInteger(json["total"]),
        limit: _readJsonInteger(json["limit"]),
        offset: _readJsonInteger(json["offset"]),
        additionalProperties: {
          for (final entry in json.entries)
            if (!_knownKeys.contains(entry.key)) entry.key: entry.value,
        },
      );

  final List<UsersControllerListResponseUsersItem> users;

  final int total;

  final int limit;

  final int offset;

  static const _knownKeys = <String>{"users", "total", "limit", "offset"};

  final Map<String, Object?> additionalProperties;

  Map<String, Object?> toJson() => {
    for (final entry in additionalProperties.entries)
      if (!_knownKeys.contains(entry.key)) entry.key: entry.value,
    "users": this.users.map((item) => item.toJson()).toList(),
    "total": this.total,
    "limit": this.limit,
    "offset": this.offset,
  };
}

int _readJsonInteger(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is double && value.isFinite && value == value.toInt()) {
    return value.toInt();
  }
  throw FormatException('Expected a JSON integer.', value);
}
