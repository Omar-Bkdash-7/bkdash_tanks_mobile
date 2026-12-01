import 'package:bkdash_core/bkdash_core.dart';

import '../backend_error_codes.g.dart';
import '../l10n/app_localizations.dart';

/// Turns a backend error code, or an [AppFailure], into a sentence a person can
/// read, plus the support code when the server sent one.
///
/// The catalogue is the backend's own (`contracts/error-codes.json`, generated
/// into [backendErrorCodes]), which is why the app does not keep a second list
/// of business codes: a code the server adds today shows its Arabic immediately
/// instead of needing a string change here.
///
/// Codes the build does not know (a newer server) fall back to
/// [AppLocalizations.errorUnknownCode] — never to the raw code, which would be
/// untranslatable noise on a screen.
final class ErrorMessageResolver {
  const ErrorMessageResolver(this.strings);

  final AppLocalizations strings;

  /// The message for [code]; [supportCode] is appended when present.
  String forCode(String? code, {String? supportCode}) {
    final row = code == null ? null : backendErrorCodeFor(code);
    final message = row == null
        ? strings.errorUnknownCode
        : (strings.localeName.startsWith('ar') ? row.ar : row.en);
    return _withSupport(message, supportCode);
  }

  /// The message for a failure the repository already classified.
  ///
  /// Transport failures get the app's own copy (the server never saw the
  /// request); business failures show the server's message for their code,
  /// because that text is the contract's.
  String forFailure(AppFailure failure) {
    final support = failure.correlationId;
    return switch (failure) {
      NetworkFailure() => _withSupport(strings.errorNetwork, support),
      TimeoutFailure() => _withSupport(strings.errorTimeout, support),
      UnauthorizedFailure() => _withSupport(strings.errorUnauthorized, support),
      RateLimitedFailure() => _withSupport(strings.errorRateLimited, support),
      ForbiddenFailure() => _withSupport(strings.stateForbidden, support),
      BusinessFailure(:final businessCode) => forCode(businessCode, supportCode: support),
      ValidationFailure() ||
      NotFoundFailure() ||
      ConflictFailure() ||
      ServerFailure() ||
      UnknownFailure() => _withSupport(strings.errorUnexpected, support),
    };
  }

  String _withSupport(String message, String? supportCode) =>
      supportCode == null ? message : '$message\n${strings.errorSupportCode(supportCode)}';
}
