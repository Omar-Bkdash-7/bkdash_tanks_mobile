// Regenerates `packages/core/test/fixtures/backend-permissions.json` from the
// backend's own catalogue, so the app's enum is compared with the server instead
// of with a second copy of the same list.
//
//   dart run tool/sync_permissions.dart [path-to-bkdash_backend]
//
// Run it when the backend adds or renames a permission, then update
// `packages/core/lib/src/permissions/permission.dart` until the test
// `permissions_test.dart` is green again. The backend is a sibling checkout; CI
// reads the committed snapshot instead, so a run without the backend is fine.
//
// Prefer `dart run tool/sync_contract.dart`: it refreshes this fixture and the
// pinned `contracts/` bundle together.
import 'dart:convert';
import 'dart:io';

import 'src/permission_catalogue.dart';

void main(List<String> args) {
  final backend = args.isEmpty ? '../bkdash_backend' : args.first;

  try {
    final catalogue = readPermissionCatalogue(backend);
    const out = 'packages/core/test/fixtures/backend-permissions.json';
    final fixture = catalogue.toJson(
      comment:
          'Snapshot of the backend permission catalogue; regenerate with '
          'tool/sync_permissions.dart after the backend adds one.',
    );

    Directory(File(out).parent.path).createSync(recursive: true);
    File(out).writeAsStringSync('${const JsonEncoder.withIndent('  ').convert(fixture)}\n');
    stdout.writeln(
      'wrote ${catalogue.permissions.length} permissions from '
      '${catalogue.sourceCommit.isEmpty ? 'unknown' : catalogue.sourceCommit}',
    );
  } on FileSystemException catch (error) {
    stderr.writeln('backend catalogue not found: ${error.path}');
    stderr.writeln('usage: dart run tool/sync_permissions.dart [path-to-bkdash_backend]');
    exitCode = 66;
  } on FormatException catch (error) {
    stderr.writeln(error.message);
    exitCode = 65;
  }
}
