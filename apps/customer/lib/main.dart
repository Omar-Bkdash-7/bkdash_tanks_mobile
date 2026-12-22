import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_observability/bkdash_observability.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/providers.dart';

/// The configuration is compiled in: a build that forgot
/// `--dart-define-from-file=config/<environment>.json` fails here, before any
/// screen exists.
///
/// Firebase reads the Android app id and API key from the generated
/// `google-services.json` resources; a checkout without the file fails the
/// Gradle build before this line runs.
void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final config = AppConfig.fromEnvironment();
  final container = ProviderContainer(overrides: customerAppOverrides(config));
  // P2.7 / audit 2.1: framework and platform errors reach the same console and
  // Crashlytics sinks as every handled failure. The deferred reporter holds
  // events until Firebase finishes initialising below.
  installErrorHandlers(container.read(loggerProvider));
  // Audit 2.2: nothing is awaited before the first frame. The router's splash
  // shows at once while bootstrap loads preferences and config in parallel.
  runApp(UncontrolledProviderScope(container: container, child: const BkdashCustomerApp()));

  unawaited(_startFirebase(container));
}

/// Starts Firebase after the splash is on screen and attaches Crashlytics and
/// push registration when it is ready.
Future<void> _startFirebase(ProviderContainer container) async {
  try {
    await Firebase.initializeApp();
  } on Object catch (error, stackTrace) {
    container
        .read(loggerProvider)
        .log(
          LogLevel.error,
          'Firebase could not be initialised; crash reporting and push are off',
          error: error,
          stackTrace: stackTrace,
        );
    final reporter = container.read(crashReporterProvider);
    if (reporter is DeferredCrashReporter) reporter.discard();
    if (kReleaseMode) rethrow;
    return;
  }
  attachFirebaseCrashReporter(container);
  container.read(firebaseReadyProvider.notifier).markReady();
}
