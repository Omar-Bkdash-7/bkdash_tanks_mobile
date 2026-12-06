import 'package:bkdash_core/bkdash_core.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';

/// A [Dio] that surfaces the HTTP stack's failures as [AppFailure]s.
///
/// Every refusal is mapped to the app's vocabulary by
/// `ErrorMapperInterceptor`, which can only store the failure on a
/// [DioException] (that is the type Dio's interceptor API accepts). This
/// subclass unwraps it, so a repository or a generated client awaits a normal
/// call and catches `NetworkFailure`, `NotFoundFailure`, … — never a
/// transport-specific exception.
///
/// A caller mistake (a missing or short idempotency key) is *not* an
/// [AppFailure]: it is a bug in the app, and it is rethrown as the
/// [ArgumentError] the interceptor raised.
final class BkdashDio extends DioMixin implements Dio {
  BkdashDio({required BaseOptions options, HttpClientAdapter? adapter}) {
    this.options = options;
    httpClientAdapter = adapter ?? IOHttpClientAdapter();
  }

  @override
  Future<Response<T>> fetch<T>(RequestOptions requestOptions) async {
    try {
      return await super.fetch<T>(requestOptions);
    } on DioException catch (error, stackTrace) {
      final cause = error.error;
      if (cause is AppFailure || cause is ArgumentError) {
        Error.throwWithStackTrace(cause as Object, stackTrace);
      }
      rethrow;
    }
  }
}
