import 'package:phone_numbers_parser/phone_numbers_parser.dart';

/// Why a phone number cannot be sent.
enum PhoneProblem { required, invalid }

/// A stored phone number split into its country and national parts.
final class PhoneNumberParts {
  const PhoneNumberParts({
    required this.isoCode,
    required this.callingCode,
    required this.nationalNumber,
  });

  /// ISO 3166-1 alpha-2, e.g. `SY`.
  final String isoCode;

  /// The digits after `+`, e.g. `963`.
  final String callingCode;

  /// The national significant number, e.g. `999123456`.
  final String nationalNumber;
}

/// The phone rules every app screen uses.
///
/// The two fields a form shows — the country code and the national number. The
/// number is validated against the selected country's numbering plan, not only
/// against the E.164 shape. Syria (+963) is the default.
abstract final class PhoneRules {
  static const String defaultIsoCode = 'SY';
  static const String defaultCallingCode = '963';

  static final RegExp _separators = RegExp(r'[\s\-().]');

  static String _clean(String input) => input.trim().replaceAll(_separators, '');

  static IsoCode? _isoFor(String isoCode) {
    try {
      return IsoCode.fromJson(isoCode.trim().toUpperCase());
    } on PhoneNumberException {
      return null;
    }
  }

  /// The E.164 number [input] describes for the selected country, or null when
  /// it is not a valid number for that country.
  ///
  /// [input] may be the national number of the selected [isoCode] (with or
  /// without its trunk prefix) or a full international number that carries the
  /// selected [callingCode]. A number from another country is refused.
  static String? toE164({
    required String isoCode,
    required String callingCode,
    required String input,
  }) {
    final String value = _clean(input);
    if (value.isEmpty) return null;

    final IsoCode? iso = _isoFor(isoCode);
    if (iso == null) return null;

    final String calling = callingCode.trim().replaceFirst('+', '');
    try {
      final PhoneNumber parsed;
      if (value.startsWith('+') || value.startsWith('00')) {
        final String international = value.startsWith('+') ? value : '+${value.substring(2)}';
        parsed = PhoneNumber.parse(international);
      } else {
        parsed = PhoneNumber.parse(value, destinationCountry: iso);
      }
      if (!parsed.isValid()) return null;
      if (parsed.countryCode != calling) return null;
      return parsed.international;
    } on Object {
      return null;
    }
  }

  /// The problem with [raw] for the selected country, or null when accepted.
  ///
  /// When [required] is false an empty value is accepted.
  static PhoneProblem? problem({
    required String isoCode,
    required String callingCode,
    required String? raw,
    bool required = true,
  }) {
    final String value = raw?.trim() ?? '';
    if (value.isEmpty) return required ? PhoneProblem.required : null;
    return toE164(isoCode: isoCode, callingCode: callingCode, input: value) == null
        ? PhoneProblem.invalid
        : null;
  }

  /// Splits a stored phone into its country and national parts.
  ///
  /// A local number without a country code is read in the default country
  /// ([defaultIsoCode]), so a legacy value such as `0912345678` still opens in
  /// the two fields.
  static PhoneNumberParts parseStored(
    String? value, {
    String defaultIsoCode = PhoneRules.defaultIsoCode,
    String defaultCallingCode = PhoneRules.defaultCallingCode,
  }) {
    final String raw = value == null ? '' : _clean(value);
    if (raw.isEmpty) {
      return PhoneNumberParts(
        isoCode: defaultIsoCode,
        callingCode: defaultCallingCode,
        nationalNumber: '',
      );
    }

    try {
      final PhoneNumber parsed;
      if (raw.startsWith('+') || raw.startsWith('00')) {
        final String international = raw.startsWith('+') ? raw : '+${raw.substring(2)}';
        parsed = PhoneNumber.parse(international);
      } else {
        final IsoCode? iso = _isoFor(defaultIsoCode);
        if (iso == null) return _fallback(raw, defaultIsoCode, defaultCallingCode);
        parsed = PhoneNumber.parse(raw, destinationCountry: iso);
      }
      if (parsed.nsn.isEmpty || parsed.international.length > 16) {
        return _fallback(raw, defaultIsoCode, defaultCallingCode);
      }
      String national = parsed.nsn;
      final bool international = raw.startsWith('+') || raw.startsWith('00');
      if (!parsed.isValid() && !international && national.startsWith('0')) {
        national = national.substring(1);
      }
      return PhoneNumberParts(
        isoCode: parsed.isoCode.name,
        callingCode: parsed.countryCode,
        nationalNumber: national,
      );
    } on Object {
      return _fallback(raw, defaultIsoCode, defaultCallingCode);
    }
  }

  static PhoneNumberParts _fallback(String raw, String defaultIsoCode, String defaultCallingCode) {
    final String digits = raw.replaceAll(RegExp(r'\D'), '');
    final String national = digits.startsWith('0') ? digits.substring(1) : digits;
    return PhoneNumberParts(
      isoCode: defaultIsoCode,
      callingCode: defaultCallingCode,
      nationalNumber: national,
    );
  }
}
