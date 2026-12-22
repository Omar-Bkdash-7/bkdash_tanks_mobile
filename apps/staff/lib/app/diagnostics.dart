import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_core/bkdash_core.dart';

/// Release CI passes `APP_VERSION`; the default matches the pubspec version so
/// a local build still shows something meaningful.
const String appVersion = String.fromEnvironment('APP_VERSION', defaultValue: '0.1.0');

/// Flutter injects `FLUTTER_BUILD_NUMBER` from `--build-number` (the release
/// workflow passes the CI run number), not `BUILD_NUMBER`.
const String buildNumber = String.fromEnvironment('FLUTTER_BUILD_NUMBER', defaultValue: '1');

/// The facts the in-app diagnostics screen and its export show (P2.7, S9.2).
///
/// It reads only the compiled configuration, the bootstrap's contract version,
/// the app clock and the support codes already logged. It never reads the
/// session, the remembered email, storage or the profile, so the text is free
/// of personal data and safe to paste into a support message.
DiagnosticsReport diagnosticsReport(
  AppConfig config, {
  SystemConfig? systemConfig,
  DateTime? generatedAt,
  List<String> correlationIds = const [],
  List<String> requestTimings = const [],
}) {
  return DiagnosticsReport(
    appName: 'Bkdash staff',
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
