import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';

import 'checkout_draft.dart';
import 'customer_order.dart';

/// The factory's calendar, so "today" is the factory's day, never the device's.
///
/// `/v1/config` publishes the zone as an IANA name (`Asia/Damascus`); the
/// contract's own documents use a fixed offset. Both are accepted: an offset is
/// parsed directly, a name from the small table the app ships, and anything
/// else falls back to UTC with the name kept for diagnostics.
final class FactoryCalendar {
  const FactoryCalendar({required this.timezone, required this.zone});

  factory FactoryCalendar.fromTimezone(String timezone) {
    return FactoryCalendar(timezone: timezone, zone: _zoneFor(timezone));
  }

  final String timezone;
  final FactoryZone zone;

  /// The factory's current day for [nowUtc].
  BusinessDate today(DateTime nowUtc) => zone.businessDate(nowUtc);

  /// The first day a new order may ask for: the factory's today.
  BusinessDate earliestRequestedDate(DateTime nowUtc) => today(nowUtc);

  /// The factory wall clock of [instant], the value a date picker shows.
  DateTime wallClock(DateTime instant) => zone.toFactory(instant);

  /// The instant of [date]'s midnight in the factory zone.
  DateTime midnightUtc(BusinessDate date) => date.asUtcInstant.subtract(zone.offset);

  static FactoryZone _zoneFor(String timezone) {
    final String value = timezone.trim();
    try {
      return FactoryZone.parse(value);
    } on FormatException {
      // Not an offset; try the shipped names.
    }
    final Duration? offset = _namedOffsets[value.toUpperCase()];
    return FactoryZone(offset ?? Duration.zero);
  }

  /// The zones this deployment names today. A name that is not here is not a
  /// guess: UTC is the contract's fallback and the day boundary is still
  /// measured from an explicit instant, never from the device's clock.
  static const Map<String, Duration> _namedOffsets = <String, Duration>{
    'UTC': Duration.zero,
    'GMT': Duration.zero,
    'ASIA/DAMASCUS': Duration(hours: 3),
    'ASIA/BEIRUT': Duration(hours: 3),
    'ASIA/AMMAN': Duration(hours: 3),
    'ASIA/BAGHDAD': Duration(hours: 3),
    'ASIA/RIYADH': Duration(hours: 3),
    'ASIA/KUWAIT': Duration(hours: 3),
    'ASIA/DOHA': Duration(hours: 3),
    'ASIA/DUBAI': Duration(hours: 4),
    'ASIA/MUSCAT': Duration(hours: 4),
    'EUROPE/ISTANBUL': Duration(hours: 3),
    'AFRICA/CAIRO': Duration(hours: 2),
  };
}

/// The checkout form's rules, mirroring the contract.
///
/// The date rule is the one that needs care: it is compared against the
/// factory's calendar day of the server's clock, so an order placed at 00:30 in
/// the factory's zone may already be "yesterday" by UTC and must still be
/// refused.
abstract final class CheckoutRules {
  /// `deliveryAddress`: the contract accepts up to 500 characters.
  static const int maxAddressLength = 500;

  /// `deliveryContactName`: the same 1–120 shape as a full name.
  static const int maxContactNameLength = 120;

  /// `customerNote`: room for an instruction, not a document.
  static const int maxNoteLength = 500;

  /// Every problem the form can show for one draft.
  static Map<CheckoutField, CheckoutProblem?> validate({
    required FulfilmentMethod method,
    required String? address,
    required String? contactName,
    required String? contactPhone,
    String contactIsoCode = PhoneRules.defaultIsoCode,
    String contactCallingCode = PhoneRules.defaultCallingCode,
    required BusinessDate? requestedDate,
    required BusinessDate factoryToday,
  }) {
    return <CheckoutField, CheckoutProblem?>{
      CheckoutField.address: method == FulfilmentMethod.delivery ? addressProblem(address) : null,
      CheckoutField.contactName: method == FulfilmentMethod.delivery
          ? contactNameProblem(contactName)
          : null,
      CheckoutField.contactPhone: method == FulfilmentMethod.delivery
          ? contactPhoneProblem(
              contactPhone,
              isoCode: contactIsoCode,
              callingCode: contactCallingCode,
            )
          : null,
      CheckoutField.requestedDate: dateProblem(requestedDate, factoryToday),
    };
  }

  static CheckoutProblem? addressProblem(String? raw) {
    final String value = raw?.trim() ?? '';
    if (value.isEmpty) return CheckoutProblem.required;
    if (value.length > maxAddressLength) return CheckoutProblem.tooLong;
    return null;
  }

  static CheckoutProblem? contactNameProblem(String? raw) {
    final String value = raw?.trim() ?? '';
    if (value.isEmpty) return CheckoutProblem.required;
    if (value.length > maxContactNameLength) return CheckoutProblem.tooLong;
    return null;
  }

  static CheckoutProblem? contactPhoneProblem(
    String? raw, {
    String isoCode = PhoneRules.defaultIsoCode,
    String callingCode = PhoneRules.defaultCallingCode,
  }) {
    final PhoneProblem? problem = PhoneRules.problem(
      isoCode: isoCode,
      callingCode: callingCode,
      raw: raw,
    );
    return switch (problem) {
      null => null,
      PhoneProblem.required => CheckoutProblem.required,
      PhoneProblem.invalid => CheckoutProblem.invalidPhone,
    };
  }

  /// A requested day may be today or later, never a past factory day.
  static CheckoutProblem? dateProblem(BusinessDate? requestedDate, BusinessDate factoryToday) {
    if (requestedDate == null) return null;
    return requestedDate.isBefore(factoryToday) ? CheckoutProblem.dateInPast : null;
  }

  /// Note length, as a problem the form can show next to the field.
  static CheckoutProblem? noteProblem(String? raw) {
    final String value = raw?.trim() ?? '';
    if (value.length > maxNoteLength) return CheckoutProblem.tooLong;
    return null;
  }
}
