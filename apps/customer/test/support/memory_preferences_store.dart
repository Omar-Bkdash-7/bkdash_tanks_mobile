import 'package:bkdash_customer/features/preferences/data/preferences_store.dart';
import 'package:bkdash_customer/features/preferences/domain/app_preferences.dart';

/// A preferences store a test can seed and inspect without a platform channel.
final class MemoryPreferencesStore implements PreferencesStore {
  MemoryPreferencesStore([this.stored]);

  AppPreferences? stored;

  /// How many times a screen persisted a choice.
  int writes = 0;

  @override
  Future<AppPreferences?> read() async => stored;

  @override
  Future<void> write(AppPreferences preferences) async {
    stored = preferences;
    writes++;
  }
}
