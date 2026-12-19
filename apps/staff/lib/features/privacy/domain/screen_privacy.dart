/// The Android screen-privacy switch (design 04: `FLAG_SECURE` on payroll,
/// payments and statements).
///
/// The interface keeps the platform channel out of widget tests; the method
/// channel name matches `MainActivity.kt`.
abstract interface class ScreenPrivacy {
  Future<void> setSecure(bool secure);
}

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
