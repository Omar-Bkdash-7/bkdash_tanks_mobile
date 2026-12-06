import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _labelProvider = Provider<String>((ref) => 'default');

void main() {
  testWidgets('pumpApp supplies providers, locale, direction and text scale', (
    WidgetTester tester,
  ) async {
    late Locale locale;
    late TextDirection direction;
    late double scaled;
    late String label;

    await pumpApp(
      tester,
      home: Consumer(
        builder: (context, ref, child) {
          locale = Localizations.localeOf(context);
          direction = Directionality.of(context);
          scaled = MediaQuery.textScalerOf(context).scale(10);
          label = ref.watch(_labelProvider);
          return const SizedBox.shrink();
        },
      ),
      overrides: [_labelProvider.overrideWithValue('overridden')],
      locale: const Locale('ar'),
      textScaler: const TextScaler.linear(1.3),
    );

    expect(locale, const Locale('ar'));
    expect(direction, TextDirection.rtl);
    expect(scaled, 13.0);
    expect(label, 'overridden');
  });

  testWidgets('pumpApp defaults to English, LTR and no scaling', (WidgetTester tester) async {
    late Locale locale;
    late TextDirection direction;
    late double scaled;

    await pumpApp(
      tester,
      home: Builder(
        builder: (context) {
          locale = Localizations.localeOf(context);
          direction = Directionality.of(context);
          scaled = MediaQuery.textScalerOf(context).scale(10);
          return const SizedBox.shrink();
        },
      ),
    );

    expect(locale, const Locale('en'));
    expect(direction, TextDirection.ltr);
    expect(scaled, 10.0);
  });

  testWidgets('pumpApp can force a direction independently of the locale', (
    WidgetTester tester,
  ) async {
    late TextDirection direction;

    await pumpApp(
      tester,
      locale: const Locale('en'),
      textDirection: TextDirection.rtl,
      home: Builder(
        builder: (context) {
          direction = Directionality.of(context);
          return const SizedBox.shrink();
        },
      ),
    );

    expect(direction, TextDirection.rtl);
  });

  testWidgets('pumpApp passes the theme through', (WidgetTester tester) async {
    final theme = ThemeData(primaryColor: Colors.red);

    await pumpApp(
      tester,
      theme: theme,
      home: Builder(
        builder: (context) {
          expect(Theme.of(context).primaryColor, Colors.red);
          return const SizedBox.shrink();
        },
      ),
    );
  });
}
