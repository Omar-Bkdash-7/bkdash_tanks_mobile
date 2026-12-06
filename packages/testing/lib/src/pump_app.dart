import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// Riverpod 3 keeps the override type in the `misc` entry point; `ProviderScope`
// itself is in the main one.
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

/// Pumps [home] inside the same root widgets the app uses: a [ProviderScope],
/// the Arabic/English localisations, the requested locale, direction and text
/// scale.
///
/// ```dart
/// await pumpApp(
///   tester,
///   home: const LoginScreen(),
///   overrides: [sessionControllerProvider.overrideWithValue(fakeSession)],
///   locale: const Locale('ar'),
///   textScaler: const TextScaler.linear(1.3),
/// );
/// ```
///
/// The overrides are the test seam for the first provider graph: a test
/// replaces the auth module (or just the session controller) and the widget
/// tree under test sees the same providers the app wires at its root.
Future<void> pumpApp(
  WidgetTester tester, {
  required Widget home,
  List<Override> overrides = const <Override>[],
  Locale locale = const Locale('en'),
  TextScaler textScaler = TextScaler.noScaling,
  TextDirection? textDirection,
  ThemeData? theme,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: theme,
        home: home,
        builder: (context, child) {
          final Widget scaled = MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: textScaler),
            child: child ?? const SizedBox.shrink(),
          );
          if (textDirection == null) return scaled;
          return Directionality(textDirection: textDirection, child: scaled);
        },
      ),
    ),
  );
}
