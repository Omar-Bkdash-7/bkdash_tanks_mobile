import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pump.dart';

void main() {
  testWidgets('the screen shows the report and copies it for support', (tester) async {
    final DiagnosticsReport report = DiagnosticsReport(
      appName: 'Bkdash staff',
      appVersion: '2.1.0',
      buildNumber: '77',
      environment: 'PROD',
      apiOrigin: 'https://api.bkdash.example',
      lastCorrelationIds: const <String>['corr-1'],
      generatedAt: DateTime.utc(2026, 12, 6, 10),
    );

    final List<MethodCall> calls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (
      MethodCall call,
    ) async {
      calls.add(call);
      return null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await pumpBkd(tester, BkdDiagnosticsScreen(report: report));

    expect(find.widgetWithText(AppBar, l10nAr.diagnostics_title), findsOneWidget);
    expect(find.text('Bkdash staff 2.1.0+77'), findsOneWidget);

    await tester.tap(find.text(l10nAr.diagnostics_share));
    await tester.pumpAndSettle();

    final MethodCall copy = calls.singleWhere(
      (MethodCall call) => call.method == 'Clipboard.setData',
    );
    expect((copy.arguments as Map<Object?, Object?>)['text'], contains('Bkdash staff 2.1.0+77'));
    expect(find.text(l10nAr.diagnostics_copied), findsOneWidget);
  });
}
