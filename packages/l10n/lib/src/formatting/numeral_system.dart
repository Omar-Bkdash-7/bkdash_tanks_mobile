/// How digits are drawn, as an explicit user setting.
///
/// The setting is the app's, not the locale's: `intl` and the platform's ICU
/// disagree about which Arabic locale uses which digits, and a price that
/// renders as `١٢٣` on one phone and `123` on the next is a support ticket. The
/// formatters are the only place that applies this — the stored value never
/// changes.
enum NumeralSystem {
  /// `0-9`, the default.
  western,

  /// `٠-٩` (U+0660..U+0669) for a reader who asked for them.
  easternArabic;

  static const String _westernDigits = '0123456789';
  static const String _easternDigits = '٠١٢٣٤٥٦٧٨٩';

  /// Rewrites the ASCII digits of [value]; everything else is left alone.
  String apply(String value) {
    if (this == NumeralSystem.western || value.isEmpty) return value;
    final buffer = StringBuffer();
    for (final codeUnit in value.codeUnits) {
      if (codeUnit >= 0x30 && codeUnit <= 0x39) {
        buffer.write(_easternDigits[codeUnit - 0x30]);
      } else {
        buffer.writeCharCode(codeUnit);
      }
    }
    return buffer.toString();
  }

  /// The inverse, for a field the user typed in Eastern digits.
  String toWestern(String value) {
    var result = value;
    for (var digit = 0; digit < 10; digit++) {
      result = result.replaceAll(_easternDigits[digit], _westernDigits[digit]);
    }
    return result;
  }
}
