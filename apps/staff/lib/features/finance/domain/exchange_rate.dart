/// The official exchange-rate contract of P0.3 (S8.4).
///
/// One rate is base units per one unit of `currency` (design/07): the base
/// currency itself never has a row. `current` returns the latest snapshot per
/// currency whose `effectiveAt` has passed; `history` returns the log newest
/// first, including future-dated rows.
final class ExchangeRateSnapshot {
  const ExchangeRateSnapshot({
    required this.currency,
    required this.rate,
    required this.effectiveAt,
  });

  factory ExchangeRateSnapshot.fromJson(Map<String, Object?> json) {
    final String currency = _string(json, 'currency');
    final String rate = _string(json, 'rate');
    final String effectiveAt = _string(json, 'effectiveAt');
    if (!RateWrite.currencyPattern.hasMatch(currency)) {
      throw FormatException('exchange rate.currency must be a three-letter code', currency);
    }
    return ExchangeRateSnapshot(
      currency: currency,
      rate: rate,
      effectiveAt: _instant(effectiveAt, 'exchange rate.effectiveAt'),
    );
  }

  final String currency;
  final String rate;
  final DateTime effectiveAt;
}

/// One row of the history log: a snapshot plus the row id.
///
/// The id breaks ties between two rates that share an `effectiveAt`; it is
/// also part of the keyset cursor the server issues.
final class ExchangeRateRecord {
  const ExchangeRateRecord({required this.id, required this.snapshot});

  factory ExchangeRateRecord.fromJson(Map<String, Object?> json) {
    final String id = _string(json, 'id');
    return ExchangeRateRecord(id: id, snapshot: ExchangeRateSnapshot.fromJson(json));
  }

  final String id;
  final ExchangeRateSnapshot snapshot;

  String get currency => snapshot.currency;
  String get rate => snapshot.rate;
  DateTime get effectiveAt => snapshot.effectiveAt;
}

/// The answer of `GET /v1/exchange-rates/current` (and its `/exchange-rates`
/// alias).
final class CurrentRates {
  const CurrentRates({required this.baseCurrency, required this.rates});

  factory CurrentRates.fromJson(Map<String, Object?> json) {
    final String baseCurrency = _string(json, 'baseCurrency');
    if (!RateWrite.currencyPattern.hasMatch(baseCurrency)) {
      throw FormatException(
        'exchange rates.baseCurrency must be a three-letter code',
        baseCurrency,
      );
    }
    final Object? rows = json['rates'];
    if (rows is! List<Object?>) {
      throw const FormatException('exchange rates.rates must be a list');
    }
    return CurrentRates(
      baseCurrency: baseCurrency,
      rates: List<ExchangeRateSnapshot>.unmodifiable(<ExchangeRateSnapshot>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            ExchangeRateSnapshot.fromJson(row)
          else
            throw const FormatException('an exchange rate must be an object'),
      ]),
    );
  }

  static const CurrentRates empty = CurrentRates(baseCurrency: '', rates: <ExchangeRateSnapshot>[]);

  final String baseCurrency;
  final List<ExchangeRateSnapshot> rates;

  ExchangeRateSnapshot? snapshotOf(String currency) {
    if (currency == baseCurrency) return null;
    for (final row in rates) {
      if (row.currency == currency) return row;
    }
    return null;
  }

  /// The current official rate of [currency], or null for the base currency
  /// or when no rate has taken effect yet.
  String? rateOf(String currency) => snapshotOf(currency)?.rate;
}

/// One keyset page of `GET /v1/exchange-rates/history`.
final class RateHistoryPage {
  const RateHistoryPage({
    required this.baseCurrency,
    required this.rates,
    required this.nextCursor,
  });

  factory RateHistoryPage.fromJson(Map<String, Object?> json) {
    final String baseCurrency = _string(json, 'baseCurrency');
    if (!RateWrite.currencyPattern.hasMatch(baseCurrency)) {
      throw FormatException(
        'exchange rate history.baseCurrency must be a three-letter code',
        baseCurrency,
      );
    }
    final Object? rows = json['rates'];
    if (rows is! List<Object?>) {
      throw const FormatException('exchange rate history.rates must be a list');
    }
    if (!json.containsKey('nextCursor')) {
      throw const FormatException(
        'exchange rate history.nextCursor must be present, even when null',
      );
    }
    final Object? cursor = json['nextCursor'];
    if (cursor != null && (cursor is! String || cursor.isEmpty)) {
      throw FormatException(
        'exchange rate history.nextCursor must be a non-empty string or null',
        cursor,
      );
    }
    return RateHistoryPage(
      baseCurrency: baseCurrency,
      rates: List<ExchangeRateRecord>.unmodifiable(<ExchangeRateRecord>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            ExchangeRateRecord.fromJson(row)
          else
            throw const FormatException('an exchange rate history row must be an object'),
      ]),
      nextCursor: cursor as String?,
    );
  }

  final String baseCurrency;
  final List<ExchangeRateRecord> rates;
  final String? nextCursor;
}

/// The `POST /v1/exchange-rates` body.
///
/// The gateway schema is strict: only `currency`, `rate` and the optional
/// `effectiveAt`. Design 07 mentions a note, but the pinned contract has no
/// such field, so one is never sent.
final class RateWrite {
  const RateWrite({required this.currency, required this.rate, this.effectiveAt});

  /// The contract's currency shape: three upper-case letters.
  static final RegExp currencyPattern = RegExp(r'^[A-Z]{3}$');

  /// The contract's rate shape: dec(12,6); the form also requires above zero.
  static final RegExp ratePattern = RegExp(r'^\d{1,12}(\.\d{1,6})?$');

  final String currency;
  final String rate;

  /// When the rate takes effect; null lets the server default to now.
  final DateTime? effectiveAt;

  Map<String, Object?> toJson() {
    final String code = currency.trim().toUpperCase();
    final String value = rate.trim();
    if (!currencyPattern.hasMatch(code)) {
      throw FormatException('exchange rate.currency must be a three-letter code', currency);
    }
    if (!ratePattern.hasMatch(value)) {
      throw FormatException('exchange rate.rate must have at most six decimals', rate);
    }
    return <String, Object?>{
      'currency': code,
      'rate': value,
      if (effectiveAt != null) 'effectiveAt': effectiveAt!.toUtc().toIso8601String(),
    };
  }
}

String _string(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('exchange rate.$key must be a non-empty string, got $value');
}

DateTime _instant(String raw, String field) {
  try {
    return DateTime.parse(raw);
  } on FormatException {
    throw FormatException('$field must be an ISO 8601 instant', raw);
  }
}
