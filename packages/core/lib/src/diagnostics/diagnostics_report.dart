/// The facts a user can attach to a support ticket.
///
/// It is a plain value object on purpose: the app builds it from the running
/// build, `GET /v1/config` and the last correlation ids, and one screen renders
/// it. Nothing here is personal data — no token, e-mail, phone or customer id —
/// so [toShareText] is safe to paste into a message.
final class DiagnosticsReport {
  const DiagnosticsReport({
    required this.appName,
    required this.appVersion,
    required this.buildNumber,
    required this.environment,
    required this.apiOrigin,
    required this.generatedAt,
    this.configVersion,
    this.connectivity,
    this.lastCorrelationIds = const <String>[],
    this.requestTimings = const <String>[],
  });

  /// The app's display name (`Bkdash customer`, `Bkdash staff`).
  final String appName;

  /// The semantic version from the build.
  final String appVersion;

  /// The CI build number (or the local build's counter).
  final String buildNumber;

  /// `DEV`, `STAGING` or `PROD`.
  final String environment;

  /// The API origin without a path or credentials.
  final String apiOrigin;

  /// The contract version reported by `GET /v1/config`, when it was read.
  final String? configVersion;

  /// The last connectivity state the app observed, when it knows one.
  final String? connectivity;

  /// The most recent server support codes, newest first.
  final List<String> lastCorrelationIds;

  /// Per-endpoint latency summaries (method, normalised route, p50, p95 and
  /// sample count) from this run. Routes carry no query and no ids, so this is
  /// safe to share like the rest of the report.
  final List<String> requestTimings;

  /// When this report was put together, in UTC.
  final DateTime generatedAt;

  /// The text the "share with support" action puts on the clipboard or in an
  /// e-mail. It deliberately has English labels: support reads it, not the
  /// end user, and the values are what matter.
  String toShareText() {
    final buffer = StringBuffer()
      ..writeln('Bkdash diagnostics')
      ..writeln('App: $appName $appVersion+$buildNumber')
      ..writeln('Environment: $environment')
      ..writeln('API: $apiOrigin');
    if (configVersion != null && configVersion!.isNotEmpty) {
      buffer.writeln('Contract: $configVersion');
    }
    if (connectivity != null && connectivity!.isNotEmpty) {
      buffer.writeln('Connectivity: $connectivity');
    }
    buffer.writeln(
      'Support codes: '
      '${lastCorrelationIds.isEmpty ? 'none' : lastCorrelationIds.join(', ')}',
    );
    if (requestTimings.isNotEmpty) {
      buffer.writeln('API timings:');
      for (final String timing in requestTimings) {
        buffer.writeln('  $timing');
      }
    }
    buffer.writeln('Generated: ${generatedAt.toUtc().toIso8601String()}');
    return buffer.toString().trimRight();
  }

  @override
  String toString() =>
      'DiagnosticsReport($appName $appVersion+$buildNumber, $environment, $apiOrigin)';
}
