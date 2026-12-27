import 'dart:async';

import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pump.dart';

void main() {
  group('BkdButton', () {
    testWidgets('primary, secondary and destructive call their callback', (tester) async {
      var taps = 0;
      await pumpBkd(
        tester,
        Column(
          children: [
            BkdButton(label: 'Save', onPressed: () => taps++),
            BkdButton(label: 'Edit', variant: BkdButtonVariant.secondary, onPressed: () => taps++),
            BkdButton(
              label: 'Delete',
              variant: BkdButtonVariant.destructive,
              onPressed: () => taps++,
            ),
          ],
        ),
      );

      expect(find.widgetWithText(FilledButton, 'Save'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'Edit'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Delete'), findsOneWidget);

      for (final label in ['Save', 'Edit', 'Delete']) {
        await tester.tap(find.text(label));
        await tester.pump();
      }
      expect(taps, 3);
    });

    testWidgets('destructive uses the error role', (tester) async {
      await pumpBkd(
        tester,
        BkdButton(label: 'Delete', variant: BkdButtonVariant.destructive, onPressed: () {}),
      );

      final scheme = Theme.of(tester.element(find.text('Delete'))).colorScheme;
      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.style!.backgroundColor!.resolve(<WidgetState>{}), scheme.error);
      expect(button.style!.foregroundColor!.resolve(<WidgetState>{}), scheme.onError);
    });

    testWidgets('loading disables the action and announces itself', (tester) async {
      var taps = 0;
      await pumpBkd(tester, BkdButton(label: 'Save', loading: true, onPressed: () => taps++));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(
        tester
            .widget<CircularProgressIndicator>(find.byType(CircularProgressIndicator))
            .semanticsLabel,
        l10nAr.common_loading,
      );
      expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);

      await tester.tap(find.text('Save'), warnIfMissed: false);
      await tester.pump();
      expect(taps, 0);
    });

    testWidgets('a disabled button has no callback', (tester) async {
      await pumpBkd(tester, const BkdButton(label: 'Save'));
      expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
    });

    testWidgets('every variant meets the 48 dp target', (tester) async {
      await pumpBkd(
        tester,
        Column(
          children: [
            BkdButton(label: 'Primary', onPressed: () {}),
            BkdButton(label: 'Secondary', variant: BkdButtonVariant.secondary, onPressed: () {}),
            BkdButton(
              label: 'Destructive',
              variant: BkdButtonVariant.destructive,
              onPressed: () {},
            ),
          ],
        ),
      );

      for (final element in find.byType(BkdButton).evaluate()) {
        final size = tester.getSize(find.byWidget(element.widget));
        expect(size.height, greaterThanOrEqualTo(48), reason: '${element.widget}');
        expect(size.width, greaterThanOrEqualTo(48), reason: '${element.widget}');
      }
    });

    testWidgets('expand fills the width', (tester) async {
      await pumpBkd(tester, BkdButton(label: 'Continue', expand: true, onPressed: () {}));
      expect(tester.getSize(find.byType(FilledButton)).width, 420);
    });

    testWidgets('an icon sits before the label', (tester) async {
      await pumpBkd(tester, BkdButton(label: 'Add', icon: Icons.add, onPressed: () {}));
      expect(find.byIcon(Icons.add), findsOneWidget);
      expect(find.text('Add'), findsOneWidget);
    });
  });

  group('BkdIdempotentButton', () {
    testWidgets('ignores a second tap while the first is running', (tester) async {
      var calls = 0;
      final completer = Completer<void>();
      await pumpBkd(
        tester,
        BkdIdempotentButton(
          label: 'Submit',
          completedLabel: 'Submitted',
          resetAfter: const Duration(milliseconds: 100),
          onPressed: () {
            calls++;
            return completer.future;
          },
        ),
      );

      await tester.tap(find.text('Submit'));
      await tester.pump();
      expect(calls, 1);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.tap(find.text('Submit'), warnIfMissed: false);
      await tester.pump();
      expect(calls, 1);

      completer.complete();
      await tester.pump();
      expect(find.text('Submitted'), findsOneWidget);
      expect(find.byIcon(Icons.check), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);

      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Submit'), findsOneWidget);
      expect(find.byIcon(Icons.check), findsNothing);
    });

    testWidgets('an error returns to the normal state and is reported', (tester) async {
      Object? reported;
      await pumpBkd(
        tester,
        BkdIdempotentButton(
          label: 'Submit',
          onPressed: () async => throw StateError('nope'),
          onError: (error) => reported = error,
        ),
      );

      await tester.tap(find.text('Submit'));
      await tester.pump();

      expect(reported, isA<StateError>());
      expect(find.text('Submit'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byIcon(Icons.check), findsNothing);
    });

    testWidgets('a null callback stays disabled', (tester) async {
      await pumpBkd(tester, const BkdIdempotentButton(label: 'Submit', onPressed: null));
      expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
    });

    testWidgets('the success icon pops in', (tester) async {
      await pumpBkd(
        tester,
        BkdIdempotentButton(label: 'Submit', completedLabel: 'Submitted', onPressed: () async {}),
        locale: en,
      );

      await tester.tap(find.text('Submit'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Submitted'), findsOneWidget);
      expect(find.byType(TweenAnimationBuilder<double>), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('the success icon renders plainly when motion is reduced', (tester) async {
      await pumpBkd(
        tester,
        BkdIdempotentButton(label: 'Submit', completedLabel: 'Submitted', onPressed: () async {}),
        locale: en,
        disableAnimations: true,
      );

      await tester.tap(find.text('Submit'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Submitted'), findsOneWidget);
      expect(find.byIcon(Icons.check), findsOneWidget);
      expect(find.byType(TweenAnimationBuilder<double>), findsNothing);
    });
  });
}
