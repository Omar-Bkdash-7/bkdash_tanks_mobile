import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pump.dart';

void main() {
  group('BkdTextField', () {
    testWidgets('shows label, hint and helper', (tester) async {
      await pumpBkd(
        tester,
        const BkdTextField(
          label: 'Customer',
          hint: 'Al Noor',
          helperText: 'As written on the contract',
        ),
      );

      expect(find.text('Customer'), findsOneWidget);
      expect(find.text('Al Noor'), findsOneWidget);
      expect(find.text('As written on the contract'), findsOneWidget);
    });

    testWidgets('shows an error instead of the helper', (tester) async {
      await pumpBkd(
        tester,
        const BkdTextField(
          label: 'Customer',
          helperText: 'As written on the contract',
          errorText: 'Required',
        ),
      );

      expect(find.text('Required'), findsOneWidget);
      expect(find.text('As written on the contract'), findsNothing);
    });

    testWidgets('reports changes and submissions', (tester) async {
      final changed = <String>[];
      final submitted = <String>[];
      await pumpBkd(
        tester,
        BkdTextField(label: 'Customer', onChanged: changed.add, onSubmitted: submitted.add),
      );

      await tester.enterText(find.byType(TextFormField), 'Al Noor');
      expect(changed, ['Al Noor']);

      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(submitted, ['Al Noor']);
    });

    testWidgets('a validator renders its message through the form', (tester) async {
      final formKey = GlobalKey<FormState>();
      await pumpBkd(
        tester,
        Form(
          key: formKey,
          child: BkdTextField(
            label: 'Customer',
            validator: (value) => (value ?? '').isEmpty ? 'Required' : null,
          ),
        ),
      );

      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Required'), findsOneWidget);
    });

    testWidgets('disabled and read-only fields cannot be edited', (tester) async {
      await pumpBkd(
        tester,
        Column(
          children: [
            const BkdTextField(label: 'Disabled', enabled: false),
            const BkdTextField(label: 'Read only', readOnly: true),
          ],
        ),
      );

      final fields = tester.widgetList<TextFormField>(find.byType(TextFormField)).toList();
      expect(fields[0].enabled, isFalse);

      final textFields = tester.widgetList<TextField>(find.byType(TextField)).toList();
      expect(textFields[1].readOnly, isTrue);
    });

    testWidgets('a suffix widget wins over suffix text', (tester) async {
      await pumpBkd(
        tester,
        const BkdTextField(label: 'Amount', suffixText: 'SYP', suffix: Icon(Icons.calculate)),
      );

      expect(find.text('SYP'), findsNothing);
      expect(find.byIcon(Icons.calculate), findsOneWidget);
    });

    testWidgets('an initial value is used when no controller is passed', (tester) async {
      await pumpBkd(tester, const BkdTextField(label: 'Customer', initialValue: 'Al Noor'));
      expect(find.text('Al Noor'), findsOneWidget);
    });
  });

  group('BkdNumericField', () {
    testWidgets('accepts only digits, separators and a sign', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await pumpBkd(tester, BkdNumericField(label: 'Amount', controller: controller));

      await tester.enterText(find.byType(TextFormField), 'abc-12.50');
      expect(controller.text, '-12.50');
    });

    testWidgets('aligns the value to the reading edge with tabular figures', (tester) async {
      await pumpBkd(tester, const BkdNumericField(label: 'Amount'));

      final editable = tester.widget<EditableText>(find.byType(EditableText));
      expect(editable.textAlign, TextAlign.end);
      expect(
        editable.keyboardType,
        const TextInputType.numberWithOptions(decimal: true, signed: true),
      );
      expect(editable.style.fontFeatures!.map((feature) => feature.feature), contains('tnum'));
    });

    testWidgets('uses the numeric keyboard for every kind', (tester) async {
      await pumpBkd(
        tester,
        Column(
          children: [
            const BkdNumericField(label: 'Money', kind: BkdNumericKind.money),
            const BkdNumericField(label: 'Quantity', kind: BkdNumericKind.quantity),
            const BkdNumericField(label: 'Rate', kind: BkdNumericKind.rate),
          ],
        ),
      );

      for (final editable in tester.widgetList<EditableText>(find.byType(EditableText))) {
        expect(
          editable.keyboardType,
          const TextInputType.numberWithOptions(decimal: true, signed: true),
        );
        expect(editable.textAlign, TextAlign.end);
      }
    });

    testWidgets('a suffix shows the currency code', (tester) async {
      await pumpBkd(tester, const BkdNumericField(label: 'Amount', suffixText: 'SYP'));
      expect(find.text('SYP'), findsOneWidget);
    });
  });
}
