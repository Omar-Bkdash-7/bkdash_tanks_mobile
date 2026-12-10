import 'package:bkdash_core/bkdash_core.dart';
import 'package:test/test.dart';

void main() {
  group('AppEnvironment.parse', () {
    test('accepts the three environment names in any case', () {
      expect(AppEnvironment.parse('dev'), AppEnvironment.dev);
      expect(AppEnvironment.parse('STAGING'), AppEnvironment.staging);
      expect(AppEnvironment.parse(' prod '), AppEnvironment.prod);
      expect(AppEnvironment.parse('Production'), AppEnvironment.prod);
    });

    test('rejects anything else instead of defaulting', () {
      expect(() => AppEnvironment.parse(''), throwsArgumentError);
      expect(() => AppEnvironment.parse('qa'), throwsArgumentError);
      expect(() => AppEnvironment.parse('prod-2'), throwsArgumentError);
    });

    test('only prod is production and only prod hides the badge', () {
      expect(AppEnvironment.dev.isProduction, isFalse);
      expect(AppEnvironment.staging.isProduction, isFalse);
      expect(AppEnvironment.prod.isProduction, isTrue);
    });

    test('each environment has its badge label', () {
      expect(AppEnvironment.dev.label, 'DEV');
      expect(AppEnvironment.staging.label, 'STAGING');
      expect(AppEnvironment.prod.label, 'PROD');
    });
  });

  group('AppConfig.fromDefines', () {
    AppConfig build({String env = 'dev', String url = 'https://api.bkdash.example'}) =>
        AppConfig.fromDefines(rawEnvironment: env, rawApiBaseUrl: url);

    test('keeps the environment and the origin', () {
      final config = build(env: 'staging', url: 'https://api.staging.bkdash.example');

      expect(config.environment, AppEnvironment.staging);
      expect(config.apiBaseUrl, Uri.parse('https://api.staging.bkdash.example'));
      expect(config.showsEnvironmentBadge, isTrue);
      expect(build(env: 'prod').showsEnvironmentBadge, isFalse);
    });

    test('fails when a define is missing', () {
      expect(() => build(env: ''), throwsArgumentError);
      expect(() => build(url: '   '), throwsArgumentError);
    });

    test('fails on a relative, hostless or non-http URL', () {
      expect(() => build(url: '/v1'), throwsArgumentError);
      expect(() => build(url: 'api.bkdash.example'), throwsArgumentError);
      expect(() => build(url: 'ftp://api.bkdash.example'), throwsArgumentError);
    });

    test('builds /v1 endpoints without doubling or dropping the slash', () {
      expect(build().endpoint('/v1/config'), Uri.parse('https://api.bkdash.example/v1/config'));
      expect(build().endpoint('v1/config'), Uri.parse('https://api.bkdash.example/v1/config'));
      expect(
        build(url: 'https://api.bkdash.example/gateway/').endpoint('/v1/config'),
        Uri.parse('https://api.bkdash.example/gateway/v1/config'),
      );
    });

    test('a build without the dart-defines fails instead of guessing an origin', () {
      // In a test the defines are absent, which is exactly the missing
      // --dart-define-from-file case.
      expect(AppConfig.fromEnvironment, throwsArgumentError);
    });

    test('compares by value and prints the environment, never a secret', () {
      expect(build(), build());
      expect(build().hashCode, build().hashCode);
      expect(build(env: 'dev'), isNot(build(env: 'prod')));
      expect(build().toString(), 'AppConfig(DEV, https://api.bkdash.example)');
    });

    test('keeps the compiled environment when only the origin changes', () {
      final staging = build(env: 'staging');
      final overridden = staging.withApiBaseUrl(Uri.parse('http://192.168.1.105:8081'));

      expect(overridden.environment, AppEnvironment.staging);
      expect(overridden.apiBaseUrl, Uri.parse('http://192.168.1.105:8081'));
      expect(overridden.endpoint('/v1/config'), Uri.parse('http://192.168.1.105:8081/v1/config'));
      expect(staging.apiBaseUrl, Uri.parse('https://api.bkdash.example'));
    });

    test('rejects an origin that is not an absolute http(s) URL', () {
      final config = build();

      expect(() => config.withApiBaseUrl(Uri.parse('ftp://host')), throwsArgumentError);
      expect(() => config.withApiBaseUrl(Uri.parse('/v1')), throwsArgumentError);
    });
  });
}
