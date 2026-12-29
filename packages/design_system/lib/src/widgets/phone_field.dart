import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tokens/bkd_tokens.dart';
import 'fields.dart';

/// The localizations the phone country picker needs for its country names.
const LocalizationsDelegate<dynamic> bkdCountryLocalizationsDelegate =
    CountryLocalizations.delegate;

/// A country the phone field can select: its ISO code and its calling code.
@immutable
final class BkdPhoneCountry {
  const BkdPhoneCountry({required this.isoCode, required this.callingCode});

  /// Syria, the default of every phone field.
  static const BkdPhoneCountry syria = BkdPhoneCountry(isoCode: 'SY', callingCode: '963');

  /// ISO 3166-1 alpha-2, e.g. `SY`.
  final String isoCode;

  /// The digits after `+`, e.g. `963`.
  final String callingCode;

  /// The number as the country field shows it, e.g. `+963`.
  String get dialCode => '+$callingCode';

  @override
  bool operator ==(Object other) =>
      other is BkdPhoneCountry && other.isoCode == isoCode && other.callingCode == callingCode;

  @override
  int get hashCode => Object.hash(isoCode, callingCode);
}

/// Opens the country list and resolves with the chosen country, or null when
/// the sheet is dismissed.
typedef BkdCountryPicker = Future<BkdPhoneCountry?> Function(BuildContext context);

/// The bundled country list, themed by the app.
Future<BkdPhoneCountry?> showBkdPhoneCountryPicker(BuildContext context) async {
  final Completer<BkdPhoneCountry?> selection = Completer<BkdPhoneCountry?>();
  final ThemeData theme = Theme.of(context);
  final AppLocalizations strings = AppLocalizations.of(context);

  showCountryPicker(
    context: context,
    showPhoneCode: true,
    searchAutofocus: false,
    useSafeArea: true,
    favorite: <String>[BkdPhoneCountry.syria.isoCode],
    countryListTheme: CountryListThemeData(
      backgroundColor: theme.colorScheme.surface,
      textStyle: theme.textTheme.bodyLarge,
      searchTextStyle: theme.textTheme.bodyLarge,
      flagSize: 22,
      borderRadius: BkdRadii.lgAll,
      bottomSheetHeight: MediaQuery.sizeOf(context).height * 0.85,
      inputDecoration: InputDecoration(
        hintText: strings.phone_countrySearch,
        prefixIcon: const Icon(Icons.search),
      ),
    ),
    onSelect: (Country country) {
      if (selection.isCompleted) return;
      selection.complete(
        BkdPhoneCountry(isoCode: country.countryCode, callingCode: country.phoneCode),
      );
    },
    onClosed: () {
      if (!selection.isCompleted) selection.complete(null);
    },
  );

  return selection.future;
}

/// The state of one [BkdPhoneField]: the country code and the national number.
///
/// The controller holds both text fields, so a form reads the E.164 value from
/// [e164] and checks [problem] against the selected country.
final class BkdPhoneController extends ChangeNotifier {
  BkdPhoneController({
    String? initialValue,
    BkdPhoneCountry initialCountry = BkdPhoneCountry.syria,
  }) {
    final PhoneNumberParts parts = PhoneRules.parseStored(
      initialValue,
      defaultIsoCode: initialCountry.isoCode,
      defaultCallingCode: initialCountry.callingCode,
    );
    _country = BkdPhoneCountry(
      isoCode: parts.isoCode.isEmpty ? initialCountry.isoCode : parts.isoCode,
      callingCode: parts.callingCode.isEmpty ? initialCountry.callingCode : parts.callingCode,
    );
    dialCodeField.text = _country.dialCode;
    numberField.text = parts.nationalNumber;
    numberField.addListener(notifyListeners);
  }

  late BkdPhoneCountry _country;

  /// The country code field text, e.g. `+963`.
  final TextEditingController dialCodeField = TextEditingController();

  /// The national number field text.
  final TextEditingController numberField = TextEditingController();

  /// The country the number is validated against.
  BkdPhoneCountry get country => _country;

  /// The dial code as shown in the first field.
  String get dialCode => _country.dialCode;

  /// Whether the national number field is empty.
  bool get isEmpty => numberField.text.trim().isEmpty;

  /// The raw text typed in the number field.
  String get text => numberField.text.trim();

  /// The E.164 number for the selected country, or null when invalid.
  String? get e164 => PhoneRules.toE164(
    isoCode: _country.isoCode,
    callingCode: _country.callingCode,
    input: numberField.text,
  );

  /// The problem with the current value for the selected country.
  PhoneProblem? problem({bool required = true}) => PhoneRules.problem(
    isoCode: _country.isoCode,
    callingCode: _country.callingCode,
    raw: numberField.text,
    required: required,
  );

  /// Changes the selected country and updates the country code field.
  void setCountry(BkdPhoneCountry country) {
    if (_country == country) return;
    _country = country;
    dialCodeField.text = country.dialCode;
    notifyListeners();
  }

  @override
  void dispose() {
    numberField.removeListener(notifyListeners);
    dialCodeField.dispose();
    numberField.dispose();
    super.dispose();
  }
}

/// Two phone fields: the country code (default `+963`) and the phone number.
///
/// The country code field opens the bundled country list. The number field is
/// validated against the selected country's numbering plan, not only against
/// the E.164 shape. A pasted full international number moves the country code
/// and fills the national part when it is valid.
class BkdPhoneField extends StatefulWidget {
  const BkdPhoneField({
    super.key,
    required this.controller,
    this.fieldKey,
    this.countryKey,
    this.label,
    this.dialCodeLabel,
    this.hint,
    this.enabled = true,
    this.errorText,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.onCountryChanged,
    this.picker,
  });

  final BkdPhoneController controller;

  /// Key of the number field, so tests find the input they type into.
  final Key? fieldKey;

  /// Key of the country code field.
  final Key? countryKey;

  /// Label of the number field; defaults to the shared "Phone number".
  final String? label;

  /// Label of the country code field; defaults to the shared "Country code".
  final String? dialCodeLabel;

  final String? hint;
  final bool enabled;

  /// The error shown under the number field by a form that validates manually.
  final String? errorText;

  /// The Form validator of the number field.
  final FormFieldValidator<String>? validator;

  /// Called with the current E.164 value (or the raw text when incomplete).
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// Called after the city/country picker changes the selected country.
  final ValueChanged<BkdPhoneCountry>? onCountryChanged;

  /// The country picker seam; defaults to the bundled list.
  final BkdCountryPicker? picker;

  @override
  State<BkdPhoneField> createState() => _BkdPhoneFieldState();
}

class _BkdPhoneFieldState extends State<BkdPhoneField> {
  Future<void> _pickCountry() async {
    final BkdCountryPicker pick = widget.picker ?? showBkdPhoneCountryPicker;
    final BkdPhoneCountry? chosen = await pick(context);
    if (!mounted || chosen == null) return;
    widget.controller.setCountry(chosen);
    widget.onCountryChanged?.call(chosen);
  }

  void _onChanged(String value) {
    final String trimmed = value.trim();
    if (trimmed.startsWith('+') || trimmed.startsWith('00')) {
      final PhoneNumberParts parts = PhoneRules.parseStored(trimmed);
      final String? e164 = PhoneRules.toE164(
        isoCode: parts.isoCode,
        callingCode: parts.callingCode,
        input: '+${parts.callingCode}${parts.nationalNumber}',
      );
      if (e164 != null) {
        widget.controller.setCountry(
          BkdPhoneCountry(isoCode: parts.isoCode, callingCode: parts.callingCode),
        );
        widget.controller.numberField.value = TextEditingValue(
          text: parts.nationalNumber,
          selection: TextSelection.collapsed(offset: parts.nationalNumber.length),
        );
        widget.onChanged?.call(e164);
        return;
      }
    }
    widget.onChanged?.call(widget.controller.e164 ?? value);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              width: 112,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: BkdTextField(
                  key: widget.countryKey,
                  controller: widget.controller.dialCodeField,
                  label: widget.dialCodeLabel ?? l10n.phone_countryCode,
                  readOnly: true,
                  enabled: widget.enabled,
                  onTap: widget.enabled ? _pickCountry : null,
                  suffix: const Icon(Icons.arrow_drop_down),
                ),
              ),
            ),
            const SizedBox(width: BkdSpacing.sm),
            Expanded(
              child: BkdTextField(
                key: widget.fieldKey,
                controller: widget.controller.numberField,
                label: widget.label ?? l10n.phone_number,
                hint: widget.hint,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-()\s]')),
                  LengthLimitingTextInputFormatter(20),
                ],
                enabled: widget.enabled,
                errorText: widget.errorText,
                validator: widget.validator,
                onChanged: _onChanged,
                onSubmitted: widget.onSubmitted,
              ),
            ),
          ],
        );
      },
    );
  }
}
