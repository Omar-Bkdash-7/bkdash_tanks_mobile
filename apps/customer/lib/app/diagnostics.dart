import 'package:bkdash_api_client/bkdash_api_client.dart';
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
/// It reads the compiled configuration, the bootstrap's contract version and
/// the support codes already logged; it never reads the session, storage or
/// the profile. That is why the report is free of personal data and safe to
/// paste into a support message.
///
/// [generatedAt] comes from the app's [Clock] so the report follows P1.4's
/// single source of time; the default keeps the function usable in a test.
DiagnosticsReport diagnosticsReport(
  AppConfig config, {
  SystemConfig? systemConfig,
  DateTime? generatedAt,
  List<String> correlationIds = const [],
  List<String> requestTimings = const [],
}) {
  return DiagnosticsReport(
    appName: 'Bkdash customer',
    appVersion: appVersion,
    buildNumber: buildNumber,
    environment: config.environment.label,
    apiOrigin: config.apiBaseUrl.origin,
    configVersion: systemConfig?.contractVersion,
    lastCorrelationIds: correlationIds,
    requestTimings: requestTimings,
    generatedAt: generatedAt ?? DateTime.now().toUtc(),
  );
}
