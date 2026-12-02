import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pump.dart';

void main() {
  final l10n = l10nAr;

  testWidgets('a reason shorter than the minimum is rejected in place', (tester) async {
    String? result;
    await pumpBkd(
      tester,
      Builder(
        builder: (context) => BkdButton(
          label: 'Cancel order',
          variant: BkdButtonVariant.destructive,
          onPressed: () async {
            result = await showBkdReasonDialog(
              context: context,
              title: 'Cancel order',
              message: 'The customer will see the reason.',
              confirmLabel: 'Confirm cancellation',
              minLength: 5,
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Cancel order'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('The customer will see the reason.'), findsOneWidget);

    await tester.tap(find.text('Confirm cancellation'));
    await tester.pump();
    expect(find.text(l10n.common_reasonRequired(5)), findsOneWidget);
    expect(find.byType(AlertDialog), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'abc');
    await tester.tap(find.text('Confirm cancellation'));
    await tester.pump();
    expect(find.text(l10n.common_reasonRequired(5)), findsOneWidget);

    await tester.enterText(find.byType(TextField), '  not needed  ');
    await tester.tap(find.text('Confirm cancellation'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(result, 'not needed');
  });

  testWidgets('cancel returns null and the dialog closes', (tester) async {
    String? result = 'sentinel';
    await pumpBkd(
      tester,
      Builder(
        builder: (context) => BkdButton(
          label: 'Open',
          onPressed: () async {
            result = await showBkdReasonDialog(
              context: context,
              title: 'Cancel order',
              confirmLabel: 'Confirm',
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.common_actionCancel));
    await tester.pumpAndSettle();

    expect(result, isNull);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('the destructive confirm uses the error role', (tester) async {
    await pumpBkd(
      tester,
      Builder(
        builder: (context) => BkdButton(
          label: 'Open',
          onPressed: () =>
              showBkdReasonDialog(context: context, title: 'Cancel order', confirmLabel: 'Confirm'),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    final scheme = Theme.of(tester.element(find.text('Confirm'))).colorScheme;
    final confirm = tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Confirm'));
    expect(confirm.style!.backgroundColor!.resolve(<WidgetState>{}), scheme.error);
  });

  testWidgets('a non-destructive dialog uses the theme button', (tester) async {
    await pumpBkd(
      tester,
      Builder(
        builder: (context) => BkdButton(
          label: 'Open',
          onPressed: () => showBkdReasonDialog(
            context: context,
            title: 'Add a note',
            confirmLabel: 'Save',
            destructive: false,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    final confirm = tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Save'));
    expect(confirm.style, isNull);
  });

  testWidgets('the bottom sheet shows its content and returns a value', (tester) async {
    String? result;
    await pumpBkd(
      tester,
      Builder(
        builder: (context) => BkdButton(
          label: 'Open sheet',
          onPressed: () async {
            result = await showBkdBottomSheet<String>(
              context: context,
              builder: (context) => TextButton(
                onPressed: () => Navigator.of(context).pop('picked'),
                child: const Text('Pick'),
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Open sheet'));
    await tester.pumpAndSettle();
    expect(find.text('Pick'), findsOneWidget);

    await tester.tap(find.text('Pick'));
    await tester.pumpAndSettle();
    expect(result, 'picked');
    expect(find.text('Pick'), findsNothing);
  });

  testWidgets('the dialog hint is localised', (tester) async {
    await pumpBkd(
      tester,
      Builder(
        builder: (context) => BkdButton(
          label: 'Open',
          onPressed: () =>
              showBkdReasonDialog(context: context, title: 'Cancel order', confirmLabel: 'Confirm'),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.common_reasonHint), findsOneWidget);
  });
}
