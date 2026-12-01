/// A fake language that looks broken on purpose.
///
/// Pseudo-localisation makes the two failures a translator would find late
/// visible immediately: every letter is swapped for an accented one (so a
/// string that was hard-coded instead of localised stands out), and the string
/// grows ~30 % (so a layout with no room for Arabic overflow shows it under a
/// test). `design/05` asks for it to catch overflow before a phone does.
library;

const String _open = '⟦';
const String _close = '⟧';

const Map<String, String> _accents = {
  'a': 'å',
  'e': 'ë',
  'i': 'î',
  'o': 'ö',
  'u': 'ü',
  'A': 'Å',
  'E': 'Ë',
  'I': 'Î',
  'O': 'Ö',
  'U': 'Ü',
};

/// Accents the vowels in [input], keeps placeholders close to their original
/// size and wraps the whole string in brackets.
///
/// Digits and `{placeholders}` are left readable so a failure still names the
/// key it came from.
String pseudoLocalize(String input) {
  if (input.isEmpty) return input;
  final buffer = StringBuffer(_open);
  // A `{placeholder}` keeps its exact spelling: pseudo-localising it would hide
  // which key a broken string came from.
  var inPlaceholder = false;
  for (final char in input.split('')) {
    if (char == '{') inPlaceholder = true;
    if (inPlaceholder) {
      buffer.write(char);
      if (char == '}') inPlaceholder = false;
      continue;
    }
    buffer.write(_accents[char] ?? char);
  }
  // A third of the length again, spread as thin spaces: the text still reads in
  // order, but it is long enough to break a tight row.
  final padding = (input.length / 3).ceil();
  buffer
    ..write('·' * padding)
    ..write(_close);
  return buffer.toString();
}
