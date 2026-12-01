// Generates the Dart error catalogue from the pinned contract.
//
//   dart run tool/gen_error_codes.dart          # write the file
//   dart run tool/gen_error_codes.dart --check  # fail if it is stale
//
// The generated file is committed. CI runs `--check`, so a contract sync that
// forgets to regenerate the catalogue fails before a screen can show the wrong
// Arabic message.
import 'dart:convert';
import 'dart:io';

const _source = 'contracts/error-codes.json';
const _output = 'packages/l10n/lib/src/backend_error_codes.g.dart';

void main(List<String> args) {
  final check = args.contains('--check');
  final source = File(_source);
  if (!source.existsSync()) {
    stderr.writeln('missing $_source; run tool/sync_contract.dart first');
    exit(66);
  }

  final decoded = jsonDecode(source.readAsStringSync());
  if (decoded is! Map<String, Object?>) {
    stderr.writeln('$_source is not a JSON object');
    exit(65);
  }
  final version = decoded['contractVersion'];
  final codes = decoded['codes'];
  if (version is! String || version.isEmpty) {
    stderr.writeln('$_source has no contractVersion');
    exit(65);
  }
  if (codes is! Map<String, Object?> || codes.isEmpty) {
    stderr.writeln('$_source has no codes');
    exit(65);
  }

  final entries = <String, ({int status, String en, String ar})>{};
  for (final entry in codes.entries) {
    final value = entry.value;
    if (value is! Map<String, Object?>) {
      stderr.writeln('${entry.key} is not an object');
      exit(65);
    }
    final status = value['status'];
    final en = value['en'];
    final ar = value['ar'];
    if (status is! int || en is! String || ar is! String) {
      stderr.writeln('${entry.key} is missing status, en or ar');
      exit(65);
    }
    entries[entry.key] = (status: status, en: en, ar: ar);
  }

  final generated = _generate(version, entries);
  final output = File(_output);
  if (check) {
    if (!output.existsSync()) {
      stderr.writeln('$_output is missing; run dart run tool/gen_error_codes.dart');
      exit(1);
    }
    if (output.readAsStringSync() != generated) {
      stderr.writeln('$_output is stale; run dart run tool/gen_error_codes.dart');
      exit(1);
    }
    stdout.writeln('error catalogue check OK: ${entries.length} codes, contract $version');
    return;
  }

  output.parent.createSync(recursive: true);
  output.writeAsStringSync(generated);
  stdout.writeln('wrote ${entries.length} error codes from contract $version to $_output');
}

String _generate(String version, Map<String, ({int status, String en, String ar})> entries) {
  final codes = entries.keys.toList()..sort();
  final buffer = StringBuffer()
    ..writeln('// GENERATED CODE - DO NOT MODIFY BY HAND.')
    ..writeln('//')
    ..writeln('// Generated from `$_source` (contract $version) by')
    ..writeln('// `dart run tool/gen_error_codes.dart`.')
    ..writeln('// Run `dart run tool/gen_error_codes.dart --check` to verify it.')
    ..writeln('// ignore_for_file: lines_longer_than_80_chars')
    ..writeln()
    ..writeln('/// The contract version the catalogue was generated from.')
    ..writeln('const String backendErrorCodesContractVersion = ${_dartString(version)};')
    ..writeln()
    ..writeln('/// One row of the backend error catalogue.')
    ..writeln('class BackendErrorCode {')
    ..writeln('  const BackendErrorCode({')
    ..writeln('    required this.code,')
    ..writeln('    required this.status,')
    ..writeln('    required this.en,')
    ..writeln('    required this.ar,')
    ..writeln('  });')
    ..writeln()
    ..writeln('  /// The stable business code from the error envelope.')
    ..writeln('  final String code;')
    ..writeln()
    ..writeln('  /// The HTTP status the backend pairs with [code].')
    ..writeln('  final int status;')
    ..writeln()
    ..writeln('  /// The English message the backend would send.')
    ..writeln('  final String en;')
    ..writeln()
    ..writeln('  /// The Arabic message the backend would send.')
    ..writeln('  final String ar;')
    ..writeln('}')
    ..writeln()
    ..writeln('/// Every error code of the pinned backend contract, by wire code.')
    ..writeln(
      'const Map<String, BackendErrorCode> backendErrorCodes = '
      '<String, BackendErrorCode>{',
    );

  for (final code in codes) {
    final entry = entries[code]!;
    buffer
      ..writeln('  ${_dartString(code)}: BackendErrorCode(')
      ..writeln('    code: ${_dartString(code)},')
      ..writeln('    status: ${entry.status},')
      ..writeln('    en: ${_dartString(entry.en)},')
      ..writeln('    ar: ${_dartString(entry.ar)},')
      ..writeln('  ),');
  }

  buffer
    ..writeln('};')
    ..writeln()
    ..writeln('/// The catalogue entry for [code], or `null` when the server is')
    ..writeln('/// newer than the app. Unknown codes must render a generic message,')
    ..writeln('/// not crash the session.')
    ..writeln(
      'BackendErrorCode? backendErrorCodeFor(String code) => '
      'backendErrorCodes[code];',
    );
  return buffer.toString();
}

/// A Dart string literal for [value], including the quotes.
///
/// `jsonEncode` handles quotes, backslashes and control characters; the extra
/// `$` escape is required because Dart interpolates in string literals.
String _dartString(String value) => jsonEncode(value).replaceAll(r'$', r'\$');
