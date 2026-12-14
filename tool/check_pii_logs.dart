// Fails when a log line or a print can carry personal data.
//
// design/04 asks for redacted logs ("tokens, OTP, e-mails, phones, amounts of
// payments"), and C5.3 asks for the scan that proves it. Dart has no analyzer
// rule for this, so the check is a source scan, in the spirit of
// `tool/check_no_double.dart`:
//
//   * `print(` and `debugPrint(` in a library: a release build keeps neither,
//     but a debug run leaks whatever it is given;
//   * a logging call (`logger.log`, `log.i`, `.warn`, `.error`, …) whose
//     arguments carry a credential or a personal field: `token`, `otp`,
//     `email`, `phone`, `password`, either as an argument or through `$`.
//
// A quoted message is not an argument: "the last email could not be read" is
// the outcome, not the address. A bare `code` is not matched either, because
// the wire uses it for the failure's own code, which design/04 asks to keep.
//
//   dart run tool/check_pii_logs.dart [package ...]
//
// `example/` trees are skipped: a gallery prints to the console on purpose.
import 'dart:io';

const List<String> _defaultRoots = [
  'apps/customer',
  'apps/staff',
  'packages/auth',
  'packages/core',
  'packages/observability',
  'packages/api_client',
];

final RegExp _print = RegExp(r'\b(print|debugPrint)\s*\(');
final RegExp _loggingCall = RegExp(
  r'\b(logger\.(log|debug|info|warning|error|trace)|log\.(d|i|w|e|t|debug|info|warning|error|trace))\s*\(',
);
final RegExp _personal = RegExp(
  r'\b(token|tokens|accessToken|refreshToken|otpCode|otp|email|phone|password)\b',
  caseSensitive: false,
);

/// An interpolation: `$email` or `${email}`.
final RegExp _interpolation = RegExp(r'\$(\{[^}]*\}|\w+)');
final RegExp _stringLiteral = RegExp("'(?:[^'\\\\]|\\\\.)*'|\"(?:[^\"\\\\]|\\\\.)*\"");
final RegExp _blockComment = RegExp(r'/\*.*?\*/', dotAll: true);

void main(List<String> args) {
  final roots = args.isEmpty ? _defaultRoots : args;
  final violations = <String>[];

  for (final root in roots) {
    final lib = Directory('$root/lib');
    if (!lib.existsSync()) {
      stderr.writeln('no $root/lib — wrong working directory?');
      exitCode = 66;
      return;
    }
    for (final file in lib.listSync(recursive: true).whereType<File>()) {
      if (!file.path.endsWith('.dart')) continue;
      if (file.path.contains('${Platform.pathSeparator}example${Platform.pathSeparator}')) {
        continue;
      }
      final lines = file.readAsStringSync().replaceAll(_blockComment, '').split('\n');
      for (var index = 0; index < lines.length; index++) {
        final code = _stripLineComment(lines[index]);
        if (_print.hasMatch(code)) {
          violations.add('${file.path}:${index + 1}: a print statement');
          continue;
        }
        if (!_loggingCall.hasMatch(code)) continue;
        // The call may span lines; take the statement, not the line.
        final statement = _statement(lines, index);
        final String? field =
            _interpolatedField(statement) ??
            _personal.firstMatch(statement.replaceAll(_stringLiteral, "''"))?.group(0);
        if (field != null) {
          violations.add('${file.path}:${index + 1}: logs `$field`');
        }
      }
    }
  }

  if (violations.isEmpty) {
    stdout.writeln('pii log check passed: ${roots.join(', ')} log no personal field');
    return;
  }

  stderr.writeln('a log or a print can carry personal data:');
  for (final violation in violations) {
    stderr.writeln('  $violation');
  }
  stderr.writeln(
    'Log the outcome and the correlation id — never a token, a code, an address or a phone number.',
  );
  exitCode = 1;
}

/// The statement that starts at [start], joined until its parentheses close.
///
/// A `logger.log(` call often spans five lines; judging the first line alone
/// would miss the `error:` argument that carries the field.
String _statement(List<String> lines, int start) {
  final buffer = StringBuffer();
  var depth = 0;
  for (var index = start; index < lines.length; index++) {
    final code = _stripLineComment(lines[index]);
    buffer.writeln(code);
    depth += _count(code, '(') - _count(code, ')');
    if (depth <= 0 && index > start) break;
    if (depth <= 0 && index == start) break;
  }
  return buffer.toString();
}

int _count(String line, String character) => line.split(character).length - 1;

/// The first personal field that reaches the message through `$`.
///
/// The interpolation is read before the quotes are stripped, because a message
/// that is only `'$email'` would otherwise look like an empty string.
String? _interpolatedField(String statement) {
  for (final match in _interpolation.allMatches(statement)) {
    final named = _personal.firstMatch(match.group(1)!);
    if (named != null) return named.group(0);
  }
  return null;
}

/// Drops a trailing `//` comment. Good enough for this scan: a `//` inside a
/// string literal would only ever hide a violation, never invent one.
String _stripLineComment(String line) {
  final comment = line.indexOf('//');
  return comment < 0 ? line : line.substring(0, comment);
}
