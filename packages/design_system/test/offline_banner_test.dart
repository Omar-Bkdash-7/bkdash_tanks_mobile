import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pump.dart';

void main() {
  testWidgets('the offline banner shows the localised notice', (tester) async {
    await pumpBkd(tester, const BkdOfflineBanner());

    expect(find.byKey(const Key('offline_banner')), findsOneWidget);
    expect(find.text(l10nAr.offline_banner), findsOneWidget);
    expect(find.byIcon(Icons.wifi_off), findsOneWidget);
  });

  testWidgets('the scope is false by default', (tester) async {
    await pumpBkd(tester, Builder(builder: (context) => Text('${BkdOfflineScope.of(context)}')));
    expect(find.text('false'), findsOneWidget);
  });

  testWidgets('offline disables an idempotent write and explains why', (tester) async {
    var calls = 0;
    await pumpBkd(
      tester,
      BkdOfflineScope(
        offline: true,
        child: BkdIdempotentButton(label: 'Submit', onPressed: () async => calls++),
      ),
    );

    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
    expect(find.byType(BkdOfflineHint), findsOneWidget);
    expect(find.text(l10nAr.offline_actionDisabled), findsOneWidget);

    await tester.tap(find.text('Submit'), warnIfMissed: false);
    await tester.pump();
    expect(calls, 0);
  });

  testWidgets('online leaves the action enabled with no hint', (tester) async {
    var calls = 0;
    await pumpBkd(
      tester,
      BkdOfflineScope(
        offline: false,
        child: BkdIdempotentButton(label: 'Submit', onPressed: () async => calls++),
      ),
    );

    expect(find.byType(BkdOfflineHint), findsNothing);
    await tester.tap(find.text('Submit'));
    await tester.pump();
    expect(calls, 1);
  });
}
