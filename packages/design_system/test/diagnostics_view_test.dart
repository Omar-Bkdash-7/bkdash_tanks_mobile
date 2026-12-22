import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pump.dart';

DiagnosticsReport report({
  List<String> codes = const <String>['corr-2', 'corr-1'],
  List<String> timings = const <String>[],
}) {
  return DiagnosticsReport(
    appName: 'Bkdash customer',
    appVersion: '1.4.0',
    buildNumber: '42',
    environment: 'STAGING',
    apiOrigin: 'https://staging.bkdash.example',
    configVersion: '2026-11-30.1',
    connectivity: 'wifi',
    lastCorrelationIds: codes,
    requestTimings: timings,
    generatedAt: DateTime.utc(2026, 12, 6, 9, 30),
  );
}

void main() {
  testWidgets('shows every diagnostic fact and the recent support codes', (tester) async {
    await pumpBkd(tester, BkdDiagnosticsView(report: report(), onShare: () {}));

    expect(find.text(l10nAr.diagnostics_title), findsOneWidget);
    expect(find.text('Bkdash customer 1.4.0+42'), findsOneWidget);
    expect(find.text('STAGING'), findsOneWidget);
    expect(find.text('https://staging.bkdash.example'), findsOneWidget);
    expect(find.text('2026-11-30.1'), findsOneWidget);
    expect(find.text('wifi'), findsOneWidget);
    expect(find.text('corr-2\ncorr-1'), findsOneWidget);
  });

  testWidgets('says so when no code was recorded', (tester) async {
    await pumpBkd(
      tester,
      BkdDiagnosticsView(
        report: report(codes: const <String>[]),
        onShare: () {},
      ),
    );

    expect(find.text(l10nAr.diagnostics_noCodes), findsOneWidget);
  });

  testWidgets('API timings are shown when present and said plainly when not', (tester) async {
    await pumpBkd(
      tester,
      BkdDiagnosticsView(
        report: report(timings: const <String>['GET /v1/orders p50=42ms p95=118ms n=20']),
        onShare: () {},
      ),
    );

    expect(find.text('GET /v1/orders p50=42ms p95=118ms n=20'), findsOneWidget);
    expect(find.text(l10nAr.diagnostics_timings), findsOneWidget);

    await pumpBkd(tester, BkdDiagnosticsView(report: report(), onShare: () {}));
    expect(find.text(l10nAr.diagnostics_noTimings), findsOneWidget);
  });

  testWidgets('the share action calls back', (tester) async {
    var shares = 0;
    await pumpBkd(tester, BkdDiagnosticsView(report: report(), onShare: () => shares++));

    await tester.tap(find.text(l10nAr.diagnostics_share));
    await tester.pump();

    expect(shares, 1);
  });

  testWidgets('the English locale renders its own labels', (tester) async {
    await pumpBkd(
      tester,
      BkdDiagnosticsView(report: report(), onShare: () {}),
      locale: en,
    );

    expect(find.text('App diagnostics'), findsOneWidget);
    expect(find.text('Share with support'), findsOneWidget);
  });
}
