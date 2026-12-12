import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_staff/features/sales/presentation/sales_currency_switch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pumpSwitch(
  WidgetTester tester, {
  required String selected,
  required ValueChanged<String> onChanged,
  String? label,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: BkdTheme.light(brand: BkdBrand.staff),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: Scaffold(
        body: SalesCurrencySwitch(
          currencies: const <String>['SYP', 'USD'],
          selected: selected,
          onChanged: onChanged,
          label: label,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('reports the chosen currency', (tester) async {
    String? chosen;
    await _pumpSwitch(tester, selected: 'SYP', onChanged: (value) => chosen = value);

    expect(find.text('SYP'), findsOneWidget);
    expect(find.text('USD'), findsOneWidget);

    await tester.tap(find.text('USD'));
    await tester.pump();
    expect(chosen, 'USD');
  });

  testWidgets('the label names the switch when the screen has no header for it', (tester) async {
    await _pumpSwitch(tester, selected: 'SYP', label: 'Settlement currency', onChanged: (_) {});

    expect(find.text('Settlement currency'), findsOneWidget);
    expect(find.byType(SegmentedButton<String>), findsOneWidget);
  });

  testWidgets('without a label it is only the switch', (tester) async {
    await _pumpSwitch(tester, selected: 'SYP', onChanged: (_) {});

    expect(find.text('Settlement currency'), findsNothing);
    expect(find.byType(SegmentedButton<String>), findsOneWidget);
  });
}
