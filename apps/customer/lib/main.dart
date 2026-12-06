import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';

/// The configuration is compiled in: a build that forgot
/// `--dart-define-from-file=config/<environment>.json` fails here, before any
/// screen exists.
void main() {
  runApp(ProviderScope(child: BkdashCustomerApp(config: AppConfig.fromEnvironment())));
}
