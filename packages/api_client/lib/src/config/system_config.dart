/// The `GET /v1/config` payload: what this deployment uses and what it allows.
///
/// Every field is required by the contract, and every one is validated here:
/// a client that silently accepted a short `currencies` list or a missing
/// `pagination` block would show wrong money later, far from the cause.
library;

/// The fixed decimal places of the contract's money types.
final class MoneyLimits {
  const MoneyLimits({
    required this.amountDecimals,
    required this.priceDecimals,
    required this.quantityDecimals,
  });

  factory MoneyLimits.fromJson(Object? json) {
    final map = _object(json, 'money');
    return MoneyLimits(
      amountDecimals: _int(map, 'amountDecimals', 'money'),
      priceDecimals: _int(map, 'priceDecimals', 'money'),
      quantityDecimals: _int(map, 'quantityDecimals', 'money'),
    );
  }

  final int amountDecimals;
  final int priceDecimals;
  final int quantityDecimals;

  @override
  String toString() =>
      'MoneyLimits(amount: $amountDecimals, price: $priceDecimals, '
      'quantity: $quantityDecimals)';
}

/// The list defaults the API applies when a request sends no `limit`.
final class PaginationLimits {
  const PaginationLimits({required this.defaultLimit, required this.maxLimit});

  factory PaginationLimits.fromJson(Object? json) {
    final map = _object(json, 'pagination');
    return PaginationLimits(
      defaultLimit: _int(map, 'defaultLimit', 'pagination'),
      maxLimit: _int(map, 'maxLimit', 'pagination'),
    );
  }

  final int defaultLimit;
  final int maxLimit;

  @override
  String toString() => 'PaginationLimits(default: $defaultLimit, max: $maxLimit)';
}

/// The transitions each audience may perform from one order status (ADR-084).
final class OrderTransitions {
  const OrderTransitions({required this.customer, required this.staff});

  factory OrderTransitions.fromJson(Object? json, String status) {
    final map = _object(json, 'orderStates.$status');
    return OrderTransitions(
      customer: _actions(map, 'customer', status),
      staff: _actions(map, 'staff', status),
    );
  }

  final List<String> customer;
  final List<String> staff;

  static const Set<String> _knownActions = {'confirm', 'cancel', 'reject'};

  static List<String> _actions(Map<String, Object?> map, String audience, String status) {
    final raw = map[audience];
    if (raw is! List<Object?>) {
      throw FormatException('orderStates.$status.$audience must be a list');
    }
    return [
      for (final action in raw)
        if (action is String && _knownActions.contains(action))
          action
        else
          throw FormatException('orderStates.$status.$audience has an unknown action: $action'),
    ];
  }

  @override
  String toString() => 'OrderTransitions(customer: $customer, staff: $staff)';
}

/// The deployment's public legal pages, when the gateway publishes them.
///
/// Both are optional: a gateway that predates the `legal` block omits it, and
/// a deployment that has no public page omits that half. The Welcome screen
/// hides a link that is absent rather than inventing an origin.
final class LegalLinks {
  const LegalLinks({this.terms, this.privacy});

  factory LegalLinks.fromJson(Object? json) {
    final map = _object(json, 'legal');
    return LegalLinks(
      terms: _url(map, 'termsUrl', 'legal'),
      privacy: _url(map, 'privacyUrl', 'legal'),
    );
  }

  final Uri? terms;
  final Uri? privacy;

  bool get isEmpty => terms == null && privacy == null;

  @override
  String toString() => 'LegalLinks(terms: $terms, privacy: $privacy)';
}

/// The deployment's support contact, when the gateway publishes it.
///
/// The contract's planned `support` block is `{phone, email}`; both halves are
/// optional, so a deployment can publish a phone, an address, or both. A
/// gateway older than the block omits it, and the app hides the contact action
/// rather than inventing a number. The phone is normalised once here so every
/// caller builds the same `tel:` URI.
final class SupportContact {
  const SupportContact({this.phone, this.email});

  factory SupportContact.fromJson(Object? json) {
    final map = _object(json, 'support');
    return SupportContact(
      phone: _phone(map, 'phone', 'support'),
      email: _email(map, 'email', 'support'),
    );
  }

  /// The number in international form with separators removed, for `tel:`.
  final String? phone;

  /// The address for `mailto:`.
  final String? email;

  bool get isEmpty => phone == null && email == null;

  @override
  String toString() => 'SupportContact(phone: $phone, email: $email)';
}

/// One deployment's bootstrap configuration, cached for the whole session.
final class SystemConfig {
  const SystemConfig({
    required this.apiVersion,
    required this.contractVersion,
    required this.baseCurrency,
    required this.secondaryCurrency,
    required this.currencies,
    required this.factoryTimezone,
    required this.money,
    required this.pagination,
    required this.accessTokenTtlSeconds,
    required this.otpResendIntervalSeconds,
    this.otpCodeLength,
    required this.orderStates,
    this.legal,
    this.support,
    this.minAppVersion,
    this.latestAppVersion,
  });

  /// Parses and validates the response body; throws [FormatException] with the
  /// offending path, so a contract drift names itself in the crash.
  factory SystemConfig.fromJson(Map<String, Object?> json) {
    final currencies = _stringList(map: json, key: 'currencies', path: '');
    if (currencies.length != 2) {
      throw FormatException('currencies must hold exactly two codes, got ${currencies.length}');
    }
    final rawOrderStates = _object(json['orderStates'], 'orderStates');
    final auth = _object(json['auth'], 'auth');
    final LegalLinks? rawLegal = json['legal'] == null ? null : LegalLinks.fromJson(json['legal']);
    final LegalLinks? legal = rawLegal == null || rawLegal.isEmpty ? null : rawLegal;
    final SupportContact? rawSupport = json['support'] == null
        ? null
        : SupportContact.fromJson(json['support']);
    final SupportContact? support = rawSupport == null || rawSupport.isEmpty ? null : rawSupport;

    return SystemConfig(
      apiVersion: _string(map: json, key: 'apiVersion', path: ''),
      contractVersion: _string(map: json, key: 'contractVersion', path: ''),
      baseCurrency: _string(map: json, key: 'baseCurrency', path: ''),
      secondaryCurrency: _string(map: json, key: 'secondaryCurrency', path: ''),
      currencies: currencies,
      factoryTimezone: _string(map: json, key: 'factoryTimezone', path: ''),
      money: MoneyLimits.fromJson(json['money']),
      pagination: PaginationLimits.fromJson(json['pagination']),
      accessTokenTtlSeconds: _int(auth, 'accessTokenTtlSeconds', 'auth'),
      otpResendIntervalSeconds: auth['otpResendIntervalSeconds'] == null
          ? _oldServerResendInterval
          : _int(auth, 'otpResendIntervalSeconds', 'auth'),
      otpCodeLength: _optionalCodeLength(auth),
      orderStates: {
        for (final entry in rawOrderStates.entries)
          entry.key: OrderTransitions.fromJson(entry.value, entry.key),
      },
      legal: legal,
      support: support,
      minAppVersion: _optionalString(json, 'minAppVersion'),
      latestAppVersion: _optionalString(json, 'latestAppVersion'),
    );
  }

  final String apiVersion;
  final String contractVersion;
  final String baseCurrency;
  final String secondaryCurrency;

  /// The only currencies a sales document may use, base first.
  final List<String> currencies;
  final String factoryTimezone;
  final MoneyLimits money;
  final PaginationLimits pagination;
  final int accessTokenTtlSeconds;

  /// The seconds the login screen must wait between two OTP requests — the
  /// value auth enforces (`docs/platform/docs/design/04-auth-security.md`,
  /// OTP step 2). The app counts this down instead of a constant of its own:
  /// a client that guessed 60 against a deployment of 120 told the user
  /// "resend now" while the server answered 429.
  ///
  /// The field is optional in the contract (a new required response property
  /// is a breaking change), always sent by this gateway. An absent one means a
  /// gateway older than the field, whose auth enforced the default 60 s — so
  /// the fallback is that server's value, not a guess about a new one.
  final int otpResendIntervalSeconds;

  /// The resend interval of a gateway older than the config field.
  static const int _oldServerResendInterval = 60;

  /// The number of digits the auth service puts in a code, when published.
  ///
  /// The contract fixes the message shape at 4–10 digits but does not publish
  /// the configured length, so the UI cannot auto-submit at "full length"
  /// without it. Absent (today's gateway) means the form submits on the button,
  /// which is always correct; a present value drives auto-submit.
  final int? otpCodeLength;

  final Map<String, OrderTransitions> orderStates;

  /// The deployment's public legal pages; null when the gateway omits them.
  ///
  /// The pinned contract does not carry the block yet — backend P0.4 defers
  /// support content until a consumer exists — so an absent value is normal
  /// and must not fail the bootstrap. A present but malformed one does fail,
  /// because a broken legal URL is worse than a hidden link.
  final LegalLinks? legal;

  /// The deployment's support contact; null when the gateway omits it.
  ///
  /// The pinned contract does not carry the block yet (backend P0.4 adds
  /// support when its first consumer lands), so an absent value is normal and
  /// hides the contact action. A present but malformed one fails the
  /// bootstrap, because a number the app cannot dial is worse than none.
  final SupportContact? support;

  /// The oldest build this deployment still serves; the update gate blocks
  /// below it (design/08). Null until backend P0.4 adds the field — the pinned
  /// contract does not carry it yet, so an absent value must mean "no gate".
  final String? minAppVersion;

  /// The newest published build; a running build behind it gets a soft prompt.
  final String? latestAppVersion;

  @override
  String toString() =>
      'SystemConfig($contractVersion, $baseCurrency/$secondaryCurrency, $factoryTimezone)';
}

Map<String, Object?> _object(Object? value, String path) {
  if (value is Map<String, Object?>) return value;
  throw FormatException('$path must be an object, got ${value.runtimeType}');
}

String _string({required Map<String, Object?> map, required String key, required String path}) {
  final value = map[key];
  if (value is String && value.isNotEmpty) return value;
  final where = path.isEmpty ? key : '$path.$key';
  throw FormatException('$where must be a non-empty string, got $value');
}

String? _optionalString(Map<String, Object?> map, String key) {
  final value = map[key];
  if (value == null) return null;
  if (value is! String) {
    throw FormatException('$key must be a string when present, got $value');
  }
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

/// An optional support phone number, normalised to the digits of a `tel:` URI.
///
/// Separators people type into a config file — spaces, dashes, dots, brackets —
/// are removed; the remaining value must be a plausible international number.
/// A short local number is refused because it cannot be dialled from every
/// device the app ships to.
String? _phone(Map<String, Object?> map, String key, String path) {
  final value = _optionalString(map, key);
  if (value == null) return null;
  final String normalised = value.replaceAll(RegExp(r'[\s().-]'), '');
  if (!RegExp(r'^\+?\d{6,20}$').hasMatch(normalised)) {
    throw FormatException('$path.$key must be an international phone number, got $value');
  }
  return normalised;
}

/// An optional support address, in the shape `mailto:` and the gateway accept.
String? _email(Map<String, Object?> map, String key, String path) {
  final value = _optionalString(map, key);
  if (value == null) return null;
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)) {
    throw FormatException('$path.$key must be an email address, got $value');
  }
  return value;
}

/// An optional absolute `http(s)` URL; a blank value is absent.
///
/// The scheme is checked, not just the shape: a legal link rendered from a
/// `javascript:` or `intent:` value is a way into the platform, and a link to
/// nowhere is worse than no link.
Uri? _url(Map<String, Object?> map, String key, String path) {
  final value = _optionalString(map, key);
  if (value == null) return null;
  final uri = Uri.tryParse(value);
  if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
    throw FormatException('$path.$key must be an absolute URL, got $value');
  }
  if (uri.scheme != 'https' && uri.scheme != 'http') {
    throw FormatException('$path.$key must be http(s), got ${uri.scheme}');
  }
  return uri;
}

int _int(Map<String, Object?> map, String key, String path) {
  final value = map[key];
  if (value is int) return value;
  throw FormatException('$path.$key must be an integer, got $value');
}

/// The optional OTP length, constrained to the contract's 4–10 digits.
int? _optionalCodeLength(Map<String, Object?> auth) {
  if (auth['otpCodeLength'] == null) return null;
  final int value = _int(auth, 'otpCodeLength', 'auth');
  if (value < 4 || value > 10) {
    throw FormatException('auth.otpCodeLength must be 4-10, got $value');
  }
  return value;
}

List<String> _stringList({
  required Map<String, Object?> map,
  required String key,
  required String path,
}) {
  final value = map[key];
  if (value is List<Object?> && value.every((item) => item is String)) {
    return List<String>.unmodifiable(value.cast<String>());
  }
  throw FormatException('${path.isEmpty ? '' : '$path.'}$key must be a list of strings');
}
