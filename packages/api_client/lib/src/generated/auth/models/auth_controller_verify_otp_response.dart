import 'auth_controller_verify_otp_response_token_type.dart';

class AuthControllerVerifyOtpResponse {
  const AuthControllerVerifyOtpResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.tokenType,
    required this.expiresInSeconds,
    this.additionalProperties = const {},
  });

  factory AuthControllerVerifyOtpResponse.fromJson(Map<String, Object?> json) =>
      AuthControllerVerifyOtpResponse(
        accessToken: json["accessToken"] as String,
        refreshToken: json["refreshToken"] as String,
        tokenType: AuthControllerVerifyOtpResponseTokenType.fromJson(json["tokenType"]),
        expiresInSeconds: _readJsonInteger(json["expiresInSeconds"]),
        additionalProperties: {
          for (final entry in json.entries)
            if (!_knownKeys.contains(entry.key)) entry.key: entry.value,
        },
      );

  final String accessToken;

  final String refreshToken;

  final AuthControllerVerifyOtpResponseTokenType tokenType;

  final int expiresInSeconds;

  static const _knownKeys = <String>{
    "accessToken",
    "refreshToken",
    "tokenType",
    "expiresInSeconds",
  };

  final Map<String, Object?> additionalProperties;

  Map<String, Object?> toJson() => {
    for (final entry in additionalProperties.entries)
      if (!_knownKeys.contains(entry.key)) entry.key: entry.value,
    "accessToken": this.accessToken,
    "refreshToken": this.refreshToken,
    "tokenType": this.tokenType.toJson(),
    "expiresInSeconds": this.expiresInSeconds,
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
