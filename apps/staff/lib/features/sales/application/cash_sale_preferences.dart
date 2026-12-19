/// The counter flow remembers the last tender currency (S3.3).
///
/// It is a device preference, not a business rule: it only preselects the
/// picker. A missing or unknown record leaves the caller's default in place.
abstract interface class CashSalePreferences {
  Future<String?> lastCurrency();

  Future<void> saveLastCurrency(String currency);
}
