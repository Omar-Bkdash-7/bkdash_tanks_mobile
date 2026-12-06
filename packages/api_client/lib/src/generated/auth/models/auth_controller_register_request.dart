import 'auth_controller_register_request_locale.dart';

class AuthControllerRegisterRequest {
  const AuthControllerRegisterRequest({
    required this.email,

    /// E.164
    required this.phone,
    required this.fullName,
    this.locale,
  });

  factory AuthControllerRegisterRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return AuthControllerRegisterRequest(
      email: json["email"] as String,
      phone: json["phone"] as String,
      fullName: json["fullName"] as String,
      locale: json.containsKey("locale")
          ? AuthControllerRegisterRequestLocale.fromJson(json["locale"])
          : null,
    );
  }

  final String email;

  /// E.164
  final String phone;

  final String fullName;

  final AuthControllerRegisterRequestLocale? locale;

  static const _knownKeys = <String>{"email", "phone", "fullName", "locale"};

  Map<String, Object?> toJson() => {
    "email": this.email,
    "phone": this.phone,
    "fullName": this.fullName,
    if (this.locale != null) "locale": this.locale?.toJson(),
  };
}
