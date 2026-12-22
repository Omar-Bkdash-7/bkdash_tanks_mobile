/// Which deployment an app build talks to.
///
/// The value comes from `APP_ENV` in `config/<environment>.json`, passed with
/// `--dart-define-from-file`; it is never read from the network, so a build
/// cannot be redirected at runtime.
enum AppEnvironment {
  dev,
  staging,
  prod;

  /// Parses the `APP_ENV` value, case-insensitively.
  ///
  /// `production` is accepted as a synonym of `prod` because that is the word
  /// people type by habit; anything else is a build error, not a fallback.
  static AppEnvironment parse(String raw) {
    final value = raw.trim().toLowerCase();
    return switch (value) {
      'dev' => AppEnvironment.dev,
      'staging' => AppEnvironment.staging,
      'prod' || 'production' => AppEnvironment.prod,
      _ => throw ArgumentError.value(raw, 'APP_ENV', 'must be one of dev, staging, prod'),
    };
  }

  /// The short label the environment badge shows.
  String get label => switch (this) {
    AppEnvironment.dev => 'DEV',
    AppEnvironment.staging => 'STAGING',
    AppEnvironment.prod => 'PROD',
  };

  /// Whether this build may be shipped to users.
  bool get isProduction => this == AppEnvironment.prod;

  /// The host the app's https App Links use for this deployment.
  ///
  /// Placeholders until the real domain exists (ADR-004), matching the
  /// per-flavour `appLinkHost` manifest placeholder. Only links on this host
  /// are honoured by the router on a cold start.
  String get appLinkHost => switch (this) {
    AppEnvironment.dev => 'dev.bkdash.example',
    AppEnvironment.staging => 'staging.bkdash.example',
    AppEnvironment.prod => 'bkdash.example',
  };
}
