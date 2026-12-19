import 'package:integration_test/integration_test_driver.dart';

/// Host-side driver for the staff profile-mode performance test (S9.3).
///
/// Run it through `flutter drive --profile --driver=test_driver/integration_test.dart
/// --target=integration_test/perf_test.dart`. The default response callback
/// writes `build/integration_response_data.json`.
Future<void> main() => integrationDriver();
