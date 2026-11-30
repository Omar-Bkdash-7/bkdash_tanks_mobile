// Fails when a package's line coverage is below the minimum the plan asks for.
//
//   dart run tool/check_coverage.dart packages/core/coverage/lcov.info 95
//
// It reads the `LF`/`LH` records of an lcov file and sums them; `dart test
// --coverage` and `flutter test --coverage` both produce that format once it is
// formatted with `coverage:format_coverage` (core) or directly (Flutter).
import 'dart:io';

void main(List<String> args) {
  if (args.length != 2) {
    stderr.writeln('usage: dart run tool/check_coverage.dart <lcov.info> <min-percent>');
    exitCode = 64;
    return;
  }

  final path = args[0];
  final minimum = double.tryParse(args[1]);
  if (minimum == null || minimum < 0 || minimum > 100) {
    stderr.writeln('min-percent must be a number between 0 and 100, got "${args[1]}"');
    exitCode = 64;
    return;
  }

  final file = File(path);
  if (!file.existsSync()) {
    stderr.writeln('coverage file not found: $path');
    exitCode = 66;
    return;
  }

  var found = 0;
  var hit = 0;
  for (final line in file.readAsLinesSync()) {
    if (line.startsWith('LF:')) found += int.parse(line.substring(3).trim());
    if (line.startsWith('LH:')) hit += int.parse(line.substring(3).trim());
  }

  if (found == 0) {
    stderr.writeln('coverage file has no line records: $path');
    exitCode = 65;
    return;
  }

  final percent = hit / found * 100;
  final summary =
      '${percent.toStringAsFixed(1)} % of $found lines ($hit hit), floor ${minimum.toStringAsFixed(0)} %';
  if (percent + 1e-9 < minimum) {
    stderr.writeln('coverage FAILED: $summary');
    exitCode = 1;
    return;
  }
  stdout.writeln('coverage passed: $summary');
}
