import 'users_controller_set_status_response_status.dart';

class UsersControllerSetStatusResponse {
  const UsersControllerSetStatusResponse({
    required this.userId,
    required this.status,
    this.additionalProperties = const {},
  });

  factory UsersControllerSetStatusResponse.fromJson(Map<String, Object?> json) =>
      UsersControllerSetStatusResponse(
        userId: json["userId"] as String,
        status: UsersControllerSetStatusResponseStatus.fromJson(json["status"]),
        additionalProperties: {
          for (final entry in json.entries)
            if (!_knownKeys.contains(entry.key)) entry.key: entry.value,
        },
      );

  final String userId;

  final UsersControllerSetStatusResponseStatus status;

  static const _knownKeys = <String>{"userId", "status"};

  final Map<String, Object?> additionalProperties;

  Map<String, Object?> toJson() => {
    for (final entry in additionalProperties.entries)
      if (!_knownKeys.contains(entry.key)) entry.key: entry.value,
    "userId": this.userId,
    "status": this.status.toJson(),
  };
}
