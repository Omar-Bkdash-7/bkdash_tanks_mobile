import 'package:bkdash_core/bkdash_core.dart' as core;

import 'email_rules.dart';

export 'email_rules.dart';

/// The message language the account is created with — the contract's `locale`.
///
/// It is deliberately not the app's UI language type: a person may read the
/// interface in one language and prefer account messages in the other.
enum RegistrationLocale { ar, en }

/// Why a full name cannot be sent.
enum NameProblem { required, tooLong }

/// Why a phone number cannot be sent.
enum PhoneProblem { required, invalid }

/// The registration fields the backend can refuse by path.
enum RegistrationField {
  email('email'),
  fullName('fullName'),
  phone('phone');

  const RegistrationField(this.path);

  /// The path the gateway's validation issues use.
  final String path;

  /// The field for a contract path, or null when the path is not a form field.
  static RegistrationField? fromPath(String path) {
    for (final field in values) {
      if (field.path == path) return field;
    }
    return null;
  }
}

/// What the client checks before it sends a registration.
///
/// These mirror `authRegisterMessageSchema` in the backend contract
/// (`libs/contracts/src/rpc.ts`): `z.email().max(254)`, a trimmed full name of
/// 1–120 characters, ITU-T E.164 for the phone, and the two locales. The client
/// is stricter in presentation only — it names the wrong field early — but the
/// server remains the authority, so every rule here also accepts what the
/// contract accepts.
abstract final class RegistrationRules {
  /// `z.email().max(254)`.
  static const int maxEmailLength = EmailRules.maxLength;

  /// `z.string().trim().min(1).max(120)`.
  static const int maxFullNameLength = 120;

  /// Syria's country calling code, the form's default (design/05).
  static const String syriaCallingCode = '963';

  /// The problem with [raw] as an email, or null when the contract accepts it.
  static EmailProblem? emailProblem(String? raw) => EmailRules.problem(raw);

  /// The problem with [raw] as a full name, or null when it is accepted.
  static NameProblem? nameProblem(String? raw) {
    final String value = raw?.trim() ?? '';
    if (value.isEmpty) return NameProblem.required;
    if (value.length > maxFullNameLength) return NameProblem.tooLong;
    return null;
  }

  /// The problem with [raw] as a phone number in [isoCode]'s country.
  ///
  /// The national form a person types is accepted too: separators are dropped,
  /// a single trunk `0` is removed, `00` reads as the international prefix, and
  /// a full `+…` number is kept. The number must match the selected country's
  /// numbering plan as well as the E.164 shape.
  static PhoneProblem? phoneProblem({
    required String callingCode,
    String isoCode = core.PhoneRules.defaultIsoCode,
    required String? raw,
  }) {
    final core.PhoneProblem? problem = core.PhoneRules.problem(
      isoCode: isoCode,
      callingCode: callingCode,
      raw: raw,
    );
    return switch (problem) {
      null => null,
      core.PhoneProblem.required => PhoneProblem.required,
      core.PhoneProblem.invalid => PhoneProblem.invalid,
    };
  }

  /// The E.164 number [input] describes in [isoCode]'s country, or null when
  /// it is not a valid number for that country.
  ///
  /// [callingCode] is the digits only (`963`); a leading `+` is tolerated so a
  /// caller cannot accidentally compose `++963`.
  static String? toE164({
    required String callingCode,
    String isoCode = core.PhoneRules.defaultIsoCode,
    required String input,
  }) => core.PhoneRules.toE164(isoCode: isoCode, callingCode: callingCode, input: input);
}

/// The fields a registration request carries, already trimmed and in E.164.
///
/// The form builds one only after the rules accepted every value; the service
/// sends it as the contract's body. Keeping the raw controllers out of this
/// type means a test can name an exact request without a widget.
final class RegistrationDraft {
  const RegistrationDraft({
    required this.email,
    required this.fullName,
    required this.phone,
    required this.locale,
  });

  final String email;
  final String fullName;

  /// The E.164 number, e.g. `+963999123456`.
  final String phone;

  final RegistrationLocale locale;
}
