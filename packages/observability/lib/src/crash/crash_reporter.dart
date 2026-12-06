/// The crash-reporting seam.
///
/// The vendor (ADR-006: Firebase Crashlytics) is one implementation; the app,
/// the tests and the diagnostics screen only see this interface. Swapping the
/// vendor, or running a test without one, changes the composition root, not a
/// call site.
abstract interface class CrashReporter {
  /// Reports a caught error.
  ///
  /// [fatal] distinguishes a crash that ended the session from a handled
  /// failure; Crashlytics sorts on it and the release dashboard counts only
  /// fatal ones.
  Future<void> recordError(
    Object error,
    StackTrace? stackTrace, {
    bool fatal = false,
    String? correlationId,
    Map<String, Object?>? context,
  });

  /// Adds one breadcrumb: the trail that explains what led to an error.
  Future<void> log(String message, {Map<String, Object?>? fields});

  /// Sets (or clears) the only user identifier the report may carry.
  ///
  /// It must be the hashed id from `hashUserId`, never an e-mail or a customer
  /// id.
  Future<void> setUser(String? hashedUserId);

  /// Enables or disables collection; a user may opt out.
  Future<void> setEnabled(bool enabled);
}

/// A reporter that keeps nothing — the default in tests and in a build whose
/// crash reporting is disabled.
final class NoopCrashReporter implements CrashReporter {
  const NoopCrashReporter();

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stackTrace, {
    bool fatal = false,
    String? correlationId,
    Map<String, Object?>? context,
  }) async {}

  @override
  Future<void> log(String message, {Map<String, Object?>? fields}) async {}

  @override
  Future<void> setUser(String? hashedUserId) async {}

  @override
  Future<void> setEnabled(bool enabled) async {}
}
