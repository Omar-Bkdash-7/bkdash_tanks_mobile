/// Whether the app lock is covering the shell, and how the current prompt is
/// going.
///
/// It is intentionally small: the lock is a full-screen cover, so screens do
/// not branch on it; only the cover itself reads the attempt fields.
final class AppLockState {
  const AppLockState({
    this.locked = false,
    this.authenticating = false,
    this.failedAttempts = 0,
    this.attemptFailed = false,
  });

  /// A usable app, with no cover.
  static const AppLockState unlocked = AppLockState();

  /// Whether the full-screen cover is up.
  final bool locked;

  /// Whether the OS credential sheet is currently open.
  final bool authenticating;

  /// How many prompts in this lock ended in a refusal.
  final int failedAttempts;

  /// Whether the last finished prompt failed, so the cover can explain it.
  final bool attemptFailed;

  AppLockState copyWith({
    bool? locked,
    bool? authenticating,
    int? failedAttempts,
    bool? attemptFailed,
  }) {
    return AppLockState(
      locked: locked ?? this.locked,
      authenticating: authenticating ?? this.authenticating,
      failedAttempts: failedAttempts ?? this.failedAttempts,
      attemptFailed: attemptFailed ?? this.attemptFailed,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppLockState &&
      other.locked == locked &&
      other.authenticating == authenticating &&
      other.failedAttempts == failedAttempts &&
      other.attemptFailed == attemptFailed;

  @override
  int get hashCode => Object.hash(locked, authenticating, failedAttempts, attemptFailed);

  @override
  String toString() =>
      'AppLockState(locked: $locked, authenticating: $authenticating, '
      'failedAttempts: $failedAttempts)';
}
