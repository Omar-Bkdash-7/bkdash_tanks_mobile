import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pump.dart';

void main() {
  group('BkdFadeSlideIn', () {
    testWidgets('fades and rises the child into place', (tester) async {
      await pumpBkd(tester, const BkdFadeSlideIn(child: Text('content')), locale: en);
      expect(find.text('content'), findsOneWidget);
      expect(_opacity(tester), 0);

      await tester.pump(BkdMotion.normal);
      await tester.pump();
      expect(_opacity(tester), 1);
    });

    testWidgets('renders the child directly when motion is reduced', (tester) async {
      await pumpBkd(
        tester,
        const BkdFadeSlideIn(child: Text('content')),
        locale: en,
        disableAnimations: true,
      );
      expect(find.text('content'), findsOneWidget);
      expect(
        find.descendant(of: find.byType(BkdFadeSlideIn), matching: find.byType(Opacity)),
        findsNothing,
      );
    });

    testWidgets('holds the child still during the stagger delay', (tester) async {
      await pumpBkd(
        tester,
        const BkdFadeSlideIn(
          delay: BkdMotion.stagger,
          duration: BkdMotion.fast,
          child: Text('content'),
        ),
        locale: en,
      );
      await tester.pump(BkdMotion.stagger ~/ 2);
      expect(_opacity(tester), 0);

      await tester.pump(BkdMotion.stagger + BkdMotion.fast);
      await tester.pump();
      expect(_opacity(tester), 1);
    });

    testWidgets('does not replay when a list scrolls it out of view and back', (tester) async {
      await pumpBkd(
        tester,
        ListView(
          children: <Widget>[
            for (var index = 0; index < 30; index++)
              SizedBox(
                height: 100,
                child: BkdFadeSlideIn(key: ValueKey<int>(index), child: Text('row $index')),
              ),
          ],
        ),
        locale: en,
      );
      await tester.pump(BkdMotion.normal);
      await tester.pump();
      expect(_opacity(tester, key: const ValueKey<int>(0)), 1);

      await tester.drag(find.byType(ListView), const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(find.text('row 0'), findsNothing);

      await tester.drag(find.byType(ListView), const Offset(0, 2000));
      await tester.pump();
      expect(find.text('row 0'), findsOneWidget);
      expect(_opacity(tester, key: const ValueKey<int>(0)), 1);
    });
  });

  group('BkdPageTransitionsBuilder', () {
    testWidgets('fades the page in and skips the transition for reduced motion', (tester) async {
      const builder = BkdPageTransitionsBuilder();
      const child = Text('page');
      final PageRoute<void> route = MaterialPageRoute<void>(builder: (_) => const SizedBox());
      const Animation<double> animation = AlwaysStoppedAnimation<double>(1);

      late BuildContext context;
      await pumpBkd(
        tester,
        Builder(
          builder: (BuildContext value) {
            context = value;
            return const SizedBox();
          },
        ),
        disableAnimations: true,
      );
      final Widget reduced = builder.buildTransitions(route, context, animation, animation, child);
      expect(reduced, same(child));

      await pumpBkd(
        tester,
        Builder(
          builder: (BuildContext value) {
            context = value;
            return const SizedBox();
          },
        ),
      );
      final Widget animated = builder.buildTransitions(route, context, animation, animation, child);
      expect(animated, isA<FadeTransition>());
      final FadeTransition fade = animated as FadeTransition;
      expect(fade.child, isA<SlideTransition>());
      expect((fade.child! as SlideTransition).child, same(child));
    });
  });

  group('BkdAnimatedReveal', () {
    testWidgets('shows and hides the child', (tester) async {
      await pumpBkd(
        tester,
        const BkdAnimatedReveal(visible: false, child: Text('section')),
        locale: en,
      );
      expect(find.text('section'), findsNothing);

      await pumpBkd(
        tester,
        const BkdAnimatedReveal(visible: true, child: Text('section')),
        locale: en,
      );
      expect(find.text('section'), findsOneWidget);
    });

    testWidgets('respects reduced motion', (tester) async {
      await pumpBkd(
        tester,
        const BkdAnimatedReveal(visible: true, child: Text('section')),
        locale: en,
        disableAnimations: true,
      );
      expect(find.text('section'), findsOneWidget);
      final AnimatedSize size = tester.widget<AnimatedSize>(find.byType(AnimatedSize));
      expect(size.duration, Duration.zero);
      expect(
        find.descendant(of: find.byType(BkdAnimatedReveal), matching: find.byType(Opacity)),
        findsNothing,
      );
    });
  });
}

double _opacity(WidgetTester tester, {Key? key}) {
  final Finder root = key == null ? find.byType(BkdFadeSlideIn) : find.byKey(key);
  return tester.widget<Opacity>(find.descendant(of: root, matching: find.byType(Opacity))).opacity;
}
