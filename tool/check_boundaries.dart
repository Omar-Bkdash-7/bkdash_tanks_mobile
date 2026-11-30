/// The dependency table of `docs/platform/docs/design/02-architecture.md`,
/// enforced: run `dart run tool/check_boundaries.dart` (the pre-commit hook and
/// CI run it too). Exit code 1 means an import that the architecture forbids
/// would compile.
///
/// It reads the resolved graph (`dart pub deps --json`) instead of parsing
/// pubspec files, so a `dependency_overrides`, a workspace member or a
/// transitive path dependency cannot slip past it.
library;

import 'dart:convert';
import 'dart:io';

/// The workspace members the table below covers.
const Set<String> _workspace = {
  'bkdash_core',
  'bkdash_money',
  'bkdash_l10n',
  'bkdash_observability',
  'bkdash_api_client',
  'bkdash_auth',
  'bkdash_data_cache',
  'bkdash_design_system',
  'bkdash_testing',
  'bkdash_customer',
  'bkdash_staff',
};

/// The two apps: they may depend on any package, never on each other.
const Set<String> _apps = {'bkdash_customer', 'bkdash_staff'};

/// Test-only packages (`dev_dependencies`): they may use anything.
const Set<String> _testOnly = {'bkdash_testing'};

/// Package → the packages it may depend on. `bkdash_testing` is test-only and
/// may use anything.
const Map<String, Set<String>> _allowed = {
  'bkdash_core': {},
  'bkdash_money': {},
  'bkdash_l10n': {'bkdash_core', 'bkdash_money'},
  'bkdash_observability': {'bkdash_core', 'bkdash_money'},
  'bkdash_api_client': {'bkdash_core', 'bkdash_money', 'bkdash_observability'},
  'bkdash_auth': {'bkdash_core', 'bkdash_api_client', 'bkdash_observability'},
  'bkdash_data_cache': {'bkdash_core', 'bkdash_money'},
  'bkdash_design_system': {'bkdash_core', 'bkdash_money', 'bkdash_l10n'},
};

void main() {
  final result = Process.runSync(Platform.resolvedExecutable, ['pub', 'deps', '--json']);
  if (result.exitCode != 0) {
    stderr
      ..writeln('boundary check: `dart pub deps --json` failed')
      ..writeln(result.stdout)
      ..writeln(result.stderr);
    exit(2);
  }

  final doc = jsonDecode(result.stdout as String) as Map<String, dynamic>;
  final packages = (doc['packages'] as List).cast<Map<String, dynamic>>();
  final present = {for (final p in packages) p['name'] as String: p};

  final problems = <String>[];

  // A workspace member with no rule is a package the table forgot. The apps
  // and the test-only package are covered by their own rules above.
  for (final name in _workspace) {
    if (_allowed.containsKey(name) || _apps.contains(name) || _testOnly.contains(name)) {
      continue;
    }
    problems.add('$name: no rule in _allowed (add one before adding the package)');
  }

  for (final name in [..._allowed.keys, ..._apps]) {
    final member = present[name];
    if (member == null) {
      problems.add('$name: declared in the rule table but not resolved by `dart pub deps`');
      continue;
    }
    final dependencies = (member['dependencies'] as List).cast<String>();
    for (final dependency in dependencies) {
      if (dependency == name || !_workspace.contains(dependency)) continue;
      if (!_mayDependOn(name, dependency)) {
        final allowed = _allowed[name];
        final rule = _apps.contains(name)
            ? 'any package, but never the other app'
            : (allowed == null || allowed.isEmpty ? 'nothing' : allowed.join(', '));
        problems.add('$name → $dependency (allowed: $rule)');
      }
    }
  }

  if (problems.isEmpty) {
    stdout.writeln('boundary check passed: ${_workspace.length} workspace packages, table honored');
    return;
  }

  stderr.writeln('boundary check FAILED:');
  for (final problem in problems) {
    stderr.writeln('  - $problem');
  }
  exit(1);
}

bool _mayDependOn(String package, String dependency) {
  if (_testOnly.contains(package)) return true;
  if (_apps.contains(package)) return !_apps.contains(dependency);
  return _allowed[package]!.contains(dependency);
}
