import 'dart:async';

import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The calling code the phone field composes with.
///
/// The picker's own [Country] type stops at this file, so the form and its
/// tests never depend on the package's data model.
final class PhoneCountry {
  const PhoneCountry({required this.isoCode, required this.callingCode});

  /// Syria, the form's default (design/05).
  static const PhoneCountry syria = PhoneCountry(isoCode: 'SY', callingCode: '963');

  /// ISO 3166-1 alpha-2, used to put the country among the favourites.
  final String isoCode;

  /// The digits after `+`, e.g. `963`.
  final String callingCode;

  /// The number as the field shows it, e.g. `+963`.
  String get dialCode => '+$callingCode';
}

/// Opens the country list and resolves with the chosen country, or null when
/// the sheet is dismissed.
///
/// It is a seam, not a direct call at the use site: a widget test selects a
/// country without driving the third-party sheet, and a change of picker stays
/// a change of this one function.
typedef PhoneCountryPicker = Future<PhoneCountry?> Function(BuildContext context);

final phoneCountryPickerProvider = Provider<PhoneCountryPicker>((ref) {
  return showPhoneCountryPicker;
});

/// The production picker: the bundled country list, themed by the app.
Future<PhoneCountry?> showPhoneCountryPicker(BuildContext context) async {
  final Completer<PhoneCountry?> selection = Completer<PhoneCountry?>();
  final ThemeData theme = Theme.of(context);
  final AppLocalizations strings = AppLocalizations.of(context);

  showCountryPicker(
    context: context,
    showPhoneCode: true,
    searchAutofocus: false,
    useSafeArea: true,
    favorite: <String>[PhoneCountry.syria.isoCode],
    countryListTheme: CountryListThemeData(
      backgroundColor: theme.colorScheme.surface,
      textStyle: theme.textTheme.bodyLarge,
      searchTextStyle: theme.textTheme.bodyLarge,
      flagSize: 22,
      borderRadius: BkdRadii.lgAll,
      bottomSheetHeight: MediaQuery.sizeOf(context).height * 0.85,
      inputDecoration: InputDecoration(
        hintText: strings.auth_register_country_search,
        prefixIcon: const Icon(Icons.search),
      ),
    ),
    onSelect: (Country country) {
      if (selection.isCompleted) return;
      selection.complete(
        PhoneCountry(isoCode: country.countryCode, callingCode: country.phoneCode),
      );
    },
    onClosed: () {
      // Dismissed without a selection: the form keeps its previous country.
      if (!selection.isCompleted) selection.complete(null);
    },
  );

  return selection.future;
}
