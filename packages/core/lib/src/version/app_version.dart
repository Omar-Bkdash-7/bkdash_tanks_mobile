/// A semantic version as the deployment publishes it: `major.minor.patch`.
///
/// Build metadata (`1.2.3+45`) is accepted and ignored: `minAppVersion` speaks
/// about the release a user can install, not about one CI run of it. Prerelease
/// suffixes are deliberately not accepted — the contract's examples are plain
/// triples, and guessing an ordering for a shape nobody publishes would be a
/// silent wrong answer.
final class AppVersion implements Comparable<AppVersion> {
  const AppVersion(this.major, this.minor, this.patch);

  /// Parses `1.2.3` or `1.2.3+45`; throws [FormatException] on anything else.
  factory AppVersion.parse(String raw) {
    final Match? match = _pattern.firstMatch(raw.trim());
    if (match == null) {
      throw FormatException('"$raw" is not a version like 1.2.3');
    }
    return AppVersion(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
    );
  }

  /// Parses like [parse], returning null instead of throwing.
  static AppVersion? tryParse(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      return AppVersion.parse(raw);
    } on FormatException {
      return null;
    }
  }

  static final RegExp _pattern = RegExp(r'^(\d+)\.(\d+)\.(\d+)(?:\+\d+)?$');

  final int major;
  final int minor;
  final int patch;

  @override
  int compareTo(AppVersion other) {
    if (major != other.major) return major.compareTo(other.major);
    if (minor != other.minor) return minor.compareTo(other.minor);
    return patch.compareTo(other.patch);
  }

  bool operator <(AppVersion other) => compareTo(other) < 0;
  bool operator <=(AppVersion other) => compareTo(other) <= 0;
  bool operator >(AppVersion other) => compareTo(other) > 0;
  bool operator >=(AppVersion other) => compareTo(other) >= 0;

  @override
  bool operator ==(Object other) =>
      other is AppVersion && other.major == major && other.minor == minor && other.patch == patch;

  @override
  int get hashCode => Object.hash(major, minor, patch);

  @override
  String toString() => '$major.$minor.$patch';
}
