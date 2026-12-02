import 'package:flutter/material.dart';

/// The one bundled family and the type scale.
///
/// IBM Plex Sans Arabic is the Arabic-first member of the Plex superfamily and
/// carries Latin glyphs too, so a mixed `رقم 1250` line uses one family rather
/// than a fallback the platform happens to have. The Latin Plex faces are kept
/// as a fallback for extended Latin.
abstract final class BkdTypography {
  static const String fontFamily = 'IBMPlexSansArabic';
  static const List<String> fontFamilyFallback = ['IBMPlexSans'];

  /// Builds the complete Material text theme with one colour.
  ///
  /// `height` is a multiplier, so the literal line heights from the design are
  /// divided by the font size here.
  static TextTheme textTheme(Color color) {
    TextStyle style(double size, double lineHeight, FontWeight weight) => TextStyle(
      fontFamily: fontFamily,
      fontFamilyFallback: fontFamilyFallback,
      fontSize: size,
      height: lineHeight / size,
      fontWeight: weight,
      color: color,
    );

    return TextTheme(
      displayLarge: style(32, 40, FontWeight.w700),
      displayMedium: style(28, 36, FontWeight.w600),
      displaySmall: style(24, 32, FontWeight.w600),
      headlineLarge: style(24, 32, FontWeight.w600),
      headlineMedium: style(22, 30, FontWeight.w600),
      headlineSmall: style(20, 28, FontWeight.w600),
      titleLarge: style(20, 28, FontWeight.w600),
      titleMedium: style(16, 24, FontWeight.w600),
      titleSmall: style(14, 20, FontWeight.w500),
      bodyLarge: style(16, 24, FontWeight.w400),
      bodyMedium: style(14, 22, FontWeight.w400),
      bodySmall: style(12, 18, FontWeight.w400),
      labelLarge: style(14, 20, FontWeight.w500),
      labelMedium: style(12, 16, FontWeight.w500),
      labelSmall: style(11, 16, FontWeight.w500),
    );
  }

  /// Tabular figures keep columns of amounts from shifting as digits change.
  static TextStyle numeric(TextStyle base) =>
      base.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}

/// Numeric styles that are not part of Material's [TextTheme].
@immutable
class BkdTextStyles extends ThemeExtension<BkdTextStyles> {
  const BkdTextStyles({
    required this.numericLarge,
    required this.numericMedium,
    required this.numericSmall,
  });

  final TextStyle numericLarge;
  final TextStyle numericMedium;
  final TextStyle numericSmall;

  static BkdTextStyles of(BuildContext context) {
    final styles = Theme.of(context).extension<BkdTextStyles>();
    assert(styles != null, 'BkdTextStyles is missing; build the theme with BkdTheme.light/dark.');
    return styles!;
  }

  @override
  BkdTextStyles copyWith({
    TextStyle? numericLarge,
    TextStyle? numericMedium,
    TextStyle? numericSmall,
  }) {
    return BkdTextStyles(
      numericLarge: numericLarge ?? this.numericLarge,
      numericMedium: numericMedium ?? this.numericMedium,
      numericSmall: numericSmall ?? this.numericSmall,
    );
  }

  @override
  BkdTextStyles lerp(ThemeExtension<BkdTextStyles>? other, double t) {
    if (other is! BkdTextStyles) return this;
    return BkdTextStyles(
      numericLarge: TextStyle.lerp(numericLarge, other.numericLarge, t)!,
      numericMedium: TextStyle.lerp(numericMedium, other.numericMedium, t)!,
      numericSmall: TextStyle.lerp(numericSmall, other.numericSmall, t)!,
    );
  }
}
