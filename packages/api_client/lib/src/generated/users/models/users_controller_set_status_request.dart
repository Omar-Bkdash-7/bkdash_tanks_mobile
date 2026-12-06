import 'users_controller_set_status_request_status.dart';

class UsersControllerSetStatusRequest {
  const UsersControllerSetStatusRequest({required this.status});

  factory UsersControllerSetStatusRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return UsersControllerSetStatusRequest(
      status: UsersControllerSetStatusRequestStatus.fromJson(json["status"]),
    );
  }

  final UsersControllerSetStatusRequestStatus status;

  static const _knownKeys = <String>{"status"};

  Map<String, Object?> toJson() => {"status": this.status.toJson()};
}
