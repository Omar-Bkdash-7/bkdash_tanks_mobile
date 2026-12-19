import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/device_integrity.dart';
import '../data/screen_privacy.dart';
import '../domain/screen_privacy.dart';

/// The platform screen-privacy switch; a widget test overrides it with a fake
/// so mounting a sensitive screen never reaches a method channel.
final screenPrivacyProvider = Provider<ScreenPrivacy>((ref) {
  return const PlatformScreenPrivacy();
});

/// Tracks how many sensitive screens are mounted.
///
/// It turns the per-screen flag into the platform's one window flag: the flag
/// goes on with the first sensitive screen and only comes off when the last
/// one is gone, so pushing a payment screen over a statement cannot clear it
/// by accident.
final class ScreenPrivacyController {
  ScreenPrivacyController(this._privacy);

  final ScreenPrivacy _privacy;
  int _active = 0;

  /// The number of sensitive screens currently mounted, for tests.
  int get active => _active;

  Future<void> acquire() async {
    _active++;
    if (_active == 1) await _privacy.setSecure(true);
  }

  Future<void> release() async {
    if (_active == 0) return;
    _active--;
    if (_active == 0) await _privacy.setSecure(false);
  }
}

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
