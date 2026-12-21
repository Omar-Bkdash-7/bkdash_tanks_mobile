import 'device_response_device_locale.dart';
import 'device_response_device_platform.dart';

class DeviceResponseDevice {
  const DeviceResponseDevice({
    required this.id,
    required this.platform,
    required this.locale,
    required this.createdAt,
  });

  factory DeviceResponseDevice.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return DeviceResponseDevice(
      id: json["id"] as String,
      platform: DeviceResponseDevicePlatform.fromJson(json["platform"]),
      locale: DeviceResponseDeviceLocale.fromJson(json["locale"]),
      createdAt: DateTime.parse(json["createdAt"] as String).toUtc(),
    );
  }

  final String id;

  final DeviceResponseDevicePlatform platform;

  final DeviceResponseDeviceLocale locale;

  final DateTime createdAt;

  static const _knownKeys = <String>{"id", "platform", "locale", "createdAt"};

  Map<String, Object?> toJson() => {
    "id": this.id,
    "platform": this.platform.toJson(),
    "locale": this.locale.toJson(),
    "createdAt": this.createdAt.toUtc().toIso8601String(),
  };
}
