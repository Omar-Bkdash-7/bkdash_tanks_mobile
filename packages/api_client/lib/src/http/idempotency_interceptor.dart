import 'package:bkdash_core/bkdash_core.dart';
import 'package:dio/dio.dart';

/// The idempotency contract of design/03, in one place.
///
/// A state-changing call sends `Idempotency-Key`; the caller chooses it because
/// it is the same key that makes a resumed submission (the pending-submission
/// tray) replay instead of posting twice. The interceptor only validates and
/// forwards it — it never invents one, because a generated key on every retry
/// would defeat the header.
///
/// The key travels twice: on `Options.extra` under [extraKey] for the
/// interceptor to validate, and in the header for the wire. The generated
/// `*_client.dart` methods only set the header, so a generated write sent
/// through `BkdashDio`/`BkdashHttp` must also pass
/// `options: Options(extra: {Idempotency.extraKey: key})`; hand-written
/// repositories bundle both.
abstract final class Idempotency {
  /// The header of the contract.
  static const String header = 'Idempotency-Key';

  /// Where the caller puts the key on `Options.extra`.
  static const String extraKey = 'idempotencyKey';

  /// Where a caller marks a request the contract exempts from the header.
  ///
  /// Auth/session routes and the read-only stock-availability `POST` are the
  /// exemptions of `idempotency-policy.ts`: their answers carry single-use
  /// credentials or write nothing, so a replayed key would be wrong rather than
  /// helpful. The interceptor still validates a key when one is present.
  static const String skipKey = 'skipIdempotencyKey';

  /// The contract's minimum length.
  static const int minLength = 8;

  /// A fresh key: 128 random bits as 32 hex characters, like a correlation id.
  ///
  /// It is not a UUID because nothing interprets it; it only has to be unique
  /// and unguessable.
  static String newKey() => RandomKeyGenerator().newKey();
}

/// Validates the caller-supplied idempotency key and puts it on the wire.
///
/// A missing or short key on an unsafe method is a programming error, not a
/// server refusal: it is raised as an [ArgumentError] (and surfaced as such by
/// [BkdashDio]) instead of being silently replaced, because the whole point of
/// the header is that *the same* intent carries *the same* key.
final class IdempotencyInterceptor extends Interceptor {
  IdempotencyInterceptor({this.requireForUnsafeMethods = true});

  /// Whether POST/PUT/PATCH/DELETE must carry a key.
  ///
  /// On by default: design/03 asks for one on every state-changing call, and
  /// the retry policy can only replay a POST that has one.
  final bool requireForUnsafeMethods;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.extra[Idempotency.skipKey] == true) {
      options.headers.remove(Idempotency.header);
      handler.next(options);
      return;
    }

    final Object? raw = options.extra[Idempotency.extraKey];
    if (raw == null) {
      if (requireForUnsafeMethods && _isUnsafe(options.method)) {
        handler.reject(
          _invalid(
            options,
            ArgumentError.value(
              null,
              Idempotency.extraKey,
              '${options.method} needs an idempotency key of at least '
              '${Idempotency.minLength} characters',
            ),
          ),
        );
        return;
      }
      handler.next(options);
      return;
    }

    if (raw is! String) {
      handler.reject(
        _invalid(
          options,
          ArgumentError.value(
            raw,
            Idempotency.extraKey,
            'must be a String, not ${raw.runtimeType}',
          ),
        ),
      );
      return;
    }

    final String key = raw.trim();
    if (key.length < Idempotency.minLength) {
      handler.reject(
        _invalid(
          options,
          ArgumentError.value(
            raw,
            Idempotency.extraKey,
            'must be at least ${Idempotency.minLength} characters',
          ),
        ),
      );
      return;
    }

    options.headers[Idempotency.header] = key;
    // Normalise the extra too, so a retry sends exactly what the first attempt
    // sent even if the caller passed surrounding whitespace.
    options.extra[Idempotency.extraKey] = key;
    handler.next(options);
  }

  static bool _isUnsafe(String method) {
    final upper = method.toUpperCase();
    return upper == 'POST' || upper == 'PUT' || upper == 'PATCH' || upper == 'DELETE';
  }

  static DioException _invalid(RequestOptions options, ArgumentError error) => DioException(
    requestOptions: options,
    error: error,
    type: DioExceptionType.unknown,
    message: error.message?.toString(),
  );
}
