import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The counter flow remembers the last tender currency (S3.3).
///
/// It is a device preference, not a business rule: it only preselects the
/// picker. A missing or unknown record leaves the caller's default in place.
abstract interface class CashSalePreferences {
  Future<String?> lastCurrency();

  Future<void> saveLastCurrency(String currency);
}

final class SharedPreferencesCashSalePreferences implements CashSalePreferences {
  SharedPreferencesCashSalePreferences({Future<SharedPreferences> Function()? preferences})
    : _preferences = preferences ?? SharedPreferences.getInstance;

  static const String key = 'cash_sale.last_currency';

  final Future<SharedPreferences> Function() _preferences;

  @override
  Future<String?> lastCurrency() async {
    final SharedPreferences store = await _preferences();
    final String? value = store.getString(key);
    return value == null || value.isEmpty ? null : value;
  }

  @override
  Future<void> saveLastCurrency(String currency) async {
    final SharedPreferences store = await _preferences();
    await store.setString(key, currency);
  }
}

final cashSalePreferencesProvider = Provider<CashSalePreferences>((ref) {
  return SharedPreferencesCashSalePreferences();
});
