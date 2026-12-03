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
/// [AppLocalizations.error_unknownCode] — never to the raw code, which would be
/// untranslatable noise on a screen.
final class ErrorMessageResolver {
  const ErrorMessageResolver(this.strings);

  final AppLocalizations strings;

  /// The message for [code]; [supportCode] is appended when present.
  String forCode(String? code, {String? supportCode}) {
    final row = code == null ? null : backendErrorCodeFor(code);
    final message = row == null
        ? strings.error_unknownCode
        : (strings.localeName.startsWith('ar') ? row.ar : row.en);
    return _withSupport(message, supportCode);
  }

  /// The message for a failure the repository already classified.
  ///
  /// Transport failures get the app's own copy (the server never saw the
  /// request); business failures show the server's message for their code,
  /// because that text is the contract's.
  ///
  /// Pass `includeSupportCode: false` when the caller shows the support code
  /// itself (the full-screen failure), so it is not written twice.
  String forFailure(AppFailure failure, {bool includeSupportCode = true}) {
    final support = includeSupportCode ? failure.correlationId : null;
    return switch (failure) {
      NetworkFailure() => _withSupport(strings.error_network, support),
      TimeoutFailure() => _withSupport(strings.error_timeout, support),
      UnauthorizedFailure() => _withSupport(strings.error_unauthorized, support),
      RateLimitedFailure() => _withSupport(strings.error_rateLimited, support),
      ForbiddenFailure() => _withSupport(strings.common_forbidden, support),
      BusinessFailure(:final businessCode) => forCode(businessCode, supportCode: support),
      ValidationFailure() ||
      NotFoundFailure() ||
      ConflictFailure() ||
      ServerFailure() ||
      UnknownFailure() => _withSupport(strings.error_unexpected, support),
    };
  }

  String _withSupport(String message, String? supportCode) =>
      supportCode == null ? message : '$message\n${strings.error_supportCode(supportCode)}';
}
