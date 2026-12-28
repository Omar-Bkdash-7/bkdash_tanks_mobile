import 'package:flutter/widgets.dart';

/// The 4-pt spacing grid every layout uses.
///
/// Keeping the scale closed prevents the "one extra 6 px" drift that makes two
/// screens look almost aligned but never quite.
abstract final class BkdSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;

  /// The default page gutter on a phone.
  static const EdgeInsets page = EdgeInsets.symmetric(horizontal: md, vertical: sm);

  /// The default padding inside a card or sheet.
  static const EdgeInsets card = EdgeInsets.all(md);
}

/// The three corner radii of the system.
abstract final class BkdRadii {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
}

/// Material 3 elevation levels used by the system: flat, raised, floating.
abstract final class BkdElevations {
  static const double none = 0;
  static const double low = 1;
  static const double high = 3;
}

/// Motion is short and interruptible; [reduced] is the user's own setting.
abstract final class BkdMotion {
  static const Duration fast = Duration(milliseconds: 120);
  static const Duration normal = Duration(milliseconds: 180);
  static const Duration slow = Duration(milliseconds: 200);

  /// The gap between consecutive items of a short entrance stagger.
  ///
  /// Pair it with [fast] and cap the index at four so the last item still
  /// finishes within the 200 ms transition budget.
  static const Duration stagger = Duration(milliseconds: 20);

  /// One sweep of the highlight across a loading placeholder.
  ///
  /// A continuous loading loop, not a transition, so it sits outside the
  /// 200 ms cap: a sweep that short would read as a flicker rather than a
  /// shimmer. It still respects [reduced].
  static const Duration shimmer = Duration(milliseconds: 1400);

  /// Whether the platform asks the app to avoid animations.
  ///
  /// Reading it through `MediaQuery.maybeOf` keeps the system usable in a
  /// widget test that pumps a bare `Directionality` without a `MediaQuery`.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeOf(context)?.disableAnimations ?? false;
}

/// Phone-first breakpoints; a tablet gets the medium layout without a rewrite.
abstract final class BkdBreakpoints {
  static const double compact = 600;
  static const double medium = 900;

  static bool isCompact(BuildContext context) => MediaQuery.sizeOf(context).width < compact;
  static bool isMedium(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width >= compact && width < medium;
  }
}
