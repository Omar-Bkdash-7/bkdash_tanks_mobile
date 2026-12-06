import 'package:bkdash_core/bkdash_core.dart';

/// The version CI passes with `--dart-define`; the pubspec value is the local
/// default, so a debug build still shows something meaningful.
const String appVersion = String.fromEnvironment('APP_VERSION', defaultValue: '0.1.0');
const String buildNumber = String.fromEnvironment('BUILD_NUMBER', defaultValue: '1');

/// The facts the in-app diagnostics screen shows (P2.7).
///
/// It reads only the compiled configuration: no session, no storage and no
/// network. The traffic history is wired with the provider that records it
/// (P2.7's follow-up to C0.1); until then the user sees the build and the
/// origin, which is what a "which version am I on?" report needs.
DiagnosticsReport diagnosticsReport(AppConfig config, {List<String> correlationIds = const []}) {
  return DiagnosticsReport(
    appName: 'Bkdash customer',
    appVersion: appVersion,
    buildNumber: buildNumber,
    environment: config.environment.label,
    apiOrigin: config.apiBaseUrl.origin,
    lastCorrelationIds: correlationIds,
    generatedAt: DateTime.now().toUtc(),
  );
}
