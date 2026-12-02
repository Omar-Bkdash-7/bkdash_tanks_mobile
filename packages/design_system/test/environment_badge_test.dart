import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pump.dart';

void main() {
  testWidgets('production is silent', (tester) async {
    await pumpBkd(
      tester,
      EnvironmentBadge(environment: AppEnvironment.prod, child: const Text('content')),
    );

    expect(find.byType(Banner), findsNothing);
    expect(find.text('content'), findsOneWidget);
  });

  testWidgets('a non-production build is marked with its label', (tester) async {
    await pumpBkd(
      tester,
      EnvironmentBadge(environment: AppEnvironment.dev, child: const Text('content')),
    );

    final banner = tester.widget<Banner>(find.byType(Banner));
    expect(banner.message, AppEnvironment.dev.label);
    expect(banner.location, BannerLocation.topEnd);
    expect(banner.color, EnvironmentBadge.colorFor(AppEnvironment.dev));
    expect(find.text('content'), findsOneWidget);
  });

  test('every environment has a ribbon colour', () {
    expect(EnvironmentBadge.colorFor(AppEnvironment.dev), const Color(0xFFB45309));
    expect(EnvironmentBadge.colorFor(AppEnvironment.staging), const Color(0xFF6D28D9));
    expect(EnvironmentBadge.colorFor(AppEnvironment.prod), const Color(0xFF0F766E));
  });
}
