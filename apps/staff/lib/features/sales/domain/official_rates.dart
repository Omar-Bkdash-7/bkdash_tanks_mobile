/// The deployment's official rate per currency: base units per one unit of that
/// currency (P0.3).
final class OfficialRates {
  const OfficialRates({required this.baseCurrency, required this.rates});

  factory OfficialRates.fromJson(Map<String, Object?> json) {
    final Object? base = json['baseCurrency'];
    final Object? rows = json['rates'];
    if (base is! String || rows is! List<Object?>) {
      throw const FormatException('exchange rates need baseCurrency and rates');
    }
    final Map<String, String> rates = <String, String>{};
    for (final row in rows) {
      if (row is! Map<String, Object?>) {
        throw const FormatException('an exchange rate must be an object');
      }
      final Object? currency = row['currency'];
      final Object? rate = row['rate'];
      if (currency is! String || rate is! String) {
        throw const FormatException('an exchange rate needs currency and rate');
      }
      rates[currency] = rate;
    }
    return OfficialRates(baseCurrency: base, rates: Map<String, String>.unmodifiable(rates));
  }

  static const OfficialRates empty = OfficialRates(baseCurrency: '', rates: <String, String>{});

  final String baseCurrency;
  final Map<String, String> rates;

  /// The official rate of [currency], or null when the base currency is asked
  /// for (it is worth one of itself) or no rate was recorded.
  String? rateOf(String currency) => currency == baseCurrency ? null : rates[currency];
}
