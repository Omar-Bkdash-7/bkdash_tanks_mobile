// Fails when a money path uses a binary float.
//
// Dart has no custom-analyzer-plugin step in this workspace, so the rule the
// design asks the analyzer for (design/05: "No `double` anywhere in money paths
// (analyzer rule + CI grep)") is enforced here, as the cheapest thing that
// actually fails a pull request:
//
//   * the `double` type, `toDouble()`, and a `1.5` style literal;
//   * in the money and core packages, where every number becomes a document
//     amount.
//
//   dart run tool/check_no_double.dart [package ...]
//
// Comments are stripped first: a doc comment is allowed to explain why a
// `double` must never be used.
import 'dart:io';

const List<String> _defaultPackages = ['packages/money', 'packages/core'];

final RegExp _doubleType = RegExp(r'\bdouble\b');
final RegExp _toDouble = RegExp(r'\btoDouble\s*\(');
final RegExp _floatLiteral = RegExp(r'(?<![\w.])\d+\.\d+(?![\w.])');
final RegExp _blockComment = RegExp(r'/\*.*?\*/', dotAll: true);

void main(List<String> args) {
  final packages = args.isEmpty ? _defaultPackages : args;
  final violations = <String>[];

  for (final package in packages) {
    final lib = Directory('$package/lib');
    if (!lib.existsSync()) {
      stderr.writeln('no $package/lib — wrong working directory?');
      exitCode = 66;
      return;
    }
    for (final file in lib.listSync(recursive: true).whereType<File>()) {
      if (!file.path.endsWith('.dart')) continue;
      final lines = file.readAsStringSync().replaceAll(_blockComment, '').split('\n');
      for (var index = 0; index < lines.length; index++) {
        final code = _stripLineComment(lines[index]);
        final reasons = [
          if (_doubleType.hasMatch(code)) 'double',
          if (_toDouble.hasMatch(code)) 'toDouble()',
          if (_floatLiteral.hasMatch(code)) 'a float literal',
        ];
        if (reasons.isNotEmpty) {
          violations.add('${file.path}:${index + 1}: ${reasons.join(', ')}');
        }
      }
    }
  }

  if (violations.isEmpty) {
    stdout.writeln('no-double check passed: ${packages.join(', ')} keep every number in a Decimal');
    return;
  }

  stderr.writeln('binary floats in a money path:');
  for (final violation in violations) {
    stderr.writeln('  $violation');
  }
  stderr.writeln(
    'Use Decimal (package:bkdash_money) — a double loses cents before rounding can help.',
  );
  exitCode = 1;
}

/// Drops a trailing `//` comment. Good enough for this scan: a `//` inside a
/// string literal would only ever hide a violation, never invent one.
String _stripLineComment(String line) {
  final comment = line.indexOf('//');
  return comment < 0 ? line : line.substring(0, comment);
}
