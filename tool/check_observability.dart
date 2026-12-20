// Fails when a release build would ship without a working crash reporter.
//
//   dart run tool/check_observability.dart
//
// The check reads the composition roots, because that is where the decision
// lives: both apps must install the global error handlers and build their logger
// from FirebaseCrashReporter through CrashReporterLogger. A release build also
// has to be the one the workflows build, so the CI and release commands are
// checked too.
import 'dart:io';

var _failures = 0;

void main() {
  for (final String app in <String>['customer', 'staff']) {
    final String main = _read('apps/$app/lib/main.dart');
    final String providers = _read('apps/$app/lib/app/providers.dart');

    _require(
      main,
      'installErrorHandlers(container.read(loggerProvider))',
      '$app: main does not install the global error handlers on the app logger',
    );
    _require(
      providers,
      'FirebaseCrashReporter()',
      '$app: providers do not construct the Crashlytics reporter',
    );
    _require(
      providers,
      'CrashReporterLogger(',
      '$app: the logger chain does not send breadcrumbs to the crash reporter',
    );
    _require(
      providers,
      'FanoutLogger(',
      '$app: the logger is not a fan-out of console and crash reporter',
    );
    _require(
      providers,
      'kReleaseMode',
      '$app: the crash reporter is not guarded for release builds',
    );
    _require(
      main,
      'Firebase.initializeApp()',
      '$app: Firebase is not initialised before the reporter is installed',
    );
  }

  final String ci = _read('.github/workflows/ci.yml');
  final String release = _read('.github/workflows/release.yml');
  _require(ci, 'dart run tool/check_observability.dart', 'CI does not run this check');
  _require(ci, 'flutter build apk --release --flavor dev', 'CI does not build a release APK');
  _require(
    release,
    'flutter build apk --release --flavor prod',
    'the release workflow does not build a release APK',
  );

  if (_failures > 0) {
    stderr.writeln('observability check FAILED: $_failures problem(s)');
    exitCode = 1;
    return;
  }
  stdout.writeln(
    'observability check passed: both apps install Crashlytics and global error handlers',
  );
}

String _read(String path) {
  final File file = File(path);
  if (!file.existsSync()) {
    _fail('required file is missing: $path');
    return '';
  }
  return file.readAsStringSync();
}

void _require(String source, String needle, String message) {
  if (!source.contains(needle)) _fail(message);
}

void _fail(String message) {
  _failures++;
  stderr.writeln('  - $message');
}
