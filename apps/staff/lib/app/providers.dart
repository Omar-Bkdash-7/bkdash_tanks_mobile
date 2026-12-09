import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_observability/bkdash_observability.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The build-time configuration, injected once at the root.
///
/// A default is deliberately absent: a scope that forgot the override fails
/// here, at startup, instead of inventing an origin.
final appConfigProvider = Provider<AppConfig>((ref) {
  throw UnimplementedError('appConfigProvider must be overridden with the build configuration');
});

/// The app's log sink. The console sink is silent outside a debug build; the
/// crash-reporter sink joins it when the staff app composes P2.7's fan-out.
final loggerProvider = Provider<BkdashLogger>((ref) => ConsoleLogSink());
