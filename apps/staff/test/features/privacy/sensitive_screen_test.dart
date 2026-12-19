import 'package:bkdash_staff/features/privacy/application/privacy_providers.dart';
import 'package:bkdash_staff/features/privacy/domain/screen_privacy.dart';
import 'package:bkdash_staff/features/privacy/presentation/sensitive_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

/// A stand-in for the Android window flag: records every transition.
final class _RecordingPrivacy implements ScreenPrivacy {
  final List<bool> calls = <bool>[];

  @override
  Future<void> setSecure(bool secure) async => calls.add(secure);
}

void main() {
  test('the counter turns the window flag on once and off after the last screen', () async {
    final privacy = _RecordingPrivacy();
    final controller = ScreenPrivacyController(privacy);

    await controller.acquire();
    await controller.acquire();
    await controller.release();
    expect(privacy.calls, <bool>[true], reason: 'the second screen shares the flag');
    expect(controller.active, 1);

    await controller.release();
    expect(privacy.calls, <bool>[true, false]);
    expect(controller.active, 0);

    // An unmatched release from a double dispose must not clear a flag another
    // screen owns.
    await controller.release();
    expect(privacy.calls, <bool>[true, false]);
  });

  testWidgets('a sensitive screen acquires on mount and releases on unmount', (tester) async {
    final privacy = _RecordingPrivacy();
    final overrides = <Override>[screenPrivacyProvider.overrideWithValue(privacy)];

    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: const MaterialApp(
          home: SensitiveScreen(child: Scaffold(body: Text('payroll'))),
        ),
      ),
    );
    expect(privacy.calls, <bool>[true]);

    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: const MaterialApp(home: Scaffold(body: Text('dashboard'))),
      ),
    );
    await tester.pumpAndSettle();
    expect(privacy.calls, <bool>[true, false]);
  });
}
