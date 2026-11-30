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
import 'dart:convert';
import 'dart:io';

void main(List<String> args) {
  final backend = args.isEmpty ? '../bkdash_backend' : args.first;
  final source = File('$backend/libs/common/src/permissions.ts');
  if (!source.existsSync()) {
    stderr.writeln('backend catalogue not found: ${source.path}');
    stderr.writeln('usage: dart run tool/sync_permissions.dart [path-to-bkdash_backend]');
    exitCode = 66;
    return;
  }

  final text = source.readAsStringSync();
  final body = _section(text, 'export const PERMISSIONS = {', '} as const;');
  final modules = <String, List<String>>{};
  for (final match in RegExp(r'(\w+): \[(.*?)\]', dotAll: true).allMatches(body)) {
    modules[match.group(1)!] = RegExp(r"'([a-z:-]+)'")
        .allMatches(match.group(2)!)
        .map((m) => m.group(1)!)
        .toList();
  }
  final permissions = [for (final entries in modules.values) ...entries]..sort();

  if (permissions.isEmpty) {
    stderr.writeln('no permission found in ${source.path}; the file changed shape?');
    exitCode = 65;
    return;
  }

  final commit = _gitCommit(backend);
  final fixture = {
    '_comment':
        'Snapshot of the backend permission catalogue; regenerate with '
        'tool/sync_permissions.dart after the backend adds one.',
    'source': 'bkdash_backend/libs/common/src/permissions.ts',
    'sourceCommit': commit,
    'modules': modules,
    'permissions': permissions,
  };

  const out = 'packages/core/test/fixtures/backend-permissions.json';
  Directory(File(out).parent.path).createSync(recursive: true);
  File(out).writeAsStringSync('${const JsonEncoder.withIndent('  ').convert(fixture)}\n');
  stdout.writeln(
    'wrote ${permissions.length} permissions from ${commit.isEmpty ? 'unknown' : commit}',
  );
}

String _section(String text, String start, String end) {
  final from = text.indexOf(start);
  final to = text.indexOf(end, from);
  if (from < 0 || to < 0) return '';
  return text.substring(from + start.length, to);
}

String _gitCommit(String backend) {
  try {
    final result = Process.runSync('git', ['-C', backend, 'rev-parse', '--short', 'HEAD']);
    return result.exitCode == 0 ? (result.stdout as String).trim() : '';
  } on ProcessException {
    return '';
  }
}
