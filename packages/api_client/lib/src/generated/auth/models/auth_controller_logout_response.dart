import 'auth_controller_logout_response_ok.dart';

class AuthControllerLogoutResponse {
  const AuthControllerLogoutResponse({required this.ok, this.additionalProperties = const {}});

  factory AuthControllerLogoutResponse.fromJson(Map<String, Object?> json) =>
      AuthControllerLogoutResponse(
        ok: AuthControllerLogoutResponseOk.fromJson(json["ok"]),
        additionalProperties: {
          for (final entry in json.entries)
            if (!_knownKeys.contains(entry.key)) entry.key: entry.value,
        },
      );

  final AuthControllerLogoutResponseOk ok;

  static const _knownKeys = <String>{"ok"};

  final Map<String, Object?> additionalProperties;

  Map<String, Object?> toJson() => {
    for (final entry in additionalProperties.entries)
      if (!_knownKeys.contains(entry.key)) entry.key: entry.value,
    "ok": this.ok.toJson(),
  };
}
