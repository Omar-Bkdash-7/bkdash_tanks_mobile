import 'register_device_body_locale.dart';
import 'register_device_body_platform.dart';

class RegisterDeviceBody {
  const RegisterDeviceBody({required this.token, required this.platform, this.locale});

  factory RegisterDeviceBody.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return RegisterDeviceBody(
      token: json["token"] as String,
      platform: RegisterDeviceBodyPlatform.fromJson(json["platform"]),
      locale: json.containsKey("locale") ? RegisterDeviceBodyLocale.fromJson(json["locale"]) : null,
    );
  }

  final String token;

  final RegisterDeviceBodyPlatform platform;

  final RegisterDeviceBodyLocale? locale;

  static const _knownKeys = <String>{"token", "platform", "locale"};

  Map<String, Object?> toJson() => {
    "token": this.token,
    "platform": this.platform.toJson(),
    if (this.locale != null) "locale": this.locale?.toJson(),
  };
}
