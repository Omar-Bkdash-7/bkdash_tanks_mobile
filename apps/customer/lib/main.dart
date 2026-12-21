import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_observability/bkdash_observability.dart';
import 'package:firebase_core/firebase_core.dart';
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
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  final config = AppConfig.fromEnvironment();
  final container = ProviderContainer(overrides: customerAppOverrides(config));
  // P2.7 / audit 2.1: framework and platform errors reach the same console and
  // Crashlytics sinks as every handled failure. Firebase is initialised above,
  // so a release build installs the real reporter, never the no-op one.
  installErrorHandlers(container.read(loggerProvider));
  runApp(UncontrolledProviderScope(container: container, child: const BkdashCustomerApp()));
}
