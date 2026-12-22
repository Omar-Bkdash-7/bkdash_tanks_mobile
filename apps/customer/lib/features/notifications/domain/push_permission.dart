/// The device's notification permission as the app needs to present it.
enum PushPermission {
  /// Alerts are allowed (or provisionally allowed on iOS).
  granted,

  /// The user declined, or the OS has notifications blocked.
  denied,

  /// The OS has not asked yet; the app shows its own priming explanation first.
  notDetermined,

  /// Firebase is not initialised in this build or test.
  unavailable,
}

/// The immutable state the settings screen and the priming prompt read.
final class PushPermissionState {
  const PushPermissionState({required this.permission, required this.promptDismissed});

  final PushPermission permission;

  /// Whether the customer already answered "Not now" to the priming prompt.
  final bool promptDismissed;

  /// Offer the priming explanation once while the OS has not asked yet.
  bool get shouldPrompt => permission == PushPermission.notDetermined && !promptDismissed;

  @override
  bool operator ==(Object other) =>
      other is PushPermissionState &&
      other.permission == permission &&
      other.promptDismissed == promptDismissed;

  @override
  int get hashCode => Object.hash(permission, promptDismissed);

  @override
  String toString() => 'PushPermissionState(${permission.name}, dismissed: $promptDismissed)';
}
