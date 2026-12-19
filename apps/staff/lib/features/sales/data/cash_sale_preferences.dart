import 'package:shared_preferences/shared_preferences.dart';

import '../application/cash_sale_preferences.dart';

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
