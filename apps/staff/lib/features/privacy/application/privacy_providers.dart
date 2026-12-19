import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/device_integrity.dart';
import '../data/screen_privacy.dart';
import '../domain/screen_privacy.dart';

/// The platform screen-privacy switch; a widget test overrides it with a fake
/// so mounting a sensitive screen never reaches a method channel.
final screenPrivacyProvider = Provider<ScreenPrivacy>((ref) {
  return const PlatformScreenPrivacy();
});

/// The one counter shared by every sensitive screen in the app.
final screenPrivacyControllerProvider = Provider<ScreenPrivacyController>((ref) {
  return ScreenPrivacyController(ref.watch(screenPrivacyProvider));
});

/// The native root check; a widget test overrides it with a fake.
final deviceIntegrityProvider = Provider<DeviceIntegrity>((ref) {
  return const PlatformDeviceIntegrity();
});

/// Whether the device looks rooted. Any failure resolves to false, because the
/// warning is informational only and must not block the app.
final deviceRootedProvider = FutureProvider<bool>((ref) {
  return ref.watch(deviceIntegrityProvider).isRooted();
});
