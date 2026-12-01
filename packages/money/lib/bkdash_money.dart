/// Money, prices, quantities and rates — decimal-safe, never a `double`.
///
/// The types mirror the backend's `libs/money` so the same arithmetic gives the
/// same string on both sides, and the golden vectors in
/// `test/fixtures/money-vectors.json` (generated from that library) are what
/// keeps them honest.
library;

export 'package:decimal/decimal.dart' show Decimal;

export 'src/decimal_parsing.dart' show formatDecimal, formatPlain, parseDecimal;
export 'src/money.dart';
export 'src/money_exception.dart';
export 'src/money_scale.dart';
export 'src/ops.dart';
export 'src/quantity.dart';
