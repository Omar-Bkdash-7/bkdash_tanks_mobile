/// The calling code the phone field composes with.
///
/// The picker's own `Country` type stops at the picker file, so the form and its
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
