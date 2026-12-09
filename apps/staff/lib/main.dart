import 'package:bkdash_core/bkdash_core.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

import 'app/app.dart';
import 'app/providers.dart';

/// The configuration is compiled in: a build that forgot
/// `--dart-define-from-file=config/<environment>.json` fails here, before any
/// screen exists.
///
/// Firebase reads the Android app id and API key from the generated
/// `google-services.json` resources; the push channel (P0.7) builds on the
/// same initialised app.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  final config = AppConfig.fromEnvironment();
  runApp(
    ProviderScope(
      overrides: <Override>[appConfigProvider.overrideWithValue(config)],
      child: const BkdashStaffApp(),
    ),
  );
}
