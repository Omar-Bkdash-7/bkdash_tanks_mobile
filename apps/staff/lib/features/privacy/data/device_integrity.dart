import 'package:flutter/services.dart';

/// The Android root check behind the informational warning of design/04.
///
/// This is a best-effort signal only, never a security control. The interface
/// keeps the method channel out of widget tests; the channel name matches
/// `MainActivity.kt`.
abstract interface class DeviceIntegrity {
  Future<bool> isRooted();
}

/// The production implementation: one method on the staff activity's
/// device-integrity channel. A host without the channel, or a platform error,
/// answers false so the check can never block the app.
final class PlatformDeviceIntegrity implements DeviceIntegrity {
  const PlatformDeviceIntegrity();

  static const MethodChannel channel = MethodChannel('com.bkdash.tanks.staff/device_integrity');

  @override
  Future<bool> isRooted() async {
    try {
      return await channel.invokeMethod<bool>('isRooted') ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}
