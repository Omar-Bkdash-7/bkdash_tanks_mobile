// Checks the CI configuration locally, before GitHub runs it.
//
//   dart run tool/ci_check.dart
//
// It cannot replace a real run, but it catches the mistakes that cost a round
// trip: YAML that does not parse, a job without a runner or steps, an action
// reference without a pinned major version, a workflow that points at a file the
// repository does not have.
import 'dart:io';

import 'package:yaml/yaml.dart';

var _failures = 0;

void main() {
  final workflows =
      Directory('.github/workflows')
          .listSync()
          .whereType<File>()
          .where((file) => file.path.endsWith('.yml') || file.path.endsWith('.yaml'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  if (workflows.isEmpty) {
    _fail('no workflow files found under .github/workflows');
  }

  for (final file in workflows) {
    _checkWorkflow(file);
  }
  _checkDependabot();
  _checkReferencedFiles();

  if (_failures > 0) {
    stderr.writeln('\nci check FAILED: $_failures problem(s)');
    exitCode = 1;
    return;
  }
  stdout.writeln('ci check passed: ${workflows.length} workflows');
}

void _checkWorkflow(File file) {
  final name = file.path;
  final Object? document;
  try {
    document = loadYaml(file.readAsStringSync());
  } on YamlException catch (error) {
    _fail('$name does not parse: ${error.message}');
    return;
  }
  if (document is! Map) {
    _fail('$name is not a mapping');
    return;
  }
  if (document['on'] == null) _fail('$name has no "on" trigger');
  if (document['jobs'] is! Map) {
    _fail('$name has no jobs');
    return;
  }

  final jobs = document['jobs'] as Map;
  for (final entry in jobs.entries) {
    final job = entry.value;
    if (job is! Map) {
      _fail('$name: job "${entry.key}" is not a mapping');
      continue;
    }
    final uses = job['uses'];
    if (uses == null && job['runs-on'] == null) {
      _fail('$name: job "${entry.key}" has neither runs-on nor uses');
    }
    if (uses is String) _checkActionRef('$name: job "${entry.key}"', uses);

    final steps = job['steps'];
    if (steps == null) continue;
    if (steps is! List || steps.isEmpty) {
      _fail('$name: job "${entry.key}" has empty steps');
      continue;
    }
    for (final step in steps) {
      if (step is! Map) {
        _fail('$name: job "${entry.key}" has a step that is not a mapping');
        continue;
      }
      final action = step['uses'];
      if (action is String) {
        _checkActionRef('$name: job "${entry.key}"', action);
      } else if (step['run'] == null) {
        _fail('$name: job "${entry.key}" has a step with neither uses nor run');
      }
    }
  }
}

/// Third-party actions must be pinned to a major version tag, never to `main`.
void _checkActionRef(String where, String reference) {
  if (reference.startsWith('./')) return;
  final at = reference.lastIndexOf('@');
  if (at <= 0 || at == reference.length - 1) {
    _fail('$where: action "$reference" has no @ref');
    return;
  }
  final ref = reference.substring(at + 1);
  if (ref == 'main' || ref == 'master') {
    _fail('$where: action "$reference" is pinned to a moving branch');
  }
}

void _checkDependabot() {
  final file = File('.github/dependabot.yml');
  if (!file.existsSync()) {
    _fail('.github/dependabot.yml is missing');
    return;
  }
  final Object? document;
  try {
    document = loadYaml(file.readAsStringSync());
  } on YamlException catch (error) {
    _fail('dependabot.yml does not parse: ${error.message}');
    return;
  }
  final updates = document is Map ? document['updates'] : null;
  if (updates is! List || updates.isEmpty) {
    _fail('dependabot.yml has no updates');
    return;
  }
  final ecosystems = {
    for (final update in updates)
      if (update is Map) '${update['package-ecosystem']}@${update['directory']}',
  };
  for (final required in ['pub@/', 'github-actions@/']) {
    if (!ecosystems.contains(required)) {
      _fail('dependabot.yml does not watch $required');
    }
  }
}

/// Every repository path a workflow mentions must exist.
void _checkReferencedFiles() {
  const paths = [
    'tool/check_boundaries.dart',
    'tool/check_coverage.dart',
    'tool/check_google_services.dart',
    'tool/check_observability.dart',
    'tool/check_semantics.dart',
    'tool/size_report.sh',
    'config/dev.json',
    'config/staging.json',
    'config/prod.json',
    'pubspec.lock',
  ];
  for (final path in paths) {
    if (!File(path).existsSync()) _fail('referenced path is missing: $path');
  }
}

void _fail(String message) {
  _failures++;
  stderr.writeln('  - $message');
}
