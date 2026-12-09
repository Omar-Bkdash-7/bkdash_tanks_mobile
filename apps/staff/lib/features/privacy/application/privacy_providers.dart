import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/screen_privacy.dart';

/// The platform screen-privacy switch; a widget test overrides it with a fake
/// so mounting a sensitive screen never reaches a method channel.
final screenPrivacyProvider = Provider<ScreenPrivacy>((ref) {
  return const PlatformScreenPrivacy();
});

/// The one counter shared by every sensitive screen in the app.
final screenPrivacyControllerProvider = Provider<ScreenPrivacyController>((ref) {
  return ScreenPrivacyController(ref.watch(screenPrivacyProvider));
});
