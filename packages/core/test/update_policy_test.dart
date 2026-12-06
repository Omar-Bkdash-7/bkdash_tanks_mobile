import 'package:bkdash_core/bkdash_core.dart';
import 'package:test/test.dart';

void main() {
  group('AppVersion', () {
    test('compares numerically, not as strings', () {
      expect(AppVersion.parse('1.10.0') > AppVersion.parse('1.9.9'), isTrue);
      expect(AppVersion.parse('2.0.0') > AppVersion.parse('1.99.99'), isTrue);
      expect(AppVersion.parse('1.2.3'), AppVersion(1, 2, 3));
      expect(AppVersion.parse('1.2.3') == AppVersion.parse('1.2.3'), isTrue);
      expect(AppVersion.parse('1.2.3+45'), AppVersion.parse('1.2.3'));
      expect(AppVersion.parse('1.2.3') >= AppVersion.parse('1.2.3'), isTrue);
    });

    test('rejects what the contract does not publish', () {
      for (final String raw in <String>['1.2', '1.2.3.4', 'v1.2.3', '1.2.3-beta', '']) {
        expect(() => AppVersion.parse(raw), throwsFormatException, reason: raw);
      }
      expect(AppVersion.tryParse('nonsense'), isNull);
      expect(AppVersion.tryParse(null), isNull);
      expect(AppVersion.tryParse('  '), isNull);
    });

    test('prints itself', () {
      expect(AppVersion.parse('3.4.5').toString(), '3.4.5');
    });
  });

  group('UpdatePolicy', () {
    final AppVersion current = AppVersion.parse('1.4.0');

    test('below the floor is a hard update', () {
      final policy = UpdatePolicy.fromConfig(minAppVersion: '1.5.0', latestAppVersion: '1.6.0');

      expect(policy.evaluate(current), UpdateRequirement.hard);
    });

    test('at the floor but behind latest is a soft update', () {
      final policy = UpdatePolicy.fromConfig(minAppVersion: '1.4.0', latestAppVersion: '1.6.0');

      expect(policy.evaluate(current), UpdateRequirement.soft);
    });

    test('current or newer needs nothing', () {
      expect(
        UpdatePolicy.fromConfig(
          minAppVersion: '1.0.0',
          latestAppVersion: '1.4.0',
        ).evaluate(current),
        UpdateRequirement.none,
      );
      expect(
        UpdatePolicy.fromConfig(latestAppVersion: '1.3.9').evaluate(current),
        UpdateRequirement.none,
      );
      expect(const UpdatePolicy().evaluate(current), UpdateRequirement.none);
    });

    test('an unreadable config value fails open, never into a lock', () {
      final policy = UpdatePolicy.fromConfig(minAppVersion: 'vNext', latestAppVersion: 'soon');

      expect(policy.minimumSupported, isNull);
      expect(policy.latest, isNull);
      expect(policy.evaluate(current), UpdateRequirement.none);
      expect(policy.toString(), contains('none'));
    });

    test('a floor alone blocks; a latest alone prompts', () {
      expect(
        UpdatePolicy.fromConfig(minAppVersion: '9.0.0').evaluate(current),
        UpdateRequirement.hard,
      );
      expect(
        UpdatePolicy.fromConfig(latestAppVersion: '9.0.0').evaluate(current),
        UpdateRequirement.soft,
      );
    });
  });
}
