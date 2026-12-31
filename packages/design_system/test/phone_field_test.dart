import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pump.dart';

void main() {
  group('BkdPhoneController', () {
    test('defaults to Syria and validates the national number', () {
      final BkdPhoneController controller = BkdPhoneController();
      addTearDown(controller.dispose);

      expect(controller.country, BkdPhoneCountry.syria);
      expect(controller.dialCodeField.text, '+963');
      expect(controller.numberField.text, isEmpty);
      expect(controller.isEmpty, isTrue);
      expect(controller.problem(), PhoneProblem.required);
      expect(controller.problem(required: false), isNull);

      controller.numberField.text = '0933111222';

      expect(controller.text, '0933111222');
      expect(controller.e164, '+963933111222');
      expect(controller.problem(), isNull);
    });

    test('loads a stored international number into its country and national parts', () {
      final BkdPhoneController controller = BkdPhoneController(initialValue: '+1 (201) 555-0123');
      addTearDown(controller.dispose);

      expect(controller.country.isoCode, 'US');
      expect(controller.country.callingCode, '1');
      expect(controller.dialCodeField.text, '+1');
      expect(controller.numberField.text, '2015550123');
      expect(controller.e164, '+12015550123');
    });

    test('loads a legacy local number under the default country', () {
      final BkdPhoneController controller = BkdPhoneController(initialValue: '0912345678');
      addTearDown(controller.dispose);

      expect(controller.country, BkdPhoneCountry.syria);
      expect(controller.numberField.text, '912345678');
      expect(controller.e164, isNull, reason: '091 is not a valid Syrian mobile prefix');
    });

    test('setCountry updates the dial code and notifies listeners', () {
      final BkdPhoneController controller = BkdPhoneController();
      addTearDown(controller.dispose);
      var notifications = 0;
      controller.addListener(() => notifications++);

      controller.setCountry(const BkdPhoneCountry(isoCode: 'US', callingCode: '1'));
      controller.setCountry(const BkdPhoneCountry(isoCode: 'US', callingCode: '1'));

      expect(controller.country.isoCode, 'US');
      expect(controller.dialCode, '+1');
      expect(controller.dialCodeField.text, '+1');
      expect(notifications, 1);
    });
  });

  group('BkdPhoneField', () {
    testWidgets('shows the country code and reports the E.164 number as the person types', (
      tester,
    ) async {
      final BkdPhoneController controller = BkdPhoneController();
      addTearDown(controller.dispose);
      final List<String> changes = <String>[];

      await pumpBkd(
        tester,
        BkdPhoneField(
          controller: controller,
          fieldKey: const Key('phone'),
          countryKey: const Key('country'),
          onChanged: changes.add,
        ),
      );

      expect(find.byKey(const Key('country')), findsOneWidget);
      expect(find.byKey(const Key('phone')), findsOneWidget);
      expect(find.text('+963'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('phone')), '933111222');
      await tester.pump();

      expect(changes.last, '+963933111222');
      expect(controller.e164, '+963933111222');
    });

    testWidgets('opens the country picker and applies the selected country', (tester) async {
      final BkdPhoneController controller = BkdPhoneController();
      addTearDown(controller.dispose);
      BkdPhoneCountry? selected;

      await pumpBkd(
        tester,
        BkdPhoneField(
          controller: controller,
          fieldKey: const Key('phone'),
          countryKey: const Key('country'),
          onCountryChanged: (country) => selected = country,
          picker: (_) async => const BkdPhoneCountry(isoCode: 'US', callingCode: '1'),
        ),
      );

      await tester.tap(find.byKey(const Key('country')));
      await tester.pumpAndSettle();

      expect(controller.country.isoCode, 'US');
      expect(controller.dialCode, '+1');
      expect(selected?.isoCode, 'US');
      expect(find.text('+1'), findsOneWidget);
    });

    testWidgets('a dismissed picker leaves the selected country unchanged', (tester) async {
      final BkdPhoneController controller = BkdPhoneController();
      addTearDown(controller.dispose);
      var changed = 0;

      await pumpBkd(
        tester,
        BkdPhoneField(
          controller: controller,
          countryKey: const Key('country'),
          picker: (_) async => null,
          onCountryChanged: (_) => changed++,
        ),
      );

      await tester.tap(find.byKey(const Key('country')));
      await tester.pumpAndSettle();

      expect(controller.country, BkdPhoneCountry.syria);
      expect(changed, 0);
    });

    testWidgets('pasting a full international number moves the country code', (tester) async {
      final BkdPhoneController controller = BkdPhoneController();
      addTearDown(controller.dispose);
      final List<String> changes = <String>[];

      await pumpBkd(
        tester,
        BkdPhoneField(
          controller: controller,
          fieldKey: const Key('phone'),
          countryKey: const Key('country'),
          onChanged: changes.add,
        ),
      );

      await tester.enterText(find.byKey(const Key('phone')), '+1 (201) 555-0123');
      await tester.pump();

      expect(controller.country.isoCode, 'US');
      expect(controller.dialCodeField.text, '+1');
      expect(controller.numberField.text, '2015550123');
      expect(changes.last, '+12015550123');
    });

    testWidgets('a validator and errorText render through the form', (tester) async {
      final GlobalKey<FormState> form = GlobalKey<FormState>();
      final BkdPhoneController controller = BkdPhoneController();
      addTearDown(controller.dispose);

      await pumpBkd(
        tester,
        Form(
          key: form,
          child: BkdPhoneField(
            controller: controller,
            fieldKey: const Key('phone'),
            validator: (value) => (value ?? '').trim().isEmpty ? 'Required' : null,
          ),
        ),
      );

      expect(form.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Required'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('phone')), '933111222');
      expect(form.currentState!.validate(), isTrue);
    });

    testWidgets('a disabled field cannot open the picker', (tester) async {
      final BkdPhoneController controller = BkdPhoneController();
      addTearDown(controller.dispose);
      var picked = 0;

      await pumpBkd(
        tester,
        BkdPhoneField(
          controller: controller,
          countryKey: const Key('country'),
          enabled: false,
          picker: (_) async {
            picked++;
            return null;
          },
        ),
      );

      await tester.tap(find.byKey(const Key('country')), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(picked, 0);
    });
  });
}
