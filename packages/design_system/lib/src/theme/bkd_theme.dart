import 'package:flutter/material.dart';

import '../tokens/bkd_colors.dart';
import '../tokens/bkd_tokens.dart';
import '../tokens/bkd_typography.dart';
import '../widgets/motion.dart';

/// The two product brands that share the design system.
enum BkdBrand {
  customer(Color(0xFF0F766E)),
  staff(Color(0xFF1D4ED8));

  const BkdBrand(this.seed);

  /// The Material 3 seed; the rest of the palette is harmonised from it.
  final Color seed;
}

/// Builds the one light and one dark theme both apps use.
///
/// Standard roles come from [ColorScheme]; product roles (success, warning,
/// money direction, tones) live in [BkdColors]. A screen never constructs a
/// `ThemeData` itself, so a colour or touch-target change lands everywhere.
abstract final class BkdTheme {
  static ThemeData light({BkdBrand brand = BkdBrand.customer}) => _build(brand, Brightness.light);

  static ThemeData dark({BkdBrand brand = BkdBrand.customer}) => _build(brand, Brightness.dark);

  static ThemeData _build(BkdBrand brand, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(seedColor: brand.seed, brightness: brightness).copyWith(
      // The page is tinted a step below the cards, so an invoice sits on paper
      // rather than dissolving into it; in dark the page is the deepest
      // surface and each card is a step up from it.
      surface: isDark ? const Color(0xFF0E1210) : const Color(0xFFF6F7F5),
      onSurface: isDark ? const Color(0xFFE2E3E1) : const Color(0xFF1A1C1B),
      surfaceContainerLowest: isDark ? const Color(0xFF080B0A) : const Color(0xFFFFFFFF),
      surfaceContainerLow: isDark ? const Color(0xFF171C19) : const Color(0xFFFFFFFF),
      surfaceContainer: isDark ? const Color(0xFF1D231F) : const Color(0xFFF1F4F1),
      surfaceContainerHigh: isDark ? const Color(0xFF262E29) : const Color(0xFFE9EEE9),
      surfaceContainerHighest: isDark ? const Color(0xFF323B35) : const Color(0xFFE2E8E3),
      onSurfaceVariant: isDark ? const Color(0xFFC3C7C3) : const Color(0xFF444845),
      outline: isDark ? const Color(0xFF8D928D) : const Color(0xFF747873),
      outlineVariant: isDark ? const Color(0xFF444845) : const Color(0xFFC4C8C4),
      error: isDark ? const Color(0xFFFFB4AB) : const Color(0xFFB3261E),
      onError: isDark ? const Color(0xFF690005) : const Color(0xFFFFFFFF),
      errorContainer: isDark ? const Color(0xFF93000A) : const Color(0xFFF9DEDC),
      onErrorContainer: isDark ? const Color(0xFFFFDAD6) : const Color(0xFF410E0B),
    );

    final colors = isDark ? BkdColors.dark : BkdColors.light;
    final textTheme = BkdTypography.textTheme(scheme.onSurface);
    final textStyles = BkdTextStyles(
      numericLarge: BkdTypography.numeric(textTheme.headlineSmall!),
      numericMedium: BkdTypography.numeric(textTheme.titleMedium!),
      numericSmall: BkdTypography.numeric(textTheme.bodyMedium!),
    );

    final buttonShape = RoundedRectangleBorder(borderRadius: BkdRadii.mdAll);
    const buttonPadding = EdgeInsets.symmetric(horizontal: 20, vertical: 12);
    const minimumButton = Size(48, 48);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      textTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[colors, textStyles],
      scaffoldBackgroundColor: scheme.surface,
      canvasColor: scheme.surface,
      dividerColor: scheme.outlineVariant,
      disabledColor: scheme.onSurface.withValues(alpha: 0.38),
      focusColor: scheme.primary.withValues(alpha: 0.12),
      hoverColor: scheme.primary.withValues(alpha: 0.08),
      splashColor: scheme.primary.withValues(alpha: 0.12),
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: BkdPageTransitionsBuilder(),
          TargetPlatform.fuchsia: BkdPageTransitionsBuilder(),
          TargetPlatform.iOS: BkdPageTransitionsBuilder(),
          TargetPlatform.linux: BkdPageTransitionsBuilder(),
          TargetPlatform.macOS: BkdPageTransitionsBuilder(),
          TargetPlatform.windows: BkdPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarThemeData(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: BkdElevations.none,
        scrolledUnderElevation: BkdElevations.low,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        elevation: BkdElevations.none,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BkdRadii.lgAll,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: BkdSpacing.md,
          vertical: BkdSpacing.sm + 2,
        ),
        border: OutlineInputBorder(
          borderRadius: BkdRadii.mdAll,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BkdRadii.mdAll,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BkdRadii.mdAll,
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BkdRadii.mdAll,
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BkdRadii.mdAll,
          borderSide: BorderSide(color: scheme.error, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BkdRadii.mdAll,
          borderSide: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        floatingLabelStyle: textTheme.bodySmall?.copyWith(color: scheme.primary),
        hintStyle: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        helperStyle: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        errorStyle: textTheme.bodySmall?.copyWith(color: scheme.error),
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: minimumButton,
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: minimumButton,
          padding: buttonPadding,
          shape: buttonShape,
          side: BorderSide(color: scheme.outline),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: minimumButton,
          padding: const EdgeInsets.symmetric(horizontal: BkdSpacing.sm, vertical: BkdSpacing.xs),
          shape: buttonShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(minimumSize: minimumButton)),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: BkdSpacing.md,
          vertical: BkdSpacing.xxs,
        ),
        minVerticalPadding: BkdSpacing.sm,
        shape: RoundedRectangleBorder(borderRadius: BkdRadii.mdAll),
        iconColor: scheme.onSurfaceVariant,
        textColor: scheme.onSurface,
        titleTextStyle: textTheme.titleMedium,
        subtitleTextStyle: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        selectedColor: scheme.secondaryContainer,
        disabledColor: scheme.surfaceContainerHighest,
        labelStyle: textTheme.labelMedium!,
        secondaryLabelStyle: textTheme.labelMedium!,
        padding: const EdgeInsets.symmetric(horizontal: BkdSpacing.xs, vertical: BkdSpacing.xxs),
        shape: RoundedRectangleBorder(
          borderRadius: BkdRadii.smAll,
          side: BorderSide(color: scheme.outlineVariant),
        ),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, thickness: 1, space: 1),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: scheme.onInverseSurface),
        actionTextColor: scheme.inversePrimary,
        closeIconColor: scheme.onInverseSurface,
        showCloseIcon: true,
        shape: RoundedRectangleBorder(borderRadius: BkdRadii.mdAll),
        elevation: BkdElevations.high,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: scheme.outlineVariant,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(BkdRadii.lg)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BkdRadii.lgAll),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
    );
  }
}
