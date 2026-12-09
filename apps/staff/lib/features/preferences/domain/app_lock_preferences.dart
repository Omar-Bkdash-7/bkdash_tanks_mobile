/// How long the staff app may stay in the background or idle before it asks
/// for the device credential again (design 04, S0.3).
///
/// The value is a device preference and is stored in plain storage: the delay
/// is not a secret. The durations are deliberately short: payroll and finance
/// screens must not stay readable on an unattended phone.
enum AppLockDelay {
  immediately(0),
  oneMinute(1),
  twoMinutes(2),
  fiveMinutes(5),
  tenMinutes(10),
  thirtyMinutes(30);

  const AppLockDelay(this.minutes);

  /// The stored number of minutes. Zero means lock as soon as the app leaves
  /// the foreground.
  final int minutes;

  Duration get duration => Duration(minutes: minutes);

  /// The delay [minutes] names, or null when it is not one this build knows.
  static AppLockDelay? fromMinutes(Object? minutes) {
    if (minutes is! int) return null;
    for (final delay in AppLockDelay.values) {
      if (delay.minutes == minutes) return delay;
    }
    return null;
  }
}

/// The app-lock choices the settings screen owns.
///
/// [background] is how long the app may stay away before locking; the default
/// is design 04's two minutes. [inactivity] is the foreground equivalent and
/// defaults to its ten minutes. Both only make sense while [enabled]; a
/// disabled record keeps the durations so re-enabling restores the user's
/// previous choice.
final class AppLockPreferences {
  const AppLockPreferences({
    this.enabled = true,
    this.background = AppLockDelay.twoMinutes,
    this.inactivity = AppLockDelay.tenMinutes,
  });

  /// Reads a stored record, falling back to the documented default for a
  /// missing or unknown value.
  factory AppLockPreferences.fromJson(Map<String, Object?> json) {
    return AppLockPreferences(
      enabled: json['enabled'] as bool? ?? defaults.enabled,
      background: AppLockDelay.fromMinutes(json['backgroundMinutes']) ?? defaults.background,
      inactivity: AppLockDelay.fromMinutes(json['inactivityMinutes']) ?? defaults.inactivity,
    );
  }

  /// The design 04 defaults: on, two minutes away, ten minutes idle.
  static const AppLockPreferences defaults = AppLockPreferences();

  final bool enabled;

  /// How long a backgrounded app may stay locked out of sight.
  final AppLockDelay background;

  /// How long the foreground may sit untouched.
  final AppLockDelay inactivity;

  AppLockPreferences copyWith({bool? enabled, AppLockDelay? background, AppLockDelay? inactivity}) {
    return AppLockPreferences(
      enabled: enabled ?? this.enabled,
      background: background ?? this.background,
      inactivity: inactivity ?? this.inactivity,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'enabled': enabled,
    'backgroundMinutes': background.minutes,
    'inactivityMinutes': inactivity.minutes,
  };

  @override
  bool operator ==(Object other) =>
      other is AppLockPreferences &&
      other.enabled == enabled &&
      other.background == background &&
      other.inactivity == inactivity;

  @override
  int get hashCode => Object.hash(enabled, background, inactivity);

  @override
  String toString() =>
      'AppLockPreferences(enabled: $enabled, background: ${background.minutes}m, '
      'inactivity: ${inactivity.minutes}m)';
}
