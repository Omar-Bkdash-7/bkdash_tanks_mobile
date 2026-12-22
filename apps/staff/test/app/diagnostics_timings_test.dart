import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/staff_harness.dart';

/// Audit 2.9: request timings collected by the HTTP stack are readable in the
/// staff diagnostics report without any third-party analytics SDK.
void main() {
  testWidgets('diagnostics shows per-endpoint p50/p95 collected this run', (tester) async {
    final module = await pumpStaff(
      tester,
      session: staffSession(permissions: const <String>['sales:read']),
    );
    expect(module.http.timings.snapshot(), isNotEmpty);

    await tester.tap(find.byIcon(Icons.tune));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('settings_diagnostics')),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings_diagnostics')));
    await tester.pumpAndSettle();

    expect(find.text('API timings'), findsOneWidget);
    expect(find.textContaining('GET /v1/auth/me'), findsOneWidget);
    expect(find.textContaining('p50='), findsOneWidget);
    expect(find.textContaining('p95='), findsOneWidget);
  });
}
