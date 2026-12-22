import 'dart:collection';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:dio/dio.dart';

/// The latency summary of one endpoint (method + normalised route).
///
/// Values are milliseconds over the most recent samples in the rolling window:
/// p50 and p95 use the nearest-rank definition, and [samples] is how many
/// observations the summary is based on. The route never contains query
/// parameters or resource ids, so a summary is safe to log or share.
final class EndpointTiming {
  const EndpointTiming({
    required this.method,
    required this.route,
    required this.samples,
    required this.p50Ms,
    required this.p95Ms,
  });

  final String method;
  final String route;
  final int samples;
  final int p50Ms;
  final int p95Ms;

  /// One line for the diagnostics report and a log record.
  String describe() => '$method $route p50=${p50Ms}ms p95=${p95Ms}ms n=$samples';

  @override
  String toString() => 'EndpointTiming(${describe()})';
}

/// Per-endpoint request latency collected from the field (audit 2.9).
///
/// The design forbids a third-party analytics SDK in v1, so the transport keeps
/// its own bounded rolling window per method and normalised route. The
/// diagnostics report exposes the top endpoints and the logger writes a
/// periodic PII-free summary as a Crashlytics breadcrumb; support can ask for
/// the report to read real p95s per endpoint without any new dependency.
final class RequestTimingMetrics {
  RequestTimingMetrics({this.windowSize = 200, this.maxRoutes = 100}) {
    if (windowSize < 1) {
      throw ArgumentError.value(windowSize, 'windowSize', 'must be at least 1');
    }
    if (maxRoutes < 1) {
      throw ArgumentError.value(maxRoutes, 'maxRoutes', 'must be at least 1');
    }
  }

  /// How many recent durations are kept per endpoint.
  final int windowSize;

  /// The cap on distinct method + route keys kept in memory.
  final int maxRoutes;

  final LinkedHashMap<String, _RouteWindow> _windows = LinkedHashMap<String, _RouteWindow>();
  int _totalRecorded = 0;

  /// Every recorded request, including samples since evicted from a window.
  int get totalRecorded => _totalRecorded;

  /// Adds one observation; non-positive or clock-skewed durations count as 0.
  void record({required String method, required String path, required Duration duration}) {
    final String normalisedMethod = method.toUpperCase();
    final String route = normalizePath(path);
    final String key = '$normalisedMethod $route';
    final _RouteWindow window = _windows.remove(key) ?? _RouteWindow(normalisedMethod, route);
    _windows[key] = window;
    window.samples.addLast(duration.isNegative ? 0 : duration.inMilliseconds);
    while (window.samples.length > windowSize) {
      window.samples.removeFirst();
    }
    while (_windows.length > maxRoutes) {
      _windows.remove(_windows.keys.first);
    }
    _totalRecorded++;
  }

  /// The summary of one endpoint, or null when it has no samples.
  EndpointTiming? timingFor({required String method, required String path}) {
    return _windows['${method.toUpperCase()} ${normalizePath(path)}']?.summary();
  }

  /// Every endpoint's summary, ordered by method and route for stable output.
  List<EndpointTiming> snapshot() {
    final List<EndpointTiming> timings = <EndpointTiming>[
      for (final _RouteWindow window in _windows.values)
        if (window.summary() case final EndpointTiming summary) summary,
    ];
    timings.sort((a, b) {
      final int methodOrder = a.method.compareTo(b.method);
      return methodOrder != 0 ? methodOrder : a.route.compareTo(b.route);
    });
    return List<EndpointTiming>.unmodifiable(timings);
  }

  /// The slowest endpoints by p95, at most [limit] entries.
  List<EndpointTiming> top({int limit = 10}) {
    if (limit < 1) return const <EndpointTiming>[];
    final List<EndpointTiming> timings = snapshot().toList()
      ..sort((a, b) {
        final int p95Order = b.p95Ms.compareTo(a.p95Ms);
        if (p95Order != 0) return p95Order;
        final int methodOrder = a.method.compareTo(b.method);
        return methodOrder != 0 ? methodOrder : a.route.compareTo(b.route);
      });
    return List<EndpointTiming>.unmodifiable(timings.take(limit));
  }

  void clear() {
    _windows.clear();
    _totalRecorded = 0;
  }

  static final RegExp _uuid = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );
  static final RegExp _uuidWithoutDashes = RegExp(r'^[0-9a-fA-F]{24,36}$');
  static final RegExp _digits = RegExp(r'^\d+$');
  static final RegExp _longToken = RegExp(r'^[A-Za-z0-9]{16,}$');
  static final RegExp _digit = RegExp(r'\d');
  static final RegExp _separator = RegExp(r'[-_]');

  /// Replaces resource ids with `{id}` so field metrics aggregate by endpoint.
  ///
  /// Query strings and fragments are dropped (they can carry a search term or
  /// an e-mail), UUIDs, numeric ids, prefixed ids such as `order-123` and long
  /// opaque tokens become `{id}`. Static segments such as `/v1/price-lists`
  /// and `/v1/cash-sale` stay readable.
  static String normalizePath(String path) {
    final String clean = path.split('?').first.split('#').first;
    if (clean.isEmpty) return '/';
    final List<String> segments = clean.split('/');
    return <String>[
      for (final String segment in segments)
        if (segment.isEmpty) segment else (_looksLikeId(segment) ? '{id}' : segment),
    ].join('/');
  }

  static bool _looksLikeId(String segment) {
    if (_digits.hasMatch(segment)) return true;
    if (_uuid.hasMatch(segment)) return true;
    if (_uuidWithoutDashes.hasMatch(segment)) return true;
    if (_longToken.hasMatch(segment)) return true;
    // `order-123`, `cus_9f3a`, `item-4`: a separator plus a digit is an id,
    // while hyphenated route words (`price-lists`, `cash-sale`) have no digit.
    return _separator.hasMatch(segment) && _digit.hasMatch(segment);
  }
}

final class _RouteWindow {
  _RouteWindow(this.method, this.route);

  final String method;
  final String route;
  final ListQueue<int> samples = ListQueue<int>();

  EndpointTiming? summary() {
    if (samples.isEmpty) return null;
    final List<int> sorted = samples.toList()..sort();
    return EndpointTiming(
      method: method,
      route: route,
      samples: sorted.length,
      p50Ms: _percentile(sorted, 50),
      p95Ms: _percentile(sorted, 95),
    );
  }

  static int _percentile(List<int> sorted, int percent) {
    // Nearest rank with integer arithmetic: ceil(percent / 100 * n) - 1.
    final int rank = (percent * sorted.length + 99) ~/ 100 - 1;
    return sorted[rank.clamp(0, sorted.length - 1)];
  }
}

/// Records how long each request took, by normalised endpoint, without bodies,
/// query strings or headers.
///
/// [clock] is injectable so a test can advance time inside its fake adapter.
/// Every [logEvery] records a summary line is logged at `info` (Crashlytics
/// breadcrumb in release) with method, route, p50, p95 and sample count.
final class RequestTimingInterceptor extends Interceptor {
  RequestTimingInterceptor(
    this.metrics, {
    this.logger,
    DateTime Function()? clock,
    this.logEvery = 25,
  }) : _clock = clock ?? DateTime.now;

  final RequestTimingMetrics metrics;
  final BkdashLogger? logger;
  final DateTime Function() _clock;

  /// Log a summary every this many records; `0` disables the log line.
  final int logEvery;

  /// Where the start instant lives on [RequestOptions.extra].
  static const String startedAtKey = 'requestTimingStartedAt';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[startedAtKey] = _clock();
    handler.next(options);
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    _record(response.requestOptions);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _record(err.requestOptions);
    handler.next(err);
  }

  void _record(RequestOptions options) {
    final Object? startedAt = options.extra[startedAtKey];
    if (startedAt is! DateTime) return;
    final Duration elapsed = _clock().difference(startedAt);
    final RequestTimingMetrics metrics = this.metrics;
    metrics.record(
      method: options.method,
      path: options.uri.path,
      duration: elapsed.isNegative ? Duration.zero : elapsed,
    );

    final BkdashLogger? sink = logger;
    if (sink == null || logEvery <= 0 || metrics.totalRecorded % logEvery != 0) {
      return;
    }
    final EndpointTiming? summary = metrics.timingFor(
      method: options.method,
      path: options.uri.path,
    );
    if (summary == null) return;
    sink.log(
      LogLevel.info,
      'api request timing',
      fields: <String, Object?>{
        'method': summary.method,
        'route': summary.route,
        'p50Ms': summary.p50Ms,
        'p95Ms': summary.p95Ms,
        'samples': summary.samples,
      },
    );
  }
}
