import 'package:bkdash_staff/features/preferences/domain/app_lock_preferences.dart';
import 'package:bkdash_staff/features/preferences/domain/app_preferences.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppLockPreferences', () {
    test('the first launch is locked after two minutes away and ten idle', () {
      const AppLockPreferences lock = AppLockPreferences.defaults;

      expect(lock.enabled, isTrue);
      expect(lock.background, AppLockDelay.twoMinutes);
      expect(lock.inactivity, AppLockDelay.tenMinutes);
      expect(lock.background.duration, const Duration(minutes: 2));
      expect(lock.inactivity.duration, const Duration(minutes: 10));
    });

    test('a record round-trips every field', () {
      const chosen = AppLockPreferences(
        enabled: false,
        background: AppLockDelay.fiveMinutes,
        inactivity: AppLockDelay.thirtyMinutes,
      );

      expect(AppLockPreferences.fromJson(chosen.toJson()), chosen);
    });

    test('a preferences record from before S0.3 gets the documented defaults', () {
      final preferences = AppPreferences.fromJson(<String, Object?>{
        'language': 'en',
        'theme': 'dark',
        'onboardingSeen': true,
      });

      expect(preferences.appLock, AppLockPreferences.defaults);
    });

    test('unknown values fall back without losing the rest of the record', () {
      final lock = AppLockPreferences.fromJson(<String, Object?>{
        'enabled': false,
        'backgroundMinutes': 7,
        'inactivityMinutes': 'often',
      });

      expect(lock.enabled, isFalse);
      expect(lock.background, AppLockDelay.twoMinutes);
      expect(lock.inactivity, AppLockDelay.tenMinutes);
    });

    test('copyWith changes one choice and keeps the others', () {
      const lock = AppLockPreferences(
        enabled: true,
        background: AppLockDelay.oneMinute,
        inactivity: AppLockDelay.tenMinutes,
      );

      final next = lock.copyWith(background: AppLockDelay.immediately, enabled: false);

      expect(next.enabled, isFalse);
      expect(next.background, AppLockDelay.immediately);
      expect(next.inactivity, AppLockDelay.tenMinutes);
      expect(lock.background, AppLockDelay.oneMinute);
    });

    test('every offered delay has a stored number and a readable duration', () {
      for (final delay in AppLockDelay.values) {
        expect(AppLockDelay.fromMinutes(delay.minutes), delay);
        expect(delay.duration, Duration(minutes: delay.minutes));
      }
      expect(AppLockDelay.fromMinutes(null), isNull);
      expect(AppLockDelay.fromMinutes(-1), isNull);
    });
  });
}
