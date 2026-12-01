// Shared reader for the backend permission catalogue.
//
// The backend keeps the catalogue in TypeScript (`libs/common/src/permissions.ts`)
// and the frontend keeps a pinned JSON copy in `contracts/permissions.json`.
// Both `tool/sync_permissions.dart` and `tool/sync_contract.dart` use this file
// so the two snapshots cannot be parsed differently.
import 'dart:io';

/// The backend permission catalogue, grouped by the module the backend uses.
class PermissionCatalogue {
  const PermissionCatalogue({
    required this.modules,
    required this.permissions,
    required this.sourceCommit,
  });

  final Map<String, List<String>> modules;

  /// Every permission, flat and sorted, e.g. `audit:read`, `sales:write`.
  final List<String> permissions;

  /// The backend commit the catalogue was read from, or empty outside git.
  final String sourceCommit;

  Map<String, Object?> toJson({String? comment}) => {
    '_comment': ?comment,
    'source': 'bkdash_backend/libs/common/src/permissions.ts',
    'sourceCommit': sourceCommit,
    'modules': modules,
    'permissions': permissions,
  };
}

/// Reads and validates the catalogue from a sibling backend checkout.
///
/// Throws [FileSystemException] when the file is missing and [FormatException]
/// when its shape is not the one the parser understands.
PermissionCatalogue readPermissionCatalogue(String backend) {
  final source = File('$backend/libs/common/src/permissions.ts');
  if (!source.existsSync()) {
    throw FileSystemException('backend permission catalogue not found', source.path);
  }

  final text = source.readAsStringSync();
  final body = _section(text, 'export const PERMISSIONS = {', '} as const;');
  final modules = <String, List<String>>{};
  for (final match in RegExp(r'(\w+): \[(.*?)\]', dotAll: true).allMatches(body)) {
    modules[match.group(1)!] = RegExp(r"'([a-z:-]+)'")
        .allMatches(match.group(2)!)
        .map((match) => match.group(1)!)
        .toList();
  }

  final permissions = [for (final entries in modules.values) ...entries]..sort();
  if (permissions.isEmpty) {
    throw FormatException('no permission found in ${source.path}; the file changed shape?');
  }
  if (permissions.length != permissions.toSet().length) {
    throw FormatException('duplicate permission in ${source.path}');
  }

  return PermissionCatalogue(
    modules: modules,
    permissions: permissions,
    sourceCommit: gitCommit(backend),
  );
}

String _section(String text, String start, String end) {
  final from = text.indexOf(start);
  final to = text.indexOf(end, from);
  if (from < 0 || to < 0) return '';
  return text.substring(from + start.length, to);
}

/// The short HEAD of the backend checkout, or an empty string when it is not a
/// git work tree (for example a source archive).
String gitCommit(String backend) {
  try {
    final result = Process.runSync('git', ['-C', backend, 'rev-parse', '--short', 'HEAD']);
    return result.exitCode == 0 ? (result.stdout as String).trim() : '';
  } on ProcessException {
    return '';
  }
}
