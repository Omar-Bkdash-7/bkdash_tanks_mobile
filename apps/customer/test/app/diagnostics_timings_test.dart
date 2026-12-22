import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';

/// Audit 2.9: request timings collected by the HTTP stack are readable in the
/// diagnostics report without any third-party analytics SDK.
void main() {
  testWidgets('diagnostics shows per-endpoint p50/p95 collected this run', (tester) async {
    final TestApp app = await pumpCustomer(tester, session: signedInSession());
    expect(app.module.http.timings.snapshot(), isNotEmpty);

    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('App diagnostics'));
    await tester.pumpAndSettle();

    expect(find.text('API timings'), findsOneWidget);
    expect(find.textContaining('GET /v1/me'), findsOneWidget);
    expect(find.textContaining('p50='), findsOneWidget);
    expect(find.textContaining('p95='), findsOneWidget);
  });
}
