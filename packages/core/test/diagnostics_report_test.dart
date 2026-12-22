import 'package:bkdash_core/bkdash_core.dart';
import 'package:test/test.dart';

DiagnosticsReport report({
  String? configVersion = '2026-11-30.1',
  String? connectivity = 'wifi',
  List<String> codes = const <String>['corr-2', 'corr-1'],
}) {
  return DiagnosticsReport(
    appName: 'Bkdash staff',
    appVersion: '2.1.0',
    buildNumber: '77',
    environment: 'PROD',
    apiOrigin: 'https://api.bkdash.example',
    configVersion: configVersion,
    connectivity: connectivity,
    lastCorrelationIds: codes,
    generatedAt: DateTime.utc(2026, 12, 6, 10, 15),
  );
}

void main() {
  test('the share text carries every fact support needs', () {
    final String text = report().toShareText();

    expect(text, contains('App: Bkdash staff 2.1.0+77'));
    expect(text, contains('Environment: PROD'));
    expect(text, contains('API: https://api.bkdash.example'));
    expect(text, contains('Contract: 2026-11-30.1'));
    expect(text, contains('Connectivity: wifi'));
    expect(text, contains('Support codes: corr-2, corr-1'));
    expect(text, contains('Generated: 2026-12-06T10:15:00.000Z'));
  });

  test('optional facts are left out instead of printing null', () {
    final String text = report(configVersion: null, connectivity: null).toShareText();

    expect(text, isNot(contains('Contract:')));
    expect(text, isNot(contains('Connectivity:')));
    expect(text, isNot(contains('null')));
  });

  test('no support code is said plainly', () {
    expect(report(codes: const <String>[]).toShareText(), contains('Support codes: none'));
  });

  test('request timings are listed only when the run collected some', () {
    final DiagnosticsReport withTimings = DiagnosticsReport(
      appName: 'Bkdash staff',
      appVersion: '2.1.0',
      buildNumber: '77',
      environment: 'PROD',
      apiOrigin: 'https://api.bkdash.example',
      requestTimings: const <String>['GET /v1/orders p50=42ms p95=118ms n=20'],
      generatedAt: DateTime.utc(2026, 12, 6, 10, 15),
    );
    final String text = withTimings.toShareText();

    expect(text, contains('API timings:\n  GET /v1/orders p50=42ms p95=118ms n=20'));
    expect(report().toShareText(), isNot(contains('API timings')));
  });

  test('it is printable for a log line', () {
    expect(report().toString(), contains('Bkdash staff 2.1.0+77'));
  });
}
