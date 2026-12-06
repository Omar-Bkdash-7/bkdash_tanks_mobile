import 'dart:async';

import 'package:dio/dio.dart';

/// The header the gateway adds when a document's `fxRate` is far from the
/// official one (ADR-063 in the backend).
///
/// The warning is informational — the document was accepted — so it must not
/// be an error. The UI shows a non-blocking bar (design/05); this stream is how
/// it learns about one.
final class RateDeviationWarning {
  const RateDeviationWarning({
    required this.raw,
    this.currency,
    this.rate,
    this.officialRate,
    this.deviationPercent,
    this.limitPercent,
  });

  /// Reads the header value.
  ///
  /// The gateway formats it as
  /// `USD 16000 vs official 14500 (10.34% off, limit 5%)`. The pieces are
  /// parsed for display, but [raw] is always kept: the header is free text, and
  /// a wording change must degrade to "show the server's sentence", not to a
  /// crash or a lost warning. Rates stay strings, like every rate in the app.
  factory RateDeviationWarning.parse(String raw) {
    final Match? match = _pattern.firstMatch(raw.trim());
    if (match == null) return RateDeviationWarning(raw: raw);
    return RateDeviationWarning(
      raw: raw,
      currency: match.group(1),
      rate: match.group(2),
      officialRate: match.group(3),
      deviationPercent: match.group(4),
      limitPercent: match.group(5),
    );
  }

  static final RegExp _pattern = RegExp(
    r'^(\S+)\s+(\S+)\s+vs official\s+(\S+)\s+\((\d+(?:\.\d+)?)% off, limit (\d+(?:\.\d+)?)%\)$',
  );

  /// The header exactly as the server sent it.
  final String raw;

  /// The document's currency, when the header could be read.
  final String? currency;

  /// The rate the caller supplied, as a decimal string.
  final String? rate;

  /// The official rate at the time of the answer, as a decimal string.
  final String? officialRate;

  /// How far [rate] is from [officialRate], as the server's percentage string.
  final String? deviationPercent;

  /// The configured warning threshold, as the server's percentage string.
  final String? limitPercent;

  @override
  String toString() => 'RateDeviationWarning($raw)';
}

/// Surfaces `X-Rate-Deviation-Warning` as a broadcast stream of events.
///
/// A response may carry the header on any money-bearing write; the screen that
/// made the call subscribes while it is open. The stream is broadcast and does
/// not replay: a warning belongs to the answer that carried it, and a screen
/// that missed it will get the next one.
final class RateDeviationInterceptor extends Interceptor {
  /// The header name, lower-case as Dio stores response headers.
  static const String header = 'x-rate-deviation-warning';

  final StreamController<RateDeviationWarning> _warnings =
      StreamController<RateDeviationWarning>.broadcast();

  /// Every warning seen on this client.
  Stream<RateDeviationWarning> get warnings => _warnings.stream;

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    _publish(response.headers);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // A refusal does not change a document, but a 2xx that arrived through a
    // retry still could; keep the same observation on the error path for the
    // rare answer that carries both.
    _publish(err.response?.headers);
    handler.next(err);
  }

  void _publish(Headers? headers) {
    final String? raw = headers?.value(header);
    if (raw == null || raw.trim().isEmpty) return;
    _warnings.add(RateDeviationWarning.parse(raw));
  }

  /// Ends the stream; the client is being disposed.
  Future<void> close() => _warnings.close();
}
