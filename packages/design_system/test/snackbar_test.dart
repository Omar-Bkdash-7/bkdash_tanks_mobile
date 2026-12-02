import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pump.dart';

void main() {
  final l10n = l10nAr;

  testWidgets('success is transient', (tester) async {
    await pumpBkd(
      tester,
      Builder(
        builder: (context) =>
            BkdButton(label: 'Save', onPressed: () => BkdSnackBars.success(context, 'Saved')),
      ),
    );

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Saved'), findsOneWidget);
    expect(tester.widget<SnackBar>(find.byType(SnackBar)).duration, const Duration(seconds: 3));

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsNothing);
  });

  testWidgets('info stays a little longer', (tester) async {
    await pumpBkd(
      tester,
      Builder(
        builder: (context) =>
            BkdButton(label: 'Show', onPressed: () => BkdSnackBars.info(context, 'Heads up')),
      ),
    );

    await tester.tap(find.text('Show'));
    await tester.pumpAndSettle();

    expect(tester.widget<SnackBar>(find.byType(SnackBar)).duration, const Duration(seconds: 4));

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Heads up'), findsNothing);
  });

  testWidgets('an error persists and offers a retry', (tester) async {
    var retried = 0;
    await pumpBkd(
      tester,
      Builder(
        builder: (context) => BkdButton(
          label: 'Save',
          variant: BkdButtonVariant.destructive,
          onPressed: () => BkdSnackBars.error(context, 'Could not save', onRetry: () => retried++),
        ),
      ),
    );

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
    expect(snackBar.duration, const Duration(days: 1));
    expect(find.text('Could not save'), findsOneWidget);
    expect(find.text(l10n.common_actionRetry), findsOneWidget);

    await tester.tap(find.text(l10n.common_actionRetry));
    await tester.pumpAndSettle();
    expect(retried, 1);
  });

  testWidgets('an error without retry has no action', (tester) async {
    await pumpBkd(
      tester,
      Builder(
        builder: (context) => BkdButton(
          label: 'Save',
          onPressed: () => BkdSnackBars.error(context, 'Could not save'),
        ),
      ),
    );

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(tester.widget<SnackBar>(find.byType(SnackBar)).action, isNull);

    await tester.pump(const Duration(days: 1));
    await tester.pumpAndSettle();
  });

  testWidgets('a newer message replaces the old one instead of stacking', (tester) async {
    await pumpBkd(
      tester,
      Column(
        children: [
          Builder(
            builder: (context) => BkdButton(
              label: 'Success',
              onPressed: () => BkdSnackBars.success(context, 'Saved'),
            ),
          ),
          Builder(
            builder: (context) => BkdButton(
              label: 'Error',
              variant: BkdButtonVariant.destructive,
              onPressed: () => BkdSnackBars.error(context, 'Could not save'),
            ),
          ),
        ],
      ),
    );

    await tester.tap(find.text('Success'));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);

    await tester.tap(find.text('Error'));
    await tester.pumpAndSettle();

    expect(find.text('Could not save'), findsOneWidget);
    expect(find.text('Saved'), findsNothing);

    await tester.pump(const Duration(days: 1));
    await tester.pumpAndSettle();
  });
}
