/// The Android screen-privacy switch (design 04: `FLAG_SECURE` on payroll,
/// payments and statements).
///
/// The interface keeps the platform channel out of widget tests; the method
/// channel name matches `MainActivity.kt`.
abstract interface class ScreenPrivacy {
  Future<void> setSecure(bool secure);
}
