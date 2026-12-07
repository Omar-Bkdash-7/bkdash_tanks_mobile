import 'package:bkdash_core/bkdash_core.dart';

/// Release CI passes `APP_VERSION`; the default matches the pubspec version so
/// a local build still shows something meaningful.
const String appVersion = String.fromEnvironment('APP_VERSION', defaultValue: '0.1.0');

/// Flutter injects `FLUTTER_BUILD_NUMBER` from `--build-number` (the release
/// workflow passes the CI run number), not `BUILD_NUMBER`.
const String buildNumber = String.fromEnvironment('FLUTTER_BUILD_NUMBER', defaultValue: '1');

/// The facts the in-app diagnostics screen shows (P2.7).
///
/// It reads only the compiled configuration: no session, no storage and no
/// network. Correlation ids arrive with the first provider graph (S0.1); until
/// then the user sees the build and the origin, which is what a "which version
/// am I on?" report needs.
DiagnosticsReport diagnosticsReport(AppConfig config, {List<String> correlationIds = const []}) {
  return DiagnosticsReport(
    appName: 'Bkdash staff',
    appVersion: appVersion,
    buildNumber: buildNumber,
    environment: config.environment.label,
    apiOrigin: config.apiBaseUrl.origin,
    lastCorrelationIds: correlationIds,
    generatedAt: DateTime.now().toUtc(),
  );
}
