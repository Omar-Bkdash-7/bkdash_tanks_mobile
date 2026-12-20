import 'device_response_device.dart';

class DeviceResponse {
  const DeviceResponse({required this.device});

  factory DeviceResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return DeviceResponse(
      device: DeviceResponseDevice.fromJson(json["device"] as Map<String, Object?>),
    );
  }

  final DeviceResponseDevice device;

  static const _knownKeys = <String>{"device"};

  Map<String, Object?> toJson() => {"device": this.device.toJson()};
}
