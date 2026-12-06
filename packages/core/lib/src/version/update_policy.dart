import 'app_version.dart';

/// What the app must do about its own version.
enum UpdateRequirement {
  /// This build is current enough; no prompt.
  none,

  /// A newer build exists: a dismissible prompt is enough.
  soft,

  /// This build is below the deployment's floor: the app must stop and send
  /// the user to the new APK.
  hard,
}

/// The update gate of design/08, driven by `GET /v1/config`.
///
/// `minAppVersion` is the floor an operator raises after a breaking change;
/// `latestAppVersion` is the build worth offering. Both are optional: an older
/// gateway that sends neither keeps the gate off, which is the safe failure —
/// blocking every user because a field is missing is worse than one more day of
/// an old client.
///
/// A value that is present but unreadable is treated as absent (and logged by
/// the caller): the gate fails open, never into a hard lock.
final class UpdatePolicy {
  const UpdatePolicy({this.minimumSupported, this.latest});

  /// Builds the policy from the two configuration strings.
  factory UpdatePolicy.fromConfig({String? minAppVersion, String? latestAppVersion}) {
    return UpdatePolicy(
      minimumSupported: AppVersion.tryParse(minAppVersion),
      latest: AppVersion.tryParse(latestAppVersion),
    );
  }

  /// Below this version the app blocks. Null when the deployment set no floor.
  final AppVersion? minimumSupported;

  /// Above the running version, a soft prompt is shown. Null disables it.
  final AppVersion? latest;

  /// Decides what [current] must do.
  UpdateRequirement evaluate(AppVersion current) {
    final AppVersion? floor = minimumSupported;
    if (floor != null && current < floor) return UpdateRequirement.hard;
    final AppVersion? newest = latest;
    if (newest != null && current < newest) return UpdateRequirement.soft;
    return UpdateRequirement.none;
  }

  @override
  String toString() =>
      'UpdatePolicy(min: ${minimumSupported ?? 'none'}, latest: ${latest ?? 'none'})';
}
