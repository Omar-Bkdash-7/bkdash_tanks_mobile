import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pump.dart';

void main() {
  group('BkdSplashScreen', () {
    testWidgets('fades and scales the mark in', (tester) async {
      await pumpBkd(
        tester,
        const BkdSplashScreen(label: 'Starting up…', tagline: 'Bkdash for Android'),
        locale: en,
      );
      final Finder fade = find.descendant(
        of: find.byType(BkdSplashScreen),
        matching: find.byType(FadeTransition),
      );
      expect(fade, findsOneWidget);
      expect(find.descendant(of: fade, matching: find.byType(ScaleTransition)), findsOneWidget);
      expect(find.text('Starting up…'), findsOneWidget);
      expect(find.text('Bkdash for Android'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 700));
      expect(tester.widget<FadeTransition>(fade).opacity.value, 1);
    });

    testWidgets('renders the mark directly when motion is reduced', (tester) async {
      await pumpBkd(
        tester,
        const BkdSplashScreen(label: 'Starting up…'),
        locale: en,
        disableAnimations: true,
      );
      expect(find.text('Bkdash'), findsOneWidget);
      expect(find.text('Starting up…'), findsOneWidget);
      expect(
        find.descendant(of: find.byType(BkdSplashScreen), matching: find.byType(FadeTransition)),
        findsNothing,
      );
    });
  });
}
