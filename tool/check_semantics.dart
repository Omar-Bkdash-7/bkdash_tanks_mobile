// Fails when a new screen or component forgets a screen reader's label.
//
// design/06 asks for semantic labels in the active language. Material supplies
// most of them: a Text button reads its child, a text field its label. Two
// defaults are silent, and both are easy to add without noticing:
//
//   * CircularProgressIndicator / LinearProgressIndicator announce only their
//     role, not what is loading, unless `semanticsLabel:` is given;
//   * IconButton is an icon with no name unless `tooltip:` is given.
//
// The scan reads the source because the omission is the absence of an argument,
// not a lint rule. It covers the UI packages and both apps:
//
//   dart run tool/check_semantics.dart [root ...]
//
// Custom document widgets (line editor, pending tray, processing banner,
// paged list, document scaffold) are also covered by widget tests that read the
// semantics tree; this check guards every call site, including the occasional
// one-off spinner or icon button in a screen.
import 'dart:io';

const List<String> _defaultRoots = ['apps/customer', 'apps/staff', 'packages/design_system'];

final RegExp _progressCall = RegExp(
  r'\b(?:CircularProgressIndicator|LinearProgressIndicator)(?:\.\w+)?\s*\(',
);
final RegExp _iconButtonCall = RegExp(
  r'\bIconButton(?:\.(?:filled|filledTonal|outlined|icon))?\s*\(',
);
final RegExp _semanticsLabel = RegExp(r'\bsemanticsLabel\s*:');
final RegExp _tooltip = RegExp(r'\btooltip\s*:');

void main(List<String> args) {
  final roots = args.isEmpty ? _defaultRoots : args;
  final violations = <String>[];
  var progressCalls = 0;
  var iconButtons = 0;
  var files = 0;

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
      files++;
      final source = file.readAsStringSync();
      final code = _maskNonCode(source);

      for (final match in _progressCall.allMatches(code)) {
        progressCalls++;
        final args = _arguments(code, match.end - 1);
        if (!_semanticsLabel.hasMatch(args)) {
          final line = _lineOf(source, match.start);
          final name = RegExp(r'[A-Za-z]+').firstMatch(match.group(0)!)!.group(0);
          violations.add('${file.path}:$line: $name has no semanticsLabel');
        }
      }
      for (final match in _iconButtonCall.allMatches(code)) {
        iconButtons++;
        final args = _arguments(code, match.end - 1);
        if (!_tooltip.hasMatch(args)) {
          final line = _lineOf(source, match.start);
          violations.add('${file.path}:$line: IconButton has no tooltip');
        }
      }
    }
  }

  if (violations.isNotEmpty) {
    for (final violation in violations) {
      stderr.writeln('  - $violation');
    }
    stderr.writeln('\nsemantics check FAILED: ${violations.length} problem(s)');
    exitCode = 1;
    return;
  }
  stdout.writeln(
    'semantics check passed: $progressCalls progress indicators labelled and '
    '$iconButtons icon buttons named across $files files',
  );
}

int _lineOf(String source, int offset) {
  var line = 1;
  for (var i = 0; i < offset; i++) {
    if (source.codeUnitAt(i) == 0x0A) line++;
  }
  return line;
}

/// The text between the parentheses starting at [open], using the masked
/// source so strings and comments cannot hide or fake an argument.
String _arguments(String code, int open) {
  var depth = 0;
  for (var i = open; i < code.length; i++) {
    final unit = code.codeUnitAt(i);
    if (unit == 0x28) {
      depth++;
    } else if (unit == 0x29) {
      depth--;
      if (depth == 0) return code.substring(open + 1, i);
    }
  }
  return code.substring(open + 1);
}

/// Replaces comments and string literals with spaces, preserving newlines and
/// offsets, so a call inside a comment or a string is never counted.
String _maskNonCode(String source) {
  final chars = source.split('');
  void blank(int start, int end) {
    for (var i = start; i < end; i++) {
      if (chars[i] != '\n' && chars[i] != '\r') chars[i] = ' ';
    }
  }

  var i = 0;
  final n = source.length;
  while (i < n) {
    final c = source[i];
    if (c == '/' && i + 1 < n && source[i + 1] == '/') {
      final start = i;
      i += 2;
      while (i < n && source[i] != '\n') {
        i++;
      }
      blank(start, i);
    } else if (c == '/' && i + 1 < n && source[i + 1] == '*') {
      final start = i;
      i = _skipBlockComment(source, i);
      blank(start, i);
    } else if (_isStringStart(source, i)) {
      final start = i;
      i = _skipString(source, i);
      blank(start, i);
    } else {
      i++;
    }
  }
  return chars.join();
}

int _skipBlockComment(String source, int i) {
  final n = source.length;
  var depth = 0;
  while (i < n) {
    if (source.startsWith('/*', i)) {
      depth++;
      i += 2;
    } else if (source.startsWith('*/', i)) {
      depth--;
      i += 2;
      if (depth == 0) return i;
    } else {
      i++;
    }
  }
  return i;
}

bool _isStringStart(String source, int i) {
  final c = source[i];
  if (c == '"' || c == "'") return true;
  if (c != 'r' && c != 'R') return false;
  if (i + 1 >= source.length) return false;
  if (source[i + 1] != '"' && source[i + 1] != "'") return false;
  if (i > 0) {
    final previous = source.codeUnitAt(i - 1);
    final isIdentifier =
        (previous >= 0x30 && previous <= 0x39) ||
        (previous >= 0x41 && previous <= 0x5A) ||
        (previous >= 0x61 && previous <= 0x7A) ||
        previous == 0x5F ||
        previous == 0x24;
    if (isIdentifier) return false;
  }
  return true;
}

int _skipString(String source, int i) {
  final n = source.length;
  var raw = false;
  if (source[i] == 'r' || source[i] == 'R') {
    raw = true;
    i++;
  }
  final quote = source[i];
  final triple = source.startsWith('$quote$quote$quote', i);
  i += triple ? 3 : 1;
  final delimiter = triple ? '$quote$quote$quote' : quote;

  while (i < n) {
    if (source.startsWith(delimiter, i)) return i + delimiter.length;
    if (!raw && source[i] == r'\') {
      i += 2;
      continue;
    }
    if (!raw && source[i] == r'$' && i + 1 < n && source[i + 1] == '{') {
      i = _skipInterpolation(source, i + 2);
      continue;
    }
    i++;
  }
  return n;
}

/// Skips a `${ ... }` interpolation after its opening brace, including any
/// nested strings, comments and braces, and returns the index after its `}`.
int _skipInterpolation(String source, int i) {
  final n = source.length;
  var depth = 1;
  while (i < n && depth > 0) {
    final c = source[i];
    if (c == '/' && i + 1 < n && source[i + 1] == '/') {
      i += 2;
      while (i < n && source[i] != '\n') {
        i++;
      }
    } else if (c == '/' && i + 1 < n && source[i + 1] == '*') {
      i = _skipBlockComment(source, i);
    } else if (_isStringStart(source, i)) {
      i = _skipString(source, i);
    } else if (c == '{') {
      depth++;
      i++;
    } else if (c == '}') {
      depth--;
      i++;
    } else {
      i++;
    }
  }
  return i;
}
