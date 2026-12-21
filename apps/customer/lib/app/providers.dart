import 'dart:async';
import 'dart:io';

import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_data_cache/bkdash_data_cache.dart';
import 'package:bkdash_observability/bkdash_observability.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'dev_server.dart';

/// The build-time configuration, injected once at the root.
///
/// A default is deliberately absent: a scope that forgot the override fails
/// here, at startup, instead of inventing an origin.
final appConfigProvider = Provider<AppConfig>((ref) {
  throw UnimplementedError('appConfigProvider must be overridden with the build configuration');
});

/// The configuration the app actually talks through.
///
/// In a dev build this can differ from [appConfigProvider] by the origin a
/// developer saved on the startup-error screen; the environment itself is
/// always the compiled one.
final effectiveAppConfigProvider = Provider<AppConfig>((ref) {
  final config = ref.watch(appConfigProvider);
  final override = ref.watch(devServerOverrideProvider);
  return override == null ? config : config.withApiBaseUrl(override);
});

/// The only way the app reads the current time (P1.4).
final clockProvider = Provider<Clock>((ref) => const SystemClock());

/// The one on-device cache database, shared by every reference-data feature.
///
/// One file per environment, under the application-support directory, so a
/// staging build never reads a production cache. The schema and its migrations
/// belong to `bkdash_data_cache`; the app only chooses the file.
final cacheDatabaseProvider = FutureProvider<BkdCacheDatabase>((ref) async {
  final config = ref.watch(appConfigProvider);
  final directory = await getApplicationSupportDirectory();
  final file = File('${directory.path}/bkdash-cache-${config.environment.name}.sqlite');
  final database = openBkdCacheFile(file);
  ref.onDispose(database.close);
  return database;
});

/// The last support codes the HTTP client logged, newest first.
///
/// One instance per scope: [loggerProvider] wraps the console sink with the
/// history, and the diagnostics screen reads it without a second logger in the
/// chain. Signing out does not clear it — a session ending after a failure is
/// exactly when the user needs the code — and it holds no personal data.
final correlationHistoryProvider = Provider<CorrelationHistory>((ref) {
  final history = CorrelationHistory();
  ref.onDispose(history.clear);
  return history;
});

/// Whether Firebase finished initialising.
///
/// `main` renders the first frame before `Firebase.initializeApp()` completes
/// (audit 2.2); this flag flips afterwards so push registration attaches as
/// soon as the SDK is ready. A test or a build without Firebase stays false.
final firebaseReadyProvider = NotifierProvider<FirebaseReadyController, bool>(
  FirebaseReadyController.new,
);

final class FirebaseReadyController extends Notifier<bool> {
  @override
  bool build() => Firebase.apps.isNotEmpty;

  /// Called by `main` after `Firebase.initializeApp` succeeds.
  void markReady() => state = true;
}

/// The crash reporter of this build.
///
/// The deferred wrapper exists before Firebase does: `main` attaches the real
/// Crashlytics reporter once initialisation finishes off the critical path.
/// A widget test or a build without Firebase keeps the discarding wrapper, so
/// no test touches the plugin.
final crashReporterProvider = Provider<CrashReporter>((ref) {
  final deferred = DeferredCrashReporter();
  ref.onDispose(deferred.discard);
  if (Firebase.apps.isNotEmpty) {
    deferred.attach(_firebaseCrashReporter());
  }
  return deferred;
});

/// Attaches Crashlytics to the reporter the logger already holds.
void attachFirebaseCrashReporter(ProviderContainer container) {
  final reporter = container.read(crashReporterProvider);
  if (reporter is DeferredCrashReporter) {
    reporter.attach(_firebaseCrashReporter());
  }
}

CrashReporter _firebaseCrashReporter() {
  final FirebaseCrashReporter reporter = FirebaseCrashReporter();
  // Debug records stay in the console; a release build collects breadcrumbs.
  unawaited(reporter.setEnabled(kReleaseMode));
  return reporter;
}

/// The app's log chain: console, crash-reporter breadcrumbs, and the history
/// wrapper that gives the diagnostics screen its support codes.
///
/// The console sink is silent outside a debug build. Every sink redacts its own
/// input, so a token or an OTP cannot reach the report through a log line.
final loggerProvider = Provider<BkdashLogger>((ref) {
  return CorrelationHistoryLogger(
    inner: FanoutLogger(<BkdashLogger>[
      ConsoleLogSink(),
      CrashReporterLogger(reporter: ref.watch(crashReporterProvider)),
    ]),
    history: ref.watch(correlationHistoryProvider),
  );
});

/// The wired auth stack: one HTTP client, its repository and the session state
/// machine, built from the effective configuration.
///
/// The session record is keyed by environment, so a staging build never reads
/// a production session on the same device.
final authStackProvider = Provider<AuthModule>((ref) {
  final config = ref.watch(effectiveAppConfigProvider);
  final module = AuthModule(
    baseUrl: config.apiBaseUrl,
    logger: ref.watch(loggerProvider),
    store: SecureSessionStore(storage: PlatformSecureStorage(), environment: config.environment),
    clock: ref.watch(clockProvider),
  );
  // The provider that built the stack owns it: disposing the scope closes the
  // HTTP pool even when no screen ever read the session controller.
  ref.onDispose(() => unawaited(module.dispose()));
  return module;
});

/// The encrypted disk cache of the last-known configuration.
final systemConfigStoreProvider = Provider<SystemConfigStore>((ref) {
  final config = ref.watch(appConfigProvider);
  return SecureSystemConfigStore(storage: PlatformSecureStorage(), environment: config.environment);
});

/// Reads `GET /v1/config` through the same transport every other call uses, so
/// the correlation id, auth header and error mapping apply to bootstrap too.
final systemConfigClientProvider = Provider<SystemConfigClient>((ref) {
  return SystemConfigClient(
    dio: ref.watch(authStackProvider).http.dio,
    store: ref.watch(systemConfigStoreProvider),
    logger: ref.watch(loggerProvider),
  );
});

/// Opens a URL outside the app.
///
/// It is a seam, not a call at the use site: a widget test records the target
/// instead of asking the platform to launch a browser, and a link can be
/// asserted without one.
typedef UrlOpener = Future<bool> Function(Uri url);

final urlOpenerProvider = Provider<UrlOpener>((ref) {
  return (Uri url) => launchUrl(url, mode: LaunchMode.externalApplication);
});
