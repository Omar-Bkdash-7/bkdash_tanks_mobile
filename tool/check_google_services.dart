/// Verifies that each app's `google-services.json` covers every flavour's
/// Android application id.
///
///   dart run tool/check_google_services.dart [--app customer|staff]
///
/// The Google Services Gradle plugin fails with a terse "No matching client
/// found" when the file only registers the production id. CI writes the files
/// from secrets and runs this first, so a missing dev/staging client is named
/// before Gradle starts.
library;

import 'dart:convert';
import 'dart:io';

/// The application ids each app's Product Flavors produce.
///
/// The suffix comes from `applicationIdSuffix` in `android/app/build.gradle.kts`
/// (`dev` → `.dev`, `staging` → `.staging`); the production flavour has none.
const Map<String, List<String>> _applicationIds = {
  'customer': [
    'com.bkdash.tanks.customer',
    'com.bkdash.tanks.customer.dev',
    'com.bkdash.tanks.customer.staging',
  ],
  'staff': [
    'com.bkdash.tanks.staff',
    'com.bkdash.tanks.staff.dev',
    'com.bkdash.tanks.staff.staging',
  ],
};

void main(List<String> arguments) {
  final selected = _selectedApp(arguments);
  if (selected == null) {
    stderr.writeln('usage: dart run tool/check_google_services.dart [--app customer|staff]');
    exit(64);
  }

  final failures = <String>[];
  String? projectId;
  for (final app in selected) {
    final path = 'apps/$app/android/app/google-services.json';
    final file = File(path);
    if (!file.existsSync()) {
      failures.add('$path is missing (write it from the repository secret first)');
      continue;
    }

    final Map<String, Object?> document;
    try {
      document = switch (jsonDecode(file.readAsStringSync())) {
        final Map<String, Object?> value => value,
        _ => throw const FormatException('the root is not a JSON object'),
      };
    } on FormatException catch (error) {
      failures.add('$path is not valid JSON: ${error.message}');
      continue;
    }

    final project = _map(document['project_info']);
    final id = project?['project_id'];
    if (id is! String || id.isEmpty) {
      failures.add('$path has no project_info.project_id');
    } else if (projectId == null) {
      projectId = id;
    } else if (projectId != id) {
      failures.add('$path belongs to project "$id", the other app to "$projectId"');
    }

    final packages = <String>{};
    for (final client in _list(document['client'])) {
      final info = _map(_map(client)?['client_info']);
      final android = _map(info?['android_client_info']);
      final packageName = android?['package_name'];
      if (packageName is String) packages.add(packageName);
    }

    final missing = _applicationIds[app]!.where((id) => !packages.contains(id)).toList();
    if (missing.isNotEmpty) {
      failures.add(
        '$path has no client for ${missing.join(', ')}. '
        'Register the application ids in Firebase and download the file again.',
      );
    }
  }

  if (failures.isNotEmpty) {
    stderr.writeln('Firebase configuration check FAILED:');
    for (final failure in failures) {
      stderr.writeln('  - $failure');
    }
    exit(1);
  }

  stdout.writeln(
    'Firebase configuration OK: ${selected.length} app(s), all flavour application ids registered'
    '${projectId == null ? '' : ' in project $projectId'}.',
  );
}

/// The apps to check, defaulting to both.
Set<String>? _selectedApp(List<String> arguments) {
  if (arguments.isEmpty) return _applicationIds.keys.toSet();
  if (arguments.length == 2 && arguments.first == '--app') {
    final app = arguments.last;
    return _applicationIds.containsKey(app) ? {app} : null;
  }
  return null;
}

Map<String, Object?>? _map(Object? value) => value is Map<String, Object?> ? value : null;

List<Object?> _list(Object? value) => value is List<Object?> ? value : const [];
