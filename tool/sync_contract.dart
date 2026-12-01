// Copies the backend's generated contract into the frontend repository.
//
//   dart run tool/sync_contract.dart [path-to-bkdash_backend]
//
// The backend stays the source of truth. This command pins the three generated
// artefacts the frontend needs at a known backend commit:
//
//   contracts/openapi.json       every path, request, response and permission
//   contracts/error-codes.json   code -> HTTP status, English and Arabic text
//   contracts/permissions.json   the permission catalogue, grouped by module
//
// `contracts/contract.lock.json` records the commit, the contract version,
// counts and a SHA-256 for each file. `tool/check_contract.dart` verifies it in
// CI, so a frontend checkout never needs `../bkdash_backend`.
//
// Do not edit the files under `contracts/` by hand. Change the backend, run
// `npm run openapi:generate` and `npm run errors:generate` there, bump the
// contract version when the change is not purely additive, then run this
// command and commit the result.
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

import 'src/permission_catalogue.dart';

const _contractDir = 'contracts';
const _openapiSource = 'docs/openapi/openapi.json';
const _errorsSource = 'docs/openapi/error-codes.json';
const _permissionsFixture = 'packages/core/test/fixtures/backend-permissions.json';

void main(List<String> args) {
  final backend = args.isEmpty ? '../bkdash_backend' : args.first;
  final openapiSource = File('$backend/$_openapiSource');
  final errorsSource = File('$backend/$_errorsSource');

  for (final source in [openapiSource, errorsSource]) {
    if (!source.existsSync()) {
      stderr.writeln('contract source not found: ${source.path}');
      stderr.writeln('usage: dart run tool/sync_contract.dart [path-to-bkdash_backend]');
      exitCode = 66;
      return;
    }
  }

  final PermissionCatalogue permissions;
  try {
    permissions = readPermissionCatalogue(backend);
  } on FileSystemException catch (error) {
    stderr.writeln('backend permission catalogue not found: ${error.path}');
    exitCode = 66;
    return;
  } on FormatException catch (error) {
    stderr.writeln(error.message);
    exitCode = 65;
    return;
  }

  final openapiBytes = openapiSource.readAsBytesSync();
  final errorsBytes = errorsSource.readAsBytesSync();
  final openapi = _decode(openapiBytes, openapiSource.path);
  final errors = _decode(errorsBytes, errorsSource.path);

  final contractVersion = errors['contractVersion'];
  final openapiVersion = _map(openapi['info'])?['version'];
  if (contractVersion is! String || contractVersion.isEmpty) {
    stderr.writeln('${errorsSource.path} has no contractVersion');
    exitCode = 65;
    return;
  }
  if (openapiVersion != contractVersion) {
    stderr.writeln(
      'contract versions disagree: openapi ${openapiVersion ?? '(missing)'} '
      'vs error catalogue $contractVersion',
    );
    exitCode = 65;
    return;
  }

  final paths = _map(openapi['paths']) ?? const <String, Object?>{};
  final codes = _map(errors['codes']) ?? const <String, Object?>{};
  final operationCount = paths.values.fold<int>(0, (total, path) {
    final methods = _map(path) ?? const <String, Object?>{};
    return total + methods.keys.where(_httpMethods.contains).length;
  });

  final permissionsJson = permissions.toJson(
    comment:
        'Pinned copy of the backend permission catalogue; regenerate with '
        'tool/sync_contract.dart, never by hand.',
  )..['contractVersion'] = contractVersion;
  final permissionsBytes = utf8.encode(
    '${const JsonEncoder.withIndent('  ').convert(permissionsJson)}\n',
  );

  Directory(_contractDir).createSync(recursive: true);
  File('$_contractDir/openapi.json').writeAsBytesSync(openapiBytes);
  File('$_contractDir/error-codes.json').writeAsBytesSync(errorsBytes);
  File('$_contractDir/permissions.json').writeAsBytesSync(permissionsBytes);

  // Keep the existing permission test fixture identical to the pinned copy.
  // The test runs from `packages/core`, so it cannot read `contracts/` without
  // walking up the repository; a committed fixture is simpler and explicit.
  Directory(File(_permissionsFixture).parent.path).createSync(recursive: true);
  File(_permissionsFixture).writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(permissions.toJson(comment: 'Snapshot of the backend permission catalogue; regenerate with '
        'tool/sync_permissions.dart after the backend adds one.'))}\n',
  );

  final lock = <String, Object?>{
    'backendCommit': permissions.sourceCommit,
    'contractVersion': contractVersion,
    'pathCount': paths.length,
    'operationCount': operationCount,
    'errorCodeCount': codes.length,
    'permissionCount': permissions.permissions.length,
    'files': {
      'openapi.json': _fileEntry(openapiBytes),
      'error-codes.json': _fileEntry(errorsBytes),
      'permissions.json': _fileEntry(permissionsBytes),
    },
  };
  File('$_contractDir/contract.lock.json')
      .writeAsStringSync('${const JsonEncoder.withIndent('  ').convert(lock)}\n');

  stdout.writeln(
    'pinned contract $contractVersion from '
    '${permissions.sourceCommit.isEmpty ? 'an unknown commit' : permissions.sourceCommit}: '
    '$operationCount operations, ${codes.length} error codes, '
    '${permissions.permissions.length} permissions',
  );
}

const _httpMethods = {'get', 'post', 'put', 'patch', 'delete', 'head', 'options'};

Map<String, Object?> _decode(List<int> bytes, String path) {
  final value = jsonDecode(utf8.decode(bytes));
  if (value is Map<String, Object?>) return value;
  stderr.writeln('$path is not a JSON object');
  exit(65);
}

Map<String, Object?>? _map(Object? value) => value is Map<String, Object?> ? value : null;

Map<String, Object?> _fileEntry(List<int> bytes) => {
  'sha256': sha256.convert(bytes).toString(),
  'bytes': bytes.length,
};
