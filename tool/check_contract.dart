// Verifies the pinned contract bundle in `contracts/`.
//
//   dart run tool/check_contract.dart
//
// This runs in CI and on a developer machine without `../bkdash_backend`. It
// checks that:
//
//   * every file still matches the SHA-256 and byte count in the lock;
//   * the lock's contract version, counts and backend commit are coherent;
//   * every operation has an operationId, a 2xx response, tags, security and an
//     x-permission list, and every operationId is unique;
//   * every `$ref` resolves inside the document;
//   * every error code has a status, English text and Arabic text;
//   * the permission snapshot used by `packages/core` matches the pinned copy.
//
// It cannot check that the pinned files match the backend's current `main`; that
// is the job of `tool/sync_contract.dart` plus the backend's own generation
// check. The lock is what makes the frontend build reproducible.
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

const _contractDir = 'contracts';
const _permissionsFixture = 'packages/core/test/fixtures/backend-permissions.json';
const _requiredFiles = {'openapi.json', 'error-codes.json', 'permissions.json'};
const _httpMethods = {'get', 'post', 'put', 'patch', 'delete', 'head', 'options'};
const _successStatuses = {'200', '201', '202', '204'};

void main() {
  final failures = <String>[];
  final lockFile = File('$_contractDir/contract.lock.json');
  if (!lockFile.existsSync()) {
    stderr.writeln('missing ${lockFile.path}; run tool/sync_contract.dart');
    exit(66);
  }

  final lock = _readObject(lockFile, failures);
  final files = _map(lock['files']) ?? const <String, Object?>{};
  final missingFiles = _requiredFiles.difference(files.keys.toSet());
  if (missingFiles.isNotEmpty) {
    failures.add('lock does not describe ${missingFiles.join(', ')}');
  }
  for (final name in files.keys) {
    if (!_requiredFiles.contains(name)) {
      failures.add('lock describes an unexpected file: $name');
    }
  }

  for (final name in _requiredFiles) {
    final file = File('$_contractDir/$name');
    if (!file.existsSync()) {
      failures.add('missing ${file.path}');
      continue;
    }
    final entry = _map(files[name]);
    if (entry == null) continue;
    final bytes = file.readAsBytesSync();
    final expectedHash = entry['sha256'];
    final expectedBytes = entry['bytes'];
    final actualHash = sha256.convert(bytes).toString();
    if (expectedHash != actualHash) {
      failures.add(
        '$name: sha256 is $actualHash, lock says '
        '${expectedHash ?? '(missing)'}; run tool/sync_contract.dart',
      );
    }
    if (expectedBytes != bytes.length) {
      failures.add(
        '$name: ${bytes.length} bytes, lock says '
        '${expectedBytes ?? '(missing)'}',
      );
    }
  }

  final openapi = _readObject(File('$_contractDir/openapi.json'), failures);
  final errors = _readObject(File('$_contractDir/error-codes.json'), failures);
  final permissions = _readObject(File('$_contractDir/permissions.json'), failures);

  final contractVersion = lock['contractVersion'];
  if (contractVersion is! String || contractVersion.isEmpty) {
    failures.add('lock.contractVersion is missing');
  }
  final backendCommit = lock['backendCommit'];
  if (backendCommit is! String) {
    failures.add('lock.backendCommit is missing');
  } else if (backendCommit.isEmpty) {
    stderr.writeln('warning: the lock has no backend commit');
  }

  _checkOpenapi(openapi, lock, contractVersion, failures);
  _checkErrorCodes(errors, lock, contractVersion, failures);
  _checkPermissions(permissions, lock, contractVersion, failures);
  _checkFixture(permissions, failures);

  if (failures.isNotEmpty) {
    stderr.writeln('contract check FAILED: ${failures.length} problem(s)');
    for (final failure in failures) {
      stderr.writeln('  - $failure');
    }
    exit(1);
  }

  stdout.writeln(
    'contract check OK: ${lock['operationCount']} operations, '
    '${lock['errorCodeCount']} error codes, '
    '${lock['permissionCount']} permissions, '
    'contract ${lock['contractVersion']}',
  );
}

void _checkOpenapi(
  Map<String, Object?> openapi,
  Map<String, Object?> lock,
  Object? contractVersion,
  List<String> failures,
) {
  final info = _map(openapi['info']);
  if (info == null) {
    failures.add('openapi.json has no info object');
  } else if (info['version'] != contractVersion) {
    failures.add(
      'openapi info.version is ${info['version'] ?? '(missing)'}, '
      'lock says $contractVersion',
    );
  }

  final servers = openapi['servers'];
  if (servers is! List || servers.isEmpty) {
    failures.add('openapi.json has no servers');
  }

  final schemas = _map(_map(openapi['components'])?['schemas']);
  if (schemas == null || !schemas.containsKey('ErrorEnvelope')) {
    failures.add('openapi.json has no components.schemas.ErrorEnvelope');
  }

  final paths = _map(openapi['paths']);
  if (paths == null || paths.isEmpty) {
    failures.add('openapi.json has no paths');
    return;
  }
  if (paths.length != lock['pathCount']) {
    failures.add('openapi.json has ${paths.length} paths, lock says ${lock['pathCount']}');
  }

  final operationIds = <String>{};
  var operationCount = 0;
  for (final pathEntry in paths.entries) {
    final path = pathEntry.key;
    final methods = _map(pathEntry.value);
    if (methods == null) {
      failures.add('$path is not an object');
      continue;
    }
    for (final method in methods.keys.where(_httpMethods.contains)) {
      operationCount++;
      final operation = _map(methods[method]);
      if (operation == null) {
        failures.add('$method $path is not an object');
        continue;
      }
      final where = '$method $path';
      final operationId = operation['operationId'];
      if (operationId is! String || operationId.isEmpty) {
        failures.add('$where has no operationId');
      } else if (!operationIds.add(operationId)) {
        failures.add('$where repeats operationId $operationId');
      }

      final responses = _map(operation['responses']);
      if (responses == null || !responses.keys.any(_successStatuses.contains)) {
        failures.add('$where has no documented 2xx response');
      }

      final tags = operation['tags'];
      if (tags is! List || tags.isEmpty) {
        failures.add('$where has no tags');
      }

      final security = operation['security'];
      if (security is! List) {
        failures.add('$where has no security array');
      }

      final permission = operation['x-permission'];
      if (permission is! List || permission.any((value) => value is! String)) {
        failures.add('$where has no x-permission list of strings');
      }
    }
  }

  if (operationCount != lock['operationCount']) {
    failures.add(
      'openapi.json has $operationCount operations, '
      'lock says ${lock['operationCount']}',
    );
  }

  _checkRefs(openapi, openapi, failures, '#');
}

void _checkRefs(Object? node, Map<String, Object?> root, List<String> failures, String path) {
  if (node is Map<String, Object?>) {
    final ref = node[r'$ref'];
    if (ref is String) {
      if (!ref.startsWith('#/')) {
        failures.add('$path: external \$ref $ref');
      } else {
        Object? target = root;
        for (final rawPart in ref.substring(2).split('/')) {
          final part = rawPart.replaceAll('~1', '/').replaceAll('~0', '~');
          if (target is Map<String, Object?> && target.containsKey(part)) {
            target = target[part];
          } else {
            failures.add('$path: dangling \$ref $ref');
            break;
          }
        }
      }
    }
    for (final entry in node.entries) {
      if (entry.key == r'$ref') continue;
      _checkRefs(entry.value, root, failures, '$path/${entry.key}');
    }
  } else if (node is List) {
    for (var index = 0; index < node.length; index++) {
      _checkRefs(node[index], root, failures, '$path/$index');
    }
  }
}

void _checkErrorCodes(
  Map<String, Object?> errors,
  Map<String, Object?> lock,
  Object? contractVersion,
  List<String> failures,
) {
  if (errors['contractVersion'] != contractVersion) {
    failures.add(
      'error-codes contractVersion is '
      '${errors['contractVersion'] ?? '(missing)'}, lock says $contractVersion',
    );
  }
  final codes = _map(errors['codes']);
  if (codes == null || codes.isEmpty) {
    failures.add('error-codes.json has no codes');
    return;
  }
  if (codes.length != lock['errorCodeCount']) {
    failures.add(
      'error-codes.json has ${codes.length} codes, '
      'lock says ${lock['errorCodeCount']}',
    );
  }
  for (final entry in codes.entries) {
    final code = _map(entry.value);
    if (code == null) {
      failures.add('error code ${entry.key} is not an object');
      continue;
    }
    if (code['status'] is! int) {
      failures.add('error code ${entry.key} has no integer status');
    }
    for (final language in ['en', 'ar']) {
      final text = code[language];
      if (text is! String || text.trim().isEmpty) {
        failures.add('error code ${entry.key} has no $language text');
      }
    }
  }
}

void _checkPermissions(
  Map<String, Object?> permissions,
  Map<String, Object?> lock,
  Object? contractVersion,
  List<String> failures,
) {
  if (permissions['contractVersion'] != contractVersion) {
    failures.add(
      'permissions contractVersion is '
      '${permissions['contractVersion'] ?? '(missing)'}, '
      'lock says $contractVersion',
    );
  }
  final modules = _map(permissions['modules']);
  final flat = permissions['permissions'];
  if (modules == null || modules.isEmpty) {
    failures.add('permissions.json has no modules');
  }
  if (flat is! List || flat.any((value) => value is! String)) {
    failures.add('permissions.json has no permission list of strings');
    return;
  }
  final values = flat.cast<String>();
  if (values.length != values.toSet().length) {
    failures.add('permissions.json contains duplicates');
  }
  if (values.length != lock['permissionCount']) {
    failures.add(
      'permissions.json has ${values.length} permissions, '
      'lock says ${lock['permissionCount']}',
    );
  }
  if (permissions['sourceCommit'] != lock['backendCommit']) {
    failures.add(
      'permissions sourceCommit is '
      '${permissions['sourceCommit'] ?? '(missing)'}, '
      'lock says ${lock['backendCommit']}',
    );
  }
  if (modules != null) {
    final fromModules = [
      for (final entries in modules.values)
        if (entries is List) ...entries.whereType<String>(),
    ]..sort();
    final sortedValues = [...values]..sort();
    if (!_sameList(fromModules, sortedValues)) {
      failures.add('permissions.json modules and flat list disagree');
    }
  }
}

void _checkFixture(Map<String, Object?> permissions, List<String> failures) {
  final fixtureFile = File(_permissionsFixture);
  if (!fixtureFile.existsSync()) {
    failures.add('missing $_permissionsFixture');
    return;
  }
  final fixture = _readObject(fixtureFile, failures);
  if (fixture['sourceCommit'] != permissions['sourceCommit']) {
    failures.add(
      '$_permissionsFixture is from ${fixture['sourceCommit'] ?? '(missing)'}, '
      'the pinned contract is from ${permissions['sourceCommit'] ?? '(missing)'}',
    );
  }
  if (!_sameJson(fixture['modules'], permissions['modules'])) {
    failures.add('$_permissionsFixture modules differ from the pinned contract');
  }
  if (!_sameJson(fixture['permissions'], permissions['permissions'])) {
    failures.add('$_permissionsFixture permissions differ from the pinned contract');
  }
}

bool _sameList(List<String> left, List<String> right) {
  if (left.length != right.length) return false;
  for (var index = 0; index < left.length; index++) {
    if (left[index] != right[index]) return false;
  }
  return true;
}

bool _sameJson(Object? left, Object? right) => jsonEncode(left) == jsonEncode(right);

Map<String, Object?> _readObject(File file, List<String> failures) {
  if (!file.existsSync()) {
    failures.add('missing ${file.path}');
    return const <String, Object?>{};
  }
  try {
    final value = jsonDecode(file.readAsStringSync());
    if (value is Map<String, Object?>) return value;
    failures.add('${file.path} is not a JSON object');
  } on FormatException catch (error) {
    failures.add('${file.path} is not valid JSON: ${error.message}');
  }
  return const <String, Object?>{};
}

Map<String, Object?>? _map(Object? value) => value is Map<String, Object?> ? value : null;
