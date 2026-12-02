import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_customer/app/app.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

AppConfig configFor(String environment) =>
    AppConfig.fromDefines(rawEnvironment: environment, rawApiBaseUrl: 'https://api.bkdash.example');

/// The ribbon paints its text instead of building one, and the framework's
/// `DEBUG` banner is a `Banner` too, so ignore that one by message.
Iterable<Banner> environmentBanners(WidgetTester tester) =>
    tester.widgetList<Banner>(find.byType(Banner)).where((banner) => banner.message != 'DEBUG');

void main() {
  testWidgets('a dev build shows its environment badge and its origin', (tester) async {
    await tester.pumpWidget(BkdashCustomerApp(config: configFor('dev')));

    expect(environmentBanners(tester).single.message, 'DEV');
    expect(find.textContaining('api.bkdash.example'), findsOneWidget);
  });

  testWidgets('the shared customer theme is applied', (tester) async {
    await tester.pumpWidget(BkdashCustomerApp(config: configFor('dev')));

    final context = tester.element(find.text('Bkdash customer'));
    final theme = Theme.of(context);
    expect(theme.extension<BkdColors>(), isNotNull);
    expect(theme.textTheme.bodyMedium!.fontFamily, BkdTypography.fontFamily);
    expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).darkTheme, isNotNull);
  });

  testWidgets('a staging build is badged, a production build is not', (tester) async {
    await tester.pumpWidget(BkdashCustomerApp(config: configFor('staging')));
    expect(environmentBanners(tester).single.message, 'STAGING');

    await tester.pumpWidget(BkdashCustomerApp(config: configFor('prod')));
    expect(environmentBanners(tester), isEmpty);
  });
}
