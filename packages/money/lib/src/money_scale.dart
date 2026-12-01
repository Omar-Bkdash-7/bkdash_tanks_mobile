import 'money_exception.dart';

/// The deployment's currency pair and the minor-unit exponent of each.
///
/// This is the Dart counterpart of the backend's `configureMoney`: the pair is
/// configuration (`/v1/config` → `baseCurrency`, `secondaryCurrency`, `money`),
/// and an unknown code throws instead of falling back to two decimals. Unlike
/// the backend there is no global singleton — a [MoneyScale] is injected, so a
/// test builds the pair it needs and two isolates cannot fight over it.
final class MoneyScale {
  /// Throws when a code is not 3 letters, an exponent is outside 0..4, or base
  /// and secondary are the same currency.
  MoneyScale({
    required String baseCurrency,
    required int baseDecimals,
    required String secondaryCurrency,
    required int secondaryDecimals,
  }) : baseCurrency = _code(baseCurrency, 'baseCurrency'),
       secondaryCurrency = _code(secondaryCurrency, 'secondaryCurrency'),
       _decimals = {
         _code(baseCurrency, 'baseCurrency'): _exponent(baseDecimals, 'baseDecimals'),
         _code(secondaryCurrency, 'secondaryCurrency'): _exponent(
           secondaryDecimals,
           'secondaryDecimals',
         ),
       } {
    if (this.baseCurrency == this.secondaryCurrency) {
      throw InvalidAmountException(
        'base and secondary currency must differ ("${this.baseCurrency}")',
      );
    }
  }

  /// The reporting/cost/stock currency.
  final String baseCurrency;

  /// The invoice/payment currency.
  final String secondaryCurrency;

  final Map<String, int> _decimals;

  /// Every configured code, base first.
  List<String> get currencies => [baseCurrency, secondaryCurrency];

  /// The minor-unit exponent of [currency]; an unknown code throws.
  int decimalsOf(String currency) {
    final canonical = canonicalCode(currency);
    final decimals = _decimals[canonical];
    if (decimals == null) {
      throw UnknownCurrencyException(canonical, known: currencies);
    }
    return decimals;
  }

  /// Whether [currency] is one of the configured pair.
  bool knows(String currency) => _decimals.containsKey(canonicalCode(currency));

  /// `trim()` + upper case: the only normalisation the contract allows.
  static String canonicalCode(String currency) => currency.trim().toUpperCase();

  static String _code(String value, String label) {
    final canonical = canonicalCode(value);
    if (!RegExp(r'^[A-Z]{3}$').hasMatch(canonical)) {
      throw InvalidAmountException('$label must be a 3-letter ISO 4217 code ("$value")');
    }
    return canonical;
  }

  static int _exponent(int decimals, String label) {
    if (decimals < 0 || decimals > 4) {
      throw InvalidAmountException('$label must be 0..4 ($decimals)');
    }
    return decimals;
  }
}
