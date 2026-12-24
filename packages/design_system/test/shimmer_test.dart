import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pump.dart';

const Key _placeholder = Key('placeholder');

void main() {
  group('BkdShimmer', () {
    testWidgets('sweeps a srcATop mask across its child and advances', (tester) async {
      await pumpBkd(
        tester,
        const BkdShimmer(child: SizedBox(key: _placeholder, width: 120, height: 24)),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byKey(_placeholder), findsOneWidget);
      final ShaderMask first = tester.widget(find.byType(ShaderMask));
      expect(first.blendMode, BlendMode.srcATop);
      expect(tester.binding.transientCallbackCount, greaterThan(0));

      await tester.pump(const Duration(milliseconds: 300));
      final ShaderMask second = tester.widget(find.byType(ShaderMask));
      expect(identical(first.shaderCallback, second.shaderCallback), isFalse);

      final Rect bounds = Offset.zero & tester.getSize(find.byType(ShaderMask));
      expect(first.shaderCallback(bounds), isA<Shader>());
      expect(second.shaderCallback(bounds), isA<Shader>());
    });

    testWidgets('builds its gradient in both reading directions', (tester) async {
      for (final Locale locale in <Locale>[ar, en]) {
        await pumpBkd(
          tester,
          const BkdShimmer(child: SizedBox(key: _placeholder, width: 120, height: 24)),
          locale: locale,
        );
        await tester.pump(const Duration(milliseconds: 300));

        final ShaderMask mask = tester.widget(find.byType(ShaderMask));
        final Rect bounds = Offset.zero & tester.getSize(find.byType(ShaderMask));
        expect(mask.shaderCallback(bounds), isA<Shader>(), reason: '$locale');
      }
    });

    testWidgets('rests on the plain child when animations are disabled', (tester) async {
      await pumpBkd(
        tester,
        const BkdShimmer(child: SizedBox(key: _placeholder, width: 120, height: 24)),
        disableAnimations: true,
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byKey(_placeholder), findsOneWidget);
      expect(find.byType(ShaderMask), findsNothing);
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('paints the child without a mask while disabled', (tester) async {
      await pumpBkd(tester, const BkdShimmer(enabled: false, child: SizedBox(key: _placeholder)));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byKey(_placeholder), findsOneWidget);
      expect(find.byType(ShaderMask), findsNothing);
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('starts, stops and retimes when its properties change', (tester) async {
      await pumpBkd(tester, const BkdShimmer(child: SizedBox(key: _placeholder)));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(ShaderMask), findsOneWidget);
      expect(tester.binding.transientCallbackCount, greaterThan(0));

      await pumpBkd(tester, const BkdShimmer(enabled: false, child: SizedBox(key: _placeholder)));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(ShaderMask), findsNothing);
      expect(tester.binding.transientCallbackCount, 0);

      await pumpBkd(
        tester,
        const BkdShimmer(
          duration: Duration(milliseconds: 900),
          baseColor: Color(0xFF101010),
          highlightColor: Color(0xFF202020),
          child: SizedBox(key: _placeholder),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(ShaderMask), findsOneWidget);
      expect(tester.binding.transientCallbackCount, greaterThan(0));

      await pumpBkd(
        tester,
        const BkdShimmer(
          duration: Duration(milliseconds: 1800),
          baseColor: Color(0xFF101010),
          highlightColor: Color(0xFF202020),
          child: SizedBox(key: _placeholder),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.binding.transientCallbackCount, greaterThan(0));
    });
  });

  group('skeleton shimmer', () {
    testWidgets('a single skeleton shimmers by default and can opt out', (tester) async {
      await pumpBkd(tester, const Center(child: BkdSkeleton(width: 80, height: 16)));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(BkdShimmer), findsOneWidget);
      expect(find.byType(ShaderMask), findsOneWidget);

      await pumpBkd(
        tester,
        const Center(child: BkdSkeleton(width: 80, height: 16, shimmer: false)),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(BkdShimmer), findsNothing);
      expect(find.byType(ShaderMask), findsNothing);
    });

    testWidgets('a skeleton list shimmers the whole column once', (tester) async {
      await pumpBkd(tester, const BkdSkeletonList(itemCount: 4));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(BkdSkeleton), findsNWidgets(4));
      expect(find.byType(BkdShimmer), findsOneWidget);
      expect(find.byType(ShaderMask), findsOneWidget);
      expect(tester.binding.transientCallbackCount, greaterThan(0));
    });

    testWidgets('a skeleton list stays still with reduced motion', (tester) async {
      await pumpBkd(tester, const BkdSkeletonList(itemCount: 4), disableAnimations: true);
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(BkdSkeleton), findsNWidgets(4));
      expect(find.byType(ShaderMask), findsNothing);
      expect(tester.binding.transientCallbackCount, 0);
    });
  });
}
