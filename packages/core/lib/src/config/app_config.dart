import 'app_environment.dart';

/// The build-time configuration of one app build.
///
/// Only what is genuinely per-deployment belongs here: everything else comes
/// from `GET /v1/config` at runtime ([SystemConfig] in `api_client`). Nothing
/// secret can live here, because `--dart-define` values are readable in the
/// built binary.
final class AppConfig {
  const AppConfig({required this.environment, required this.apiBaseUrl});

  /// Builds the configuration from the two `--dart-define` values.
  ///
  /// Both are validated here, at startup, so a mis-built flavour fails loudly
  /// with the offending value instead of silently calling the wrong origin.
  factory AppConfig.fromDefines({required String rawEnvironment, required String rawApiBaseUrl}) {
    if (rawEnvironment.trim().isEmpty) {
      throw ArgumentError.value(
        rawEnvironment,
        'APP_ENV',
        'missing; pass --dart-define-from-file=config/<environment>.json',
      );
    }
    final environment = AppEnvironment.parse(rawEnvironment);

    final rawUrl = rawApiBaseUrl.trim();
    if (rawUrl.isEmpty) {
      throw ArgumentError.value(
        rawApiBaseUrl,
        'API_BASE_URL',
        'missing; pass --dart-define-from-file=config/<environment>.json',
      );
    }
    final baseUrl = Uri.tryParse(rawUrl);
    if (baseUrl == null || !baseUrl.hasScheme || baseUrl.host.isEmpty) {
      throw ArgumentError.value(rawApiBaseUrl, 'API_BASE_URL', 'not an absolute URL');
    }
    if (baseUrl.scheme != 'http' && baseUrl.scheme != 'https') {
      throw ArgumentError.value(rawApiBaseUrl, 'API_BASE_URL', 'must be http or https');
    }

    return AppConfig(environment: environment, apiBaseUrl: baseUrl);
  }

  /// Reads the values this build was compiled with.
  ///
  /// The defaults are empty on purpose: a build that forgot
  /// `--dart-define-from-file` must fail here, never start against a guess.
  factory AppConfig.fromEnvironment() => AppConfig.fromDefines(
    rawEnvironment: const String.fromEnvironment('APP_ENV'),
    rawApiBaseUrl: const String.fromEnvironment('API_BASE_URL'),
  );

  /// The same build configuration pointed at another origin.
  ///
  /// Only the development shell uses this (a phone cannot reach the host's
  /// `localhost` or the emulator's `10.0.2.2`); the environment stays compiled
  /// in, so a staging or production build can never be redirected this way.
  AppConfig withApiBaseUrl(Uri baseUrl) {
    if (baseUrl.scheme != 'http' && baseUrl.scheme != 'https') {
      throw ArgumentError.value(baseUrl, 'baseUrl', 'must be http or https');
    }
    if (baseUrl.host.isEmpty) {
      throw ArgumentError.value(baseUrl, 'baseUrl', 'must have a host');
    }
    return AppConfig(environment: environment, apiBaseUrl: baseUrl);
  }

  final AppEnvironment environment;

  /// The `/v1` origin, without a trailing slash.
  final Uri apiBaseUrl;

  /// Whether the app must show its environment badge.
  bool get showsEnvironmentBadge => !environment.isProduction;

  /// An absolute `/v1` URL for [path], which may be given with or without a
  /// leading slash.
  Uri endpoint(String path) {
    final normalised = path.startsWith('/') ? path.substring(1) : path;
    final basePath = apiBaseUrl.path.endsWith('/')
        ? apiBaseUrl.path.substring(0, apiBaseUrl.path.length - 1)
        : apiBaseUrl.path;
    return apiBaseUrl.replace(path: '$basePath/$normalised');
  }

  @override
  bool operator ==(Object other) =>
      other is AppConfig && other.environment == environment && other.apiBaseUrl == apiBaseUrl;

  @override
  int get hashCode => Object.hash(environment, apiBaseUrl);

  @override
  String toString() => 'AppConfig(${environment.label}, $apiBaseUrl)';
}
