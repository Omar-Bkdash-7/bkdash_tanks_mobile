import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pump.dart';

void main() {
  group('tokens', () {
    test('spacing sits on the 4-pt grid', () {
      const values = [
        BkdSpacing.xxs,
        BkdSpacing.xs,
        BkdSpacing.sm,
        BkdSpacing.md,
        BkdSpacing.lg,
        BkdSpacing.xl,
      ];
      for (final value in values) {
        expect(value % 4, 0, reason: '$value is off the grid');
      }
      expect(BkdSpacing.page.left, BkdSpacing.md);
      expect(BkdSpacing.page.top, BkdSpacing.sm);
      expect(BkdSpacing.card.left, BkdSpacing.md);
      expect(BkdSpacing.card.top, BkdSpacing.md);
    });

    test('motion never exceeds 200 ms', () {
      for (final duration in [
        BkdMotion.fast,
        BkdMotion.normal,
        BkdMotion.slow,
        BkdMotion.stagger,
      ]) {
        expect(duration.inMilliseconds, lessThanOrEqualTo(200));
      }
      // Four stagger steps plus a fast entrance stay inside the budget.
      expect((BkdMotion.stagger * 4 + BkdMotion.fast).inMilliseconds, lessThanOrEqualTo(200));
      const pageTransitions = BkdPageTransitionsBuilder();
      expect(pageTransitions.transitionDuration, BkdMotion.slow);
      expect(pageTransitions.reverseTransitionDuration, BkdMotion.slow);
    });

    test('radii and elevations are ordered', () {
      expect(BkdRadii.sm, lessThan(BkdRadii.md));
      expect(BkdRadii.md, lessThan(BkdRadii.lg));
      expect(BkdElevations.none, lessThan(BkdElevations.low));
      expect(BkdElevations.low, lessThan(BkdElevations.high));
    });

    testWidgets('reduced motion follows the platform setting', (tester) async {
      late bool reduced;
      await pumpBkd(
        tester,
        Builder(
          builder: (context) {
            reduced = BkdMotion.reduced(context);
            return const SizedBox();
          },
        ),
        disableAnimations: true,
      );
      expect(reduced, isTrue);

      await pumpBkd(
        tester,
        Builder(
          builder: (context) {
            reduced = BkdMotion.reduced(context);
            return const SizedBox();
          },
        ),
      );
      expect(reduced, isFalse);
    });

    testWidgets('breakpoints separate phone, tablet and wide', (tester) async {
      late List<bool> flags;

      Future<void> measure(double width) async {
        await pumpBkd(
          tester,
          Builder(
            builder: (context) {
              flags = [BkdBreakpoints.isCompact(context), BkdBreakpoints.isMedium(context)];
              return const SizedBox();
            },
          ),
          size: Size(width, 800),
        );
      }

      await measure(400);
      expect(flags, [true, false]);
      await measure(600);
      expect(flags, [false, true]);
      await measure(1000);
      expect(flags, [false, false]);
    });
  });

  group('theme', () {
    for (final brightness in Brightness.values) {
      testWidgets('$brightness carries the product extensions', (tester) async {
        final theme = brightness == Brightness.light ? BkdTheme.light() : BkdTheme.dark();
        await pumpBkd(tester, const SizedBox(), theme: theme);

        expect(theme.brightness, brightness);
        expect(theme.useMaterial3, isTrue);
        expect(theme.extension<BkdColors>(), isNotNull);
        expect(theme.extension<BkdTextStyles>(), isNotNull);
        expect(theme.materialTapTargetSize, MaterialTapTargetSize.padded);

        final body = theme.textTheme.bodyMedium!;
        expect(body.fontFamily, BkdTypography.fontFamily);
        expect(body.fontFamilyFallback, BkdTypography.fontFamilyFallback);
        expect(body.fontSize, 14);
        expect(body.height, closeTo(22 / 14, 1e-9));

        final numeric = theme.extension<BkdTextStyles>()!.numericMedium;
        expect(numeric.fontFeatures!.map((feature) => feature.feature), contains('tnum'));

        expect(theme.cardTheme.shape, isA<RoundedRectangleBorder>());
        expect(theme.inputDecorationTheme.filled, isTrue);
        expect(theme.snackBarTheme.showCloseIcon, isTrue);
        expect(theme.filledButtonTheme.style!.minimumSize!.resolve({}), const Size(48, 48));
        for (final platform in TargetPlatform.values) {
          final builder = theme.pageTransitionsTheme.builders[platform];
          expect(builder, isA<BkdPageTransitionsBuilder>());
          expect(builder!.transitionDuration, lessThanOrEqualTo(BkdMotion.slow));
        }
      });
    }

    test('the two brands keep their own primary', () {
      final customer = BkdTheme.light(brand: BkdBrand.customer);
      final staff = BkdTheme.light(brand: BkdBrand.staff);

      expect(customer.colorScheme.primary, isNot(staff.colorScheme.primary));
      expect(customer.brightness, Brightness.light);
      expect(staff.brightness, Brightness.light);
    });

    test('product roles meet WCAG AA in both themes', () {
      for (final theme in [BkdTheme.light(), BkdTheme.dark()]) {
        final colors = theme.extension<BkdColors>()!;
        final scheme = theme.colorScheme;

        expect(
          contrastRatio(scheme.onSurface, scheme.surface),
          greaterThanOrEqualTo(4.5),
          reason: 'onSurface on surface (${theme.brightness})',
        );
        expect(
          contrastRatio(scheme.onSurfaceVariant, scheme.surface),
          greaterThanOrEqualTo(4.5),
          reason: 'onSurfaceVariant on surface (${theme.brightness})',
        );

        for (final tone in BkdTone.values) {
          final pair = colors.tone(tone, scheme);
          expect(
            contrastRatio(pair.foreground, pair.background),
            greaterThanOrEqualTo(4.5),
            reason: '$tone foreground on its container (${theme.brightness})',
          );
          expect(
            contrastRatio(pair.foreground, scheme.surface),
            greaterThanOrEqualTo(4.5),
            reason: '$tone foreground on the surface (${theme.brightness})',
          );
        }

        expect(contrastRatio(colors.moneyPositive, scheme.surface), greaterThanOrEqualTo(4.5));
        expect(contrastRatio(colors.moneyNegative, scheme.surface), greaterThanOrEqualTo(4.5));
      }
    });
  });

  group('BkdColors', () {
    test('copyWith changes one role and keeps the rest', () {
      final changed = BkdColors.light.copyWith(success: const Color(0xFF123456));
      expect(changed.success, const Color(0xFF123456));
      expect(changed.warning, BkdColors.light.warning);
      expect(changed.neutralContainer, BkdColors.light.neutralContainer);
    });

    test('lerp walks from light to dark', () {
      final start = BkdColors.light.lerp(BkdColors.dark, 0);
      final end = BkdColors.light.lerp(BkdColors.dark, 1);
      expect(start.success, BkdColors.light.success);
      expect(end.success, BkdColors.dark.success);
      expect(BkdColors.light.lerp(null, 0.5).success, BkdColors.light.success);
    });

    testWidgets('of() reads the theme extension', (tester) async {
      late BkdColors colors;
      await pumpBkd(
        tester,
        Builder(
          builder: (context) {
            colors = BkdColors.of(context);
            return const SizedBox();
          },
        ),
      );
      expect(colors.success, BkdColors.light.success);
    });
  });

  group('BkdTextStyles', () {
    test('copyWith and lerp preserve the rest of the scale', () {
      final styles = BkdTextStyles(
        numericLarge: const TextStyle(fontSize: 24),
        numericMedium: const TextStyle(fontSize: 16),
        numericSmall: const TextStyle(fontSize: 14),
      );
      final changed = styles.copyWith(numericLarge: const TextStyle(fontSize: 28));
      expect(changed.numericLarge.fontSize, 28);
      expect(changed.numericSmall.fontSize, 14);

      final start = styles.lerp(styles.copyWith(numericLarge: const TextStyle(fontSize: 32)), 0);
      expect(start.numericLarge.fontSize, 24);
      expect(styles.lerp(null, 0.5).numericMedium.fontSize, 16);
    });

    testWidgets('of() reads the theme extension', (tester) async {
      late BkdTextStyles styles;
      await pumpBkd(
        tester,
        Builder(
          builder: (context) {
            styles = BkdTextStyles.of(context);
            return const SizedBox();
          },
        ),
      );
      expect(styles.numericLarge.fontSize, 20);
    });
  });
}
