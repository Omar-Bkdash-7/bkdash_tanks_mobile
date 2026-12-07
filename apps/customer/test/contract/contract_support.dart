import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_testing/bkdash_testing.dart';

/// The inputs of a live C0.2 contract run.
///
/// Every value comes from the environment, never from the repository: the
/// suite registers a disposable customer and (optionally) signs in as a sales
/// account, so nothing it needs may be committed.
///
/// ```
/// CONTRACT_BASE_URL=https://api.staging.example
/// CONTRACT_MAILBOX_URL=https://mail.staging.example   # Mailpit-compatible
/// CONTRACT_STAFF_EMAIL=sales@example.com              # holds sales:write
/// CONTRACT_EVIDENCE_OUT=build/contract/c0.2.json       # optional
/// ```
final class ContractEnvironment {
  ContractEnvironment({
    required this.baseUrl,
    required this.mailboxUrl,
    required this.otpSupportUrl,
    required this.mailboxToken,
    required this.staffEmail,
    required this.evidenceOut,
    required this.provisioningTimeout,
  });

  /// Reads the process environment; a missing input is a message, not a crash.
  factory ContractEnvironment.fromPlatform() {
    Uri? uri(String name) {
      final String? raw = Platform.environment[name]?.trim();
      if (raw == null || raw.isEmpty) return null;
      final Uri? parsed = Uri.tryParse(raw);
      if (parsed == null || !parsed.hasScheme || parsed.host.isEmpty) return null;
      return parsed;
    }

    String? text(String name) {
      final String? raw = Platform.environment[name]?.trim();
      return raw == null || raw.isEmpty ? null : raw;
    }

    final String? rawTimeout = text('CONTRACT_PROVISIONING_TIMEOUT_SECONDS');
    final int seconds = int.tryParse(rawTimeout ?? '') ?? 60;
    return ContractEnvironment(
      baseUrl: uri('CONTRACT_BASE_URL'),
      mailboxUrl: uri('CONTRACT_MAILBOX_URL'),
      otpSupportUrl: uri('CONTRACT_OTP_SUPPORT_URL'),
      mailboxToken: text('CONTRACT_MAILBOX_TOKEN'),
      staffEmail: text('CONTRACT_STAFF_EMAIL'),
      evidenceOut: switch (text('CONTRACT_EVIDENCE_OUT')) {
        null => null,
        final String path => File(path),
      },
      provisioningTimeout: Duration(seconds: seconds < 5 ? 5 : seconds),
    );
  }

  /// The gateway origin (no `/v1`), or null when the suite is disabled.
  final Uri? baseUrl;

  /// A Mailpit-compatible mailbox API, the way staging delivers a login code.
  final Uri? mailboxUrl;

  /// A guarded staging-only endpoint answering `{"code":"123456"}`.
  final Uri? otpSupportUrl;

  final String? mailboxToken;

  /// A staff account with `sales:write`; it approves and blocks the customer.
  final String? staffEmail;

  /// Where the evidence report is written when the run finishes.
  final File? evidenceOut;

  /// How long `/me` may stay unprovisioned before the run fails.
  final Duration provisioningTimeout;

  /// The one HTTP client the raw probes share; created on first use so a
  /// skipped suite opens no socket.
  late final JsonHttp http = JsonHttp();

  /// Why the suite cannot run, or null when every required input is present.
  String? get skipReason {
    if (baseUrl == null) {
      return 'set CONTRACT_BASE_URL to the staging origin to run the live contract suite';
    }
    if (mailboxUrl == null && otpSupportUrl == null) {
      return 'set CONTRACT_MAILBOX_URL (Mailpit) or CONTRACT_OTP_SUPPORT_URL';
    }
    if (staffEmail == null) {
      return 'set CONTRACT_STAFF_EMAIL (an account holding sales:write)';
    }
    return null;
  }

  /// An absolute URL under [baseUrl], keeping any base path the origin has.
  Uri url(String path, [Map<String, String>? query]) => _under(baseUrl!, path, query);

  /// The login code for [email], through whichever source is configured.
  ///
  /// Polling is deliberate: the notification is delivered asynchronously and
  /// an OTP is only valid once, so reading too early must not burn the code.
  Future<String> otpFor(String email) async {
    final DateTime deadline = DateTime.now().add(const Duration(seconds: 60));
    while (true) {
      final String? code = await _readOtp(email);
      if (code != null && code.isNotEmpty) return code;
      if (DateTime.now().isAfter(deadline)) {
        throw StateError('no login code for $email within 60 s');
      }
      await Future<void>.delayed(const Duration(seconds: 2));
    }
  }

  Future<String?> _readOtp(String email) async {
    final Uri? support = otpSupportUrl;
    if (support != null) {
      final JsonReply reply = await http.send(
        'GET',
        support.replace(
          queryParameters: <String, String>{...support.queryParameters, 'email': email},
        ),
        token: mailboxToken,
      );
      final Object? code = objectOf(reply.body)?['code'];
      return code is String ? code : null;
    }

    final Uri mailbox = mailboxUrl!;
    final JsonReply search = await http.send(
      'GET',
      _under(mailbox, '/api/v1/search', <String, String>{'query': 'to:$email'}),
      token: mailboxToken,
    );
    final String? id = _firstMessageId(search.body);
    if (id == null) return null;
    final JsonReply message = await http.send(
      'GET',
      _under(mailbox, '/api/v1/message/$id'),
      token: mailboxToken,
    );
    return _findOtp(message.body);
  }

  static String? _firstMessageId(Object? body) {
    final Object? messages = objectOf(body)?['messages'];
    if (messages is! List || messages.isEmpty) return null;
    final Object? first = messages.first;
    if (first is! Map) return null;
    final Object? id = first['ID'] ?? first['id'];
    return id is String && id.isNotEmpty ? id : null;
  }

  static String? _findOtp(Object? node) {
    if (node is String) {
      final RegExpMatch? match = RegExp(
        r'code is:\s*(?:<[^>]+>\s*)*([0-9]{4,10})',
        caseSensitive: false,
      ).firstMatch(node);
      return match?.group(1);
    }
    if (node is Map) {
      for (final Object? value in node.values) {
        final String? found = _findOtp(value);
        if (found != null) return found;
      }
    }
    if (node is List) {
      for (final Object? value in node) {
        final String? found = _findOtp(value);
        if (found != null) return found;
      }
    }
    return null;
  }
}

/// Resolves [path] under [origin], preserving an origin path such as `/gateway`.
Uri _under(Uri origin, String path, [Map<String, String>? query]) {
  final String prefix = origin.path.endsWith('/')
      ? origin.path.substring(0, origin.path.length - 1)
      : origin.path;
  return origin.replace(path: '$prefix$path', queryParameters: query);
}

/// The decoded body of a permissive JSON request.
final class JsonReply {
  const JsonReply(this.statusCode, this.body);

  final int statusCode;

  /// The decoded JSON, or the raw text when the answer was not JSON.
  final Object? body;

  bool get isSuccess => statusCode >= 200 && statusCode < 300;
}

/// A small `dart:io` client for the probes that must bypass the app's
/// interceptors (the mailbox, and an order posted with no `Idempotency-Key`).
///
/// It never throws on a non-2xx answer: a refusal is evidence, and the caller
/// records its status and code.
final class JsonHttp {
  JsonHttp([HttpClient? client]) : _client = client ?? HttpClient();

  final HttpClient _client;

  Future<JsonReply> send(
    String method,
    Uri url, {
    String? token,
    Object? body,
    Map<String, String>? headers,
  }) {
    return _send(
      method,
      url,
      token: token,
      body: body,
      headers: headers,
    ).timeout(const Duration(seconds: 45));
  }

  Future<JsonReply> _send(
    String method,
    Uri url, {
    String? token,
    Object? body,
    Map<String, String>? headers,
  }) async {
    _client.connectionTimeout = const Duration(seconds: 20);
    final HttpClientRequest request = await _client.openUrl(method, url);
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    if (body != null) request.headers.contentType = ContentType.json;
    if (token != null) {
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
    }
    headers?.forEach(request.headers.set);
    if (body != null) request.write(jsonEncode(body));

    final HttpClientResponse response = await request.close();
    final String text = await response.transform(utf8.decoder).join();
    Object? decoded;
    if (text.isNotEmpty) {
      try {
        decoded = jsonDecode(text);
      } on FormatException {
        decoded = text;
      }
    }
    return JsonReply(response.statusCode, decoded);
  }

  void close() => _client.close(force: true);
}

/// One signed-in (or about-to-sign-in) client of the live gateway.
///
/// It uses the app's own [AuthModule], so the run exercises the same transport,
/// interceptors, token refresh and generated clients the customer app uses.
final class ContractSession {
  ContractSession._(this._environment, this.module, this.http);

  factory ContractSession.create(ContractEnvironment environment, JsonHttp http) {
    final AuthModule module = AuthModule(
      baseUrl: environment.baseUrl!,
      logger: const NoopLogger(),
      store: SecureSessionStore(storage: InMemorySecureStorage(), environment: AppEnvironment.dev),
      clock: const SystemClock(),
    );
    return ContractSession._(environment, module, http);
  }

  final ContractEnvironment _environment;
  final AuthModule module;
  final JsonHttp http;

  String? email;

  MeClient get me => module.http.api.me;

  CustomersClient get customers => module.http.api.customers;

  ConfigClient get config => module.http.api.config;

  /// Requests a code, reads it from the mailbox and opens the session.
  Future<void> signIn(String address) async {
    await module.repository.requestOtp(address);
    final String code = await _environment.otpFor(address);
    final TokenPair pair = await module.repository.verifyOtp(email: address, code: code);
    await module.controller.signIn(pair);
    email = address;
  }

  Future<String> accessToken() => module.controller.accessToken();

  Future<void> dispose() => module.dispose();
}

/// The answer of one contract call, reduced to what the matrix records.
final class Outcome<T> {
  const Outcome.ok(this.data) : code = null;

  const Outcome.refused(this.code) : data = null;

  final T? data;

  /// The stable catalogue code (`not_found`, `customer_inactive`, …), or the
  /// local failure name when the call did not reach a refusal.
  final String? code;

  bool get ok => data != null;
}

/// Runs [call] and turns an [AppFailure] into its contract code.
Future<Outcome<T>> attempt<T>(Future<T> Function() call) async {
  try {
    return Outcome<T>.ok(await call());
  } on BusinessFailure catch (failure) {
    return Outcome<T>.refused(failure.businessCode);
  } on AppFailure catch (failure) {
    return Outcome<T>.refused(failure.code);
  } on ArgumentError catch (error) {
    return Outcome<T>.refused('argument_error: ${error.message}');
  }
}

/// One recorded request/answer of the live run.
final class ContractObservation {
  const ContractObservation({required this.step, this.route, this.status, this.code, this.note});

  final String step;
  final String? route;
  final int? status;
  final String? code;
  final String? note;

  Map<String, Object?> toJson() => <String, Object?>{
    'step': step,
    if (route != null) 'route': route,
    if (status != null) 'status': status,
    if (code != null) 'code': code,
    if (note != null) 'note': note,
  };

  String get markdownRow =>
      '| ${_cell(step)} | ${_cell(route)} | ${_cell(status?.toString())} | '
      '${_cell(code)} | ${_cell(note)} |';

  static String _cell(String? value) => (value ?? '').replaceAll('|', '\\|').replaceAll('\n', ' ');
}

/// The evidence of a run: a Markdown table for the record and a JSON file the
/// operator can attach without retyping a number.
final class ContractEvidence {
  ContractEvidence(this.environment);

  final ContractEnvironment environment;
  final List<ContractObservation> observations = <ContractObservation>[];

  ContractObservation record({
    required String step,
    String? route,
    int? status,
    String? code,
    String? note,
  }) {
    final ContractObservation observation = ContractObservation(
      step: step,
      route: route,
      status: status,
      code: code,
      note: note,
    );
    observations.add(observation);
    stdout.writeln('  ${observation.markdownRow}');
    return observation;
  }

  String markdown() {
    final StringBuffer buffer = StringBuffer()
      ..writeln('| step | route | status | code | note |')
      ..writeln('|---|---|---|---|---|');
    for (final ContractObservation observation in observations) {
      buffer.writeln(observation.markdownRow);
    }
    return buffer.toString();
  }

  Future<File?> write() async {
    final File? target = environment.evidenceOut;
    if (target == null) return null;
    await target.parent.create(recursive: true);
    await target.writeAsString(
      const JsonEncoder.withIndent('  ').convert(<String, Object?>{
        'contract': 'C0.2 /me state matrix',
        'generatedAt': DateTime.now().toUtc().toIso8601String(),
        'baseUrl': environment.baseUrl?.toString(),
        'platform': '${Platform.operatingSystem} ${Platform.operatingSystemVersion}',
        'observations': observations.map((ContractObservation o) => o.toJson()).toList(),
      }),
    );
    stdout.writeln('\nEvidence written to ${target.path}');
    return target;
  }
}

/// A disposable phone number in the E.164 shape the registration route checks.
///
/// The random suffix keeps repeated runs apart; a staging reset may still have
/// the previous one, so registration treats a duplicate as a setup failure and
/// names it instead of silently reusing an account.
String disposablePhone() {
  final Random random = Random.secure();
  final String suffix = List<String>.generate(8, (_) => random.nextInt(10).toString()).join();
  return '+9639$suffix';
}

/// A unique disposable address for the run.
String disposableEmail() {
  final int stamp = DateTime.now().microsecondsSinceEpoch;
  final int suffix = Random.secure().nextInt(1 << 20);
  return 'c0.2-contract-$stamp-$suffix@example.com';
}

/// A valid UUID no customer owns, used to prove the scoped-404 rule.
const String foreignOrderId = '00000000-0000-7000-8000-000000000000';

/// The JSON body as a map, tolerant of the runtime map types `jsonDecode`
/// produces.
Map<String, Object?>? objectOf(Object? value) {
  if (value is! Map) return null;
  final Map<String, Object?> result = <String, Object?>{};
  value.forEach((Object? key, Object? item) => result[key.toString()] = item);
  return result;
}

/// Whether a decimal money/quantity string is exactly zero.
bool isZeroDecimal(String value) => RegExp(r'^-?0+(\.0+)?$').hasMatch(value.trim());

/// Fails the run with a readable message instead of a later null dereference.
void requireCondition(bool condition, String message) {
  if (!condition) throw StateError(message);
}
