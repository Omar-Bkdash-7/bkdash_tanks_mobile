import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/cash_sale_preferences.dart';
import 'cash_sale_preferences.dart';

export 'cash_sale_preferences.dart';

final cashSalePreferencesProvider = Provider<CashSalePreferences>((ref) {
  return SharedPreferencesCashSalePreferences();
});
