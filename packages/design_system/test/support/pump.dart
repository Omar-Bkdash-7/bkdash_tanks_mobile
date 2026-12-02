import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_l10n/src/l10n/app_localizations_ar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The two locales every component must support.
const Locale ar = Locale('ar');
const Locale en = Locale('en');

/// The Arabic strings, shared by the widget tests.
final AppLocalizationsAr l10nAr = AppLocalizationsAr();

/// Pumps [child] inside the real theme and localisations.
///
/// The surface is a phone by default so a component that only fits a desktop
/// fails here rather than on a device. [disableAnimations] mirrors the platform
/// accessibility setting; skeleton and progress widgets must honour it.
Future<void> pumpBkd(
  WidgetTester tester,
  Widget child, {
  Locale locale = ar,
  Brightness brightness = Brightness.light,
  double textScale = 1,
  bool disableAnimations = false,
  Size size = const Size(420, 900),
  ThemeData? theme,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme ?? BkdTheme.light(),
      darkTheme: theme ?? BkdTheme.dark(),
      themeMode: brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, appChild) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale), disableAnimations: disableAnimations),
        child: appChild ?? const SizedBox.shrink(),
      ),
      home: Scaffold(body: child),
    ),
  );
  await tester.pump();
}

/// WCAG 2.1 contrast ratio between two opaque colours.
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = la > lb ? la : lb;
  final darker = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}
