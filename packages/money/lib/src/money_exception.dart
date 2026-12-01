/// Why a money value could not be built or combined.
///
/// These are programming or data errors, not user failures: a screen shows a
/// validation message before it ever gets here, and a malformed response is a
/// contract bug. Each type is separate so a caller can tell "the server sent a
/// currency this deployment does not have" from "two currencies were added".
sealed class MoneyException implements Exception {
  const MoneyException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// A currency code the deployment does not configure.
///
/// There is no fallback exponent: an unknown code is a bug, never "2 decimals".
final class UnknownCurrencyException extends MoneyException {
  UnknownCurrencyException(this.currency, {required this.known})
    : super('unknown currency "$currency" — configured: ${known.join(', ')}');

  final String currency;
  final List<String> known;
}

/// Adding, subtracting or comparing values in two different currencies.
final class CurrencyMismatchException extends MoneyException {
  const CurrencyMismatchException({
    required this.left,
    required this.right,
    required this.operation,
  }) : super('currency mismatch — cannot $operation $left and $right');

  final String left;
  final String right;
  final String operation;
}

/// An exchange rate that is zero or negative (`fxRate > 0` is a contract
/// invariant).
final class NonPositiveRateException extends MoneyException {
  const NonPositiveRateException(this.label, this.value) : super('$label must be > 0 ($value)');

  final String label;
  final String value;
}

/// A value that does not fit the type: too many decimals, a bad currency code,
/// a quantity of `NaN`.
final class InvalidAmountException extends MoneyException {
  const InvalidAmountException(super.message);
}
