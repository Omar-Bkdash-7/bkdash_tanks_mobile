// Fails when a package's line coverage is below the minimum the plan asks for.
//
//   dart run tool/check_coverage.dart packages/core/coverage/lcov.info 95
//   dart run tool/check_coverage.dart packages/data_cache/coverage/lcov.info 85 --exclude=.g.dart
//
// It reads the `SF`/`LF`/`LH` records of an lcov file and sums them, skipping a
// file whose path contains any `--exclude` value. A generated file is not
// something a test can cover — drift's table plumbing is code nobody wrote and
// nobody reviews — so counting it would hide the coverage of the code that is
// ours. `dart test --coverage` and `flutter test --coverage` both produce the
// format once it is formatted with `coverage:format_coverage` (core) or
// directly (Flutter).
import 'dart:io';

void main(List<String> args) {
  final positional = args.where((arg) => !arg.startsWith('--exclude=')).toList();
  final excludes = args
      .where((arg) => arg.startsWith('--exclude='))
      .map((arg) => arg.substring('--exclude='.length))
      .where((value) => value.isNotEmpty)
      .toList();

  if (positional.length != 2) {
    stderr.writeln(
      'usage: dart run tool/check_coverage.dart <lcov.info> <min-percent> '
      '[--exclude=<path-substring>]…',
    );
    exitCode = 64;
    return;
  }

  final path = positional[0];
  final minimum = double.tryParse(positional[1]);
  if (minimum == null || minimum < 0 || minimum > 100) {
    stderr.writeln('min-percent must be a number between 0 and 100, got "${positional[1]}"');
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
  var skipped = 0;
  var excludedNow = false;
  for (final line in file.readAsLinesSync()) {
    if (line.startsWith('SF:')) {
      final source = line.substring(3).trim();
      excludedNow = excludes.any(source.contains);
      if (excludedNow) skipped++;
    }
    if (excludedNow) continue;
    if (line.startsWith('LF:')) found += int.parse(line.substring(3).trim());
    if (line.startsWith('LH:')) hit += int.parse(line.substring(3).trim());
  }

  if (found == 0) {
    stderr.writeln('coverage file has no line records: $path');
    exitCode = 65;
    return;
  }

  final percent = hit / found * 100;
  final skippedNote = skipped == 0 ? '' : ', $skipped generated file(s) skipped';
  final summary =
      '${percent.toStringAsFixed(1)} % of $found lines ($hit hit), '
      'floor ${minimum.toStringAsFixed(0)} %$skippedNote';
  if (percent + 1e-9 < minimum) {
    stderr.writeln('coverage FAILED: $summary');
    exitCode = 1;
    return;
  }
  stdout.writeln('coverage passed: $summary');
}
