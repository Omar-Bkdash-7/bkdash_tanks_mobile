import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// Proves the `integration_test` runner itself on this device/SDK pair before
/// the full S9.4 role suites are blamed for a loading failure. Not part of the
/// nightly matrix; run it by hand when a journey cannot load.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the runner reaches a test body', (WidgetTester tester) async {
    debugPrint('[S9.4][SMOKE] test body reached');
    expect(1 + 1, 2);
  });
}
