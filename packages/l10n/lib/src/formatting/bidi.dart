/// Invisible characters that keep a number readable inside Arabic text.
///
/// `-1,500` in a right-to-left paragraph is ambiguous: the minus is a neutral
/// character, so the bidi algorithm may place it on the wrong side of the
/// digits and the user reads a different number than the one stored. Wrapping
/// the numeric run in an LTR isolate (U+2066 … U+2069) fixes the order without
/// changing a single visible glyph.
library;

/// Left-to-right isolate (LRI): starts a run that is always laid out LTR.
const String lri = '\u2066';

/// Pop directional isolate (PDI): closes an isolate opened by [lri] or [rli].
const String pdi = '\u2069';

/// Right-to-left isolate (RLI).
const String rli = '\u2067';

/// Left-to-right mark (LRM) — a zero-width strong LTR character.
const String lrm = '\u200E';

/// Right-to-left mark (RLM).
const String rlm = '\u200F';

/// Wraps [value] in an LTR isolate, so a signed number keeps its sign on the
/// left in both directions.
String isolateLtr(String value) => '$lri$value$pdi';

/// Strips the isolates and marks this package inserts, for tests and for
/// clipboard text.
String stripBidiMarks(String value) => value
    .replaceAll('\u2066', '')
    .replaceAll('\u2067', '')
    .replaceAll('\u2069', '')
    .replaceAll('\u200E', '')
    .replaceAll('\u200F', '');
