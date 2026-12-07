import 'package:bkdash_core/bkdash_core.dart';

/// Release CI passes `APP_VERSION`; the default matches the pubspec version so
/// a local build still shows something meaningful.
const String appVersion = String.fromEnvironment('APP_VERSION', defaultValue: '0.1.0');

/// Flutter injects `FLUTTER_BUILD_NUMBER` from `--build-number` (the release
/// workflow passes the CI run number). `BUILD_NUMBER` is not a Flutter define,
/// so reading it silently reported `1` on every release.
const String buildNumber = String.fromEnvironment('FLUTTER_BUILD_NUMBER', defaultValue: '1');

/// The facts the in-app diagnostics screen shows (P2.7).
///
/// It reads only the compiled configuration: no session, no storage and no
/// network. The traffic history is wired with the provider that records it
/// (P2.7's follow-up to C0.1); until then the user sees the build and the
/// origin, which is what a "which version am I on?" report needs.
///
/// [generatedAt] comes from the app's [Clock] so the report follows P1.4's
/// single source of time; the default keeps the function usable in a test.
DiagnosticsReport diagnosticsReport(
  AppConfig config, {
  DateTime? generatedAt,
  List<String> correlationIds = const [],
}) {
  return DiagnosticsReport(
    appName: 'Bkdash customer',
    appVersion: appVersion,
    buildNumber: buildNumber,
    environment: config.environment.label,
    apiOrigin: config.apiBaseUrl.origin,
    lastCorrelationIds: correlationIds,
    generatedAt: generatedAt ?? DateTime.now().toUtc(),
  );
}
