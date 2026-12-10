import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_staff/app/diagnostics.dart';
import 'package:bkdash_staff/features/preferences/domain/app_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/staff_harness.dart';

/// The signed-in staff shell: the environment badge, the role-aware home and
/// the two shared utility screens.
Iterable<Banner> environmentBanners(WidgetTester tester) =>
    tester.widgetList<Banner>(find.byType(Banner)).where((banner) => banner.message != 'DEBUG');

const AppPreferences _returningUser = AppPreferences.chosen(language: AppLanguage.en);

void main() {
  testWidgets('a dev build shows its environment badge and its origin', (tester) async {
    await pumpStaff(tester, session: staffSession(), storedPreferences: _returningUser);

    expect(environmentBanners(tester).single.message, 'DEV');
    // The home is a lazy list; the origin sits below the dashboard and the
    // queue, so it is built only after a scroll on a phone-sized surface.
    await tester.scrollUntilVisible(find.textContaining('api.bkdash.example'), 200);
    expect(find.textContaining('api.bkdash.example'), findsOneWidget);
  });

  testWidgets('the shared staff theme is applied', (tester) async {
    await pumpStaff(tester, session: staffSession(), storedPreferences: _returningUser);

    final context = tester.element(find.text('Staff workspace'));
    final theme = Theme.of(context);
    expect(theme.extension<BkdColors>(), isNotNull);
    expect(theme.textTheme.bodyMedium!.fontFamily, BkdTypography.fontFamily);
    expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).darkTheme, isNotNull);
  });

  testWidgets('a staging build is badged', (tester) async {
    await pumpStaff(
      tester,
      config: staffConfig('staging'),
      session: staffSession(),
      storedPreferences: _returningUser,
    );

    expect(environmentBanners(tester).single.message, 'STAGING');
  });

  testWidgets('a production build is not badged', (tester) async {
    await pumpStaff(
      tester,
      config: staffConfig('prod'),
      session: staffSession(),
      storedPreferences: _returningUser,
    );

    expect(environmentBanners(tester), isEmpty);
  });

  test('the diagnostics report reads the compiled configuration', () {
    final DiagnosticsReport report = diagnosticsReport(
      staffConfig('prod'),
      correlationIds: <String>['corr-1'],
    );

    expect(report.appName, 'Bkdash staff');
    expect(report.environment, 'PROD');
    expect(report.apiOrigin, 'https://api.bkdash.example');
    expect(report.lastCorrelationIds, <String>['corr-1']);
  });

  testWidgets('the diagnostics action opens the report screen', (tester) async {
    await pumpStaff(tester, session: staffSession(), storedPreferences: _returningUser);

    await tester.tap(find.byIcon(Icons.bug_report_outlined));
    await tester.pumpAndSettle();

    expect(find.textContaining('0.1.0+1'), findsOneWidget);
    expect(find.text('DEV'), findsWidgets);
  });

  testWidgets('the settings action opens language, appearance and app lock', (tester) async {
    await pumpStaff(tester, session: staffSession(), storedPreferences: _returningUser);

    await tester.tap(find.byIcon(Icons.tune));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('App lock'), findsOneWidget);
  });
}
