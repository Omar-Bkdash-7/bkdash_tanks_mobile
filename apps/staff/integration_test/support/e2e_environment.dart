import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_staff/features/preferences/domain/app_preferences.dart';

/// The inputs of one S9.4 role journey.
///
/// Everything is a compile-time `--dart-define`, because an integration test
/// runs on the device and `Platform.environment` there is the device's, not the
/// machine that launched it.
///
/// The defaults address the local compose stack through `adb reverse`:
///
/// ```
/// adb reverse tcp:8081 tcp:8081
/// adb reverse tcp:8025 tcp:8025
/// flutter test integration_test/sales_clerk_day_test.dart -d <device> \
///   --flavor dev \
///   --dart-define=E2E_LOCALE=ar
/// ```
///
/// The nightly runner passes the same names with staging values; no value is
/// read from the repository at runtime.
final class E2EEnvironment {
  E2EEnvironment._({
    required this.config,
    required this.language,
    required this.mailboxUrl,
    required this.mailboxToken,
    required this.salesEmail,
    required this.warehouseEmail,
    required this.productionEmail,
    required this.hrEmail,
    required this.financeEmail,
    required this.suffix,
  });

  factory E2EEnvironment.fromDefines() {
    const String rawApiBaseUrl = String.fromEnvironment(
      'E2E_API_BASE_URL',
      defaultValue: 'http://127.0.0.1:8081',
    );
    const String rawEnvironment = String.fromEnvironment('E2E_APP_ENV', defaultValue: 'dev');
    const String rawMailboxUrl = String.fromEnvironment(
      'E2E_MAILBOX_URL',
      defaultValue: 'http://127.0.0.1:8025',
    );
    const String rawLocale = String.fromEnvironment('E2E_LOCALE', defaultValue: 'en');
    const String rawMailboxToken = String.fromEnvironment('E2E_MAILBOX_TOKEN');

    final Uri mailbox = Uri.parse(rawMailboxUrl);
    if (!mailbox.hasScheme || mailbox.host.isEmpty) {
      throw ArgumentError.value(
        rawMailboxUrl,
        'E2E_MAILBOX_URL',
        'must be an absolute http(s) URL',
      );
    }

    final Random random = Random.secure();
    final String suffix = List<String>.generate(8, (_) => random.nextInt(10).toString()).join();

    return E2EEnvironment._(
      config: AppConfig.fromDefines(rawEnvironment: rawEnvironment, rawApiBaseUrl: rawApiBaseUrl),
      language: rawLocale.toLowerCase() == 'ar' ? AppLanguage.ar : AppLanguage.en,
      mailboxUrl: mailbox,
      mailboxToken: rawMailboxToken.trim().isEmpty ? null : rawMailboxToken.trim(),
      salesEmail: _email('E2E_STAFF_SALES_EMAIL', 'staging.staff.sales@bkdash.local'),
      warehouseEmail: _email('E2E_STAFF_WAREHOUSE_EMAIL', 'staging.staff.warehouse@bkdash.local'),
      productionEmail: _email(
        'E2E_STAFF_PRODUCTION_EMAIL',
        'staging.staff.production@bkdash.local',
      ),
      hrEmail: _email('E2E_STAFF_HR_EMAIL', 'staging.staff.hr@bkdash.local'),
      financeEmail: _email('E2E_STAFF_FINANCE_EMAIL', 'staging.staff.finance@bkdash.local'),
      suffix: suffix,
    );
  }

  static String _email(String name, String fallback) {
    const Map<String, String> defined = <String, String>{
      'E2E_STAFF_SALES_EMAIL': String.fromEnvironment('E2E_STAFF_SALES_EMAIL'),
      'E2E_STAFF_WAREHOUSE_EMAIL': String.fromEnvironment('E2E_STAFF_WAREHOUSE_EMAIL'),
      'E2E_STAFF_PRODUCTION_EMAIL': String.fromEnvironment('E2E_STAFF_PRODUCTION_EMAIL'),
      'E2E_STAFF_HR_EMAIL': String.fromEnvironment('E2E_STAFF_HR_EMAIL'),
      'E2E_STAFF_FINANCE_EMAIL': String.fromEnvironment('E2E_STAFF_FINANCE_EMAIL'),
    };
    final String value = (defined[name] ?? '').trim();
    return value.isEmpty ? fallback : value;
  }

  /// The compiled configuration the app is mounted with.
  final AppConfig config;

  /// The UI language this run proves: the same journey in both.
  final AppLanguage language;

  /// A Mailpit-compatible mailbox; staging sets this to the inbox the OTP
  /// notifications actually reach.
  final Uri mailboxUrl;

  /// An optional bearer token for a guarded mailbox API.
  final String? mailboxToken;

  /// The seeded per-role accounts. Staging passes its own addresses.
  final String salesEmail;
  final String warehouseEmail;
  final String productionEmail;
  final String hrEmail;
  final String financeEmail;

  /// Eight random digits that make every run's codes and documents unique.
  final String suffix;
}

/// One e-mail read through a Mailpit-compatible HTTP API.
final class E2EMailbox {
  E2EMailbox({required this.baseUrl, this.token, HttpClient? client})
    : _client = client ?? HttpClient();

  final Uri baseUrl;
  final String? token;
  final HttpClient _client;

  /// The ids currently in [email]'s inbox. A run records this before it asks
  /// for a code, so an earlier message cannot be mistaken for the new one.
  Future<Set<String>> messageIds(String email) async {
    final Object? body = await _getJson(_searchUri(email));
    final Object? messages = _objectOf(body)?['messages'];
    if (messages is! List) return <String>{};
    return <String>{
      for (final Object? item in messages)
        if (_idOf(item) case final String id) id,
    };
  }

  static String? _idOf(Object? message) {
    final Object? id = _objectOf(message)?['ID'] ?? _objectOf(message)?['id'];
    return id is String && id.isNotEmpty ? id : null;
  }

  /// Polls the inbox until a message that is not in [skipIds] carries a code.
  ///
  /// The notification is asynchronous and an OTP is valid once, so reading too
  /// early must not consume the code; the search is retried, not the OTP.
  Future<String> waitForCode(
    String email, {
    Set<String> skipIds = const <String>{},
    Duration timeout = const Duration(seconds: 90),
  }) async {
    final DateTime deadline = DateTime.now().add(timeout);
    Object? lastError;
    while (DateTime.now().isBefore(deadline)) {
      try {
        final String? code = await _read(email, skipIds);
        if (code != null) return code;
      } on Object catch (error) {
        // A mailbox that is still starting is retried, not fatal; the loop
        // still ends at the deadline and reports the last failure.
        lastError = error;
      }
      await Future<void>.delayed(const Duration(seconds: 2));
    }
    throw StateError(
      'no login code for $email within ${timeout.inSeconds}s'
      '${lastError == null ? '' : ' (last error: $lastError)'}',
    );
  }

  Future<String?> _read(String email, Set<String> skipIds) async {
    final Object? search = await _getJson(_searchUri(email));
    final Object? messages = _objectOf(search)?['messages'];
    if (messages is! List) return null;

    for (final Object? item in messages) {
      final String? id = _idOf(item);
      if (id == null || skipIds.contains(id)) continue;
      final Object? full = await _getJson(_messageUri(id));
      final String? code = _findCode(full);
      if (code != null) return code;
    }
    return null;
  }

  Uri _searchUri(String email) =>
      _under(baseUrl, '/api/v1/search', <String, String>{'query': 'to:$email'});

  Uri _messageUri(String id) => _under(baseUrl, '/api/v1/message/$id');

  Future<Object?> _getJson(Uri url) async {
    _client.connectionTimeout = const Duration(seconds: 20);
    final HttpClientRequest request = await _client
        .getUrl(url)
        .timeout(const Duration(seconds: 30));
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    final String? bearer = token;
    if (bearer != null) {
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $bearer');
    }
    final HttpClientResponse response = await request.close().timeout(const Duration(seconds: 30));
    final String text = await response.transform(utf8.decoder).join();
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError('mailbox answered ${response.statusCode} for $url');
    }
    return text.isEmpty ? null : jsonDecode(text);
  }

  /// The 4-10 digit group in the body. The templates carry the code in its own
  /// paragraph and no other standalone number of that length, in either
  /// language, which is why this does not depend on the copy.
  static String? _findCode(Object? message) {
    final Map<String, Object?>? body = _objectOf(message);
    if (body == null) return null;

    final String? text = body['Text'] as String?;
    final String? fromText = _codeIn(text);
    if (fromText != null) return fromText;

    final String? html = body['HTML'] as String?;
    if (html == null) return null;
    return _codeIn(html.replaceAll(RegExp(r'<[^>]+>'), ' '));
  }

  /// The code that follows the template's marker. The notification templates
  /// introduce it with "code is:", and no other number uses that phrase, so a
  /// stray width or year cannot be mistaken for the code. A marker-less
  /// message falls back to its only standalone 4-10 digit number.
  static String? _codeIn(String? text) {
    if (text == null) return null;
    final RegExpMatch? marked = RegExp(
      r'code is:\s*([0-9]{4,10})',
      caseSensitive: false,
    ).firstMatch(text);
    if (marked != null) return marked.group(1);

    final RegExpMatch? match = RegExp(r'(?:^|[^0-9])([0-9]{4,10})(?![0-9])').firstMatch(text);
    return match?.group(1);
  }

  void close() => _client.close(force: true);
}

Map<String, Object?>? _objectOf(Object? value) {
  if (value is! Map) return null;
  return <String, Object?>{
    for (final MapEntry<Object?, Object?> entry in value.entries) entry.key.toString(): entry.value,
  };
}

/// Resolves [path] under [origin], keeping an origin path such as `/gateway`.
Uri _under(Uri origin, String path, [Map<String, String>? query]) {
  final String prefix = origin.path.endsWith('/')
      ? origin.path.substring(0, origin.path.length - 1)
      : origin.path;
  return origin.replace(path: '$prefix$path', queryParameters: query);
}
