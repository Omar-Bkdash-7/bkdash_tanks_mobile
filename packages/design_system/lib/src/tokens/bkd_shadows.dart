import 'package:flutter/widgets.dart';

/// Elevation as a soft shadow rather than Material's grey overlay.
///
/// A surface in this product is an invoice or an order, not a floating sheet;
/// the shadow separates it from the page without tinting the data inside it.
/// Dark surfaces keep their border and use almost none of it — a shadow on a
/// near-black page reads as a smudge.
abstract final class BkdShadows {
  static const List<BoxShadow> none = [];

  /// Cards and tiles on the page.
  static List<BoxShadow> card(Brightness brightness) => brightness == Brightness.light
      ? const [
          BoxShadow(color: Color(0x0F102018), blurRadius: 12, offset: Offset(0, 4)),
          BoxShadow(color: Color(0x08102018), blurRadius: 2, offset: Offset(0, 1)),
        ]
      : const [];

  /// Sheets, dialogs and anything that sits above the page.
  static List<BoxShadow> floating(Brightness brightness) => brightness == Brightness.light
      ? const [BoxShadow(color: Color(0x24102018), blurRadius: 24, offset: Offset(0, 8))]
      : const [BoxShadow(color: Color(0x66000000), blurRadius: 24, offset: Offset(0, 8))];
}
