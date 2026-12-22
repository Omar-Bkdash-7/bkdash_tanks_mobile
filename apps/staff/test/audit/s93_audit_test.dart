import 'dart:io';

import 'package:bkdash_staff/features/preferences/domain/app_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/staff_harness.dart';

/// S9.3 accessibility and privacy audit checks for the staff app.
///
/// Scope: phone-width (390 x 844), Arabic and English, text scale 1.3x and
/// 2.0x on the sign-in, dashboard, More and settings journeys; and a source
/// check that every payroll, payment and statement route is wrapped in
/// SensitiveScreen. Manual TalkBack/VoiceOver passes are recorded in the S9.3
/// verification document, not here.
void main() {
  Future<void> usePhone(WidgetTester tester, double scale) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  const Map<AppLanguage, ({String home, String more})> labels =
      <AppLanguage, ({String home, String more})>{
        AppLanguage.en: (home: 'Home', more: 'More'),
        AppLanguage.ar: (home: 'الرئيسية', more: 'المزيد'),
      };

  group('text scale 1.3x and 2.0x on top journeys', () {
    for (final AppLanguage language in AppLanguage.values) {
      for (final double scale in const <double>[1.3, 2.0]) {
        final String tag = '${language.name} ${scale}x';

        testWidgets('sign-in at $tag has no overflow', (tester) async {
          await usePhone(tester, scale);
          await pumpStaff(tester, storedPreferences: AppPreferences.chosen(language: language));
          await tester.pumpAndSettle();

          expect(find.byKey(const Key('login_email')), findsOneWidget);
          expect(tester.takeException(), isNull);
        });

        testWidgets('dashboard, More and settings at $tag have no overflow', (tester) async {
          await usePhone(tester, scale);
          await pumpStaff(
            tester,
            session: staffSession(),
            storedPreferences: AppPreferences.chosen(language: language),
          );
          await tester.pumpAndSettle();
          expect(find.byType(NavigationBar), findsOneWidget);
          expect(tester.takeException(), isNull);

          await tester.tap(find.text(labels[language]!.more));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'More overflowed at $tag');

          await tester.tap(find.text(labels[language]!.home));
          await tester.pumpAndSettle();
          await tester.tap(find.byIcon(Icons.tune).first);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'Settings overflowed at $tag');

          for (int i = 0; i < 8; i++) {
            await tester.drag(find.byType(Scrollable).last, const Offset(0, -300));
            await tester.pump();
            expect(tester.takeException(), isNull, reason: 'Settings scroll overflowed at $tag');
          }
        });
      }
    }
  });

  testWidgets('sign-in controls expose accessible names', (tester) async {
    await pumpStaff(tester);
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pump();
    try {
      final SemanticsNode email = tester.getSemantics(find.byKey(const Key('login_email')));
      expect(email.label, isNotEmpty, reason: 'the e-mail field has no accessible name');
      final SemanticsNode submit = tester.getSemantics(
        find.descendant(
          of: find.byKey(const Key('login_submit')),
          matching: find.byType(FilledButton),
        ),
      );
      expect(submit.label, isNotEmpty, reason: 'the sign-in button has no accessible name');
    } finally {
      handle.dispose();
    }
  });

  testWidgets('home actions and navigation expose accessible names', (tester) async {
    await pumpStaff(tester, session: staffSession());
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pump();
    try {
      final IconButton settings = tester.widget<IconButton>(
        find.widgetWithIcon(IconButton, Icons.tune),
      );
      expect(settings.tooltip, isNotEmpty, reason: 'the settings icon has no tooltip');
      final NavigationBar bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
      for (final Widget destination in bar.destinations) {
        expect((destination as NavigationDestination).label, isNotEmpty);
      }
    } finally {
      handle.dispose();
    }
  });

  test('every payroll, payment and statement route carries SensitiveScreen', () {
    final Directory appDirectory = <Directory>[
      Directory('lib/app'),
      Directory('apps/staff/lib/app'),
    ].firstWhere((directory) => directory.existsSync());
    final String source = appDirectory
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .map((file) => file.readAsStringSync())
        .join('\n');
    const List<String> sensitiveScreens = <String>[
      'PaymentsScreen',
      'PaymentFormScreen',
      'PaymentDetailScreen',
      'CashSaleScreen',
      'CustomerStatementScreen',
      'SupplierPaymentsScreen',
      'SupplierPaymentFormScreen',
      'SupplierPaymentDetailScreen',
      'SupplierStatementScreen',
      'PayrollPeriodsScreen',
      'PayrollPeriodFormScreen',
      'PayrollPeriodDetailScreen',
    ];

    for (final String screen in sensitiveScreens) {
      final RegExp constructor = RegExp('\\b$screen\\(');
      final Iterable<RegExpMatch> matches = constructor.allMatches(source);
      expect(matches, isNotEmpty, reason: '$screen is not routed');
      for (final RegExpMatch match in matches) {
        final int start = match.start - 260 < 0 ? 0 : match.start - 260;
        final String context = source.substring(start, match.start);
        expect(
          context.contains('SensitiveScreen'),
          isTrue,
          reason: '$screen is not wrapped in SensitiveScreen',
        );
      }
    }
  });
}
