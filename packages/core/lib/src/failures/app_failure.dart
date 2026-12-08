import '../permissions/permission.dart';

/// Why an operation failed, in the vocabulary the UI renders.
///
/// Everything that crosses a repository boundary throws one of these, so a
/// screen never has to know whether Dio, Drift or a business rule produced the
/// error: `AsyncValue.error` carries an [AppFailure] and one widget renders it.
///
/// Every failure may carry the server's `correlationId` — the "support code"
/// the user reads back to support. It is never a stack trace and never PII.
sealed class AppFailure implements Exception {
  const AppFailure({this.correlationId, this.message});

  /// The server's support code for this exact request, when it sent one.
  final String? correlationId;

  /// A message safe to show or log; the server's own wording when it has one.
  final String? message;

  /// A stable identifier for logs, analytics and tests.
  String get code;

  @override
  String toString() {
    final buffer = StringBuffer(code);
    if (message != null) buffer.write(': $message');
    if (correlationId != null) buffer.write(' [$correlationId]');
    return buffer.toString();
  }
}

/// No usable connection, or the request never reached the server.
final class NetworkFailure extends AppFailure {
  const NetworkFailure({super.correlationId, super.message});

  @override
  String get code => 'network';
}

/// The server did not answer in time. Retrying is reasonable.
final class TimeoutFailure extends AppFailure {
  const TimeoutFailure({super.correlationId, super.message});

  @override
  String get code => 'timeout';
}

/// The session is gone: the token expired and could not be refreshed.
///
/// The app reacts by returning to the login screen; it is not a permission
/// problem.
final class UnauthorizedFailure extends AppFailure {
  const UnauthorizedFailure({this.attemptsLeft, super.correlationId, super.message});

  /// The attempts the server says remain after it refused a credential.
  ///
  /// Only some 401s count attempts (the OTP verify does, and sends the number
  /// at the top level of its body); null means the server did not count one.
  final int? attemptsLeft;

  @override
  String get code => 'unauthorized';
}

/// Authenticated, but not allowed — the server said 403.
final class ForbiddenFailure extends AppFailure {
  const ForbiddenFailure({this.permission, super.correlationId, super.message});

  /// The permission the route required, when the server named it, so the staff
  /// app can say "requires sales:void" instead of a generic denial.
  final Permission? permission;

  @override
  String get code => 'forbidden';
}

/// The resource does not exist, or is not visible to this account.
final class NotFoundFailure extends AppFailure {
  const NotFoundFailure({super.correlationId, super.message});

  @override
  String get code => 'not_found';
}

/// The reason a write lost a race.
enum ConflictReason {
  /// Someone else changed the document; reload and re-apply.
  versionConflict,

  /// A saga is still processing this document; do not resubmit.
  inProgress,
}

/// The document changed under us, or an operation is already in flight.
final class ConflictFailure extends AppFailure {
  const ConflictFailure(this.reason, {super.correlationId, super.message});

  final ConflictReason reason;

  @override
  String get code => switch (reason) {
    ConflictReason.versionConflict => 'conflict_version',
    ConflictReason.inProgress => 'conflict_in_progress',
  };
}

/// The request was well-formed but invalid: the server returned field errors.
final class ValidationFailure extends AppFailure {
  const ValidationFailure(this.fieldErrors, {super.correlationId, super.message});

  /// Field name → the messages the server sent for it.
  final Map<String, List<String>> fieldErrors;

  @override
  String get code => 'validation';

  @override
  String toString() {
    final buffer = StringBuffer(super.toString());
    if (fieldErrors.isNotEmpty) buffer.write(' ${fieldErrors.keys.join(', ')}');
    return buffer.toString();
  }
}

/// A rule refused the operation; [businessCode] is the backend's error code,
/// which localisation turns into `ar`/`en` copy (P1.6).
final class BusinessFailure extends AppFailure {
  const BusinessFailure(this.businessCode, {super.correlationId, super.message});

  final String businessCode;

  @override
  String get code => 'business:$businessCode';
}

/// Too many requests; wait [retryAfter] before trying again.
final class RateLimitedFailure extends AppFailure {
  const RateLimitedFailure({
    required this.retryAfter,
    this.businessCode,
    super.correlationId,
    super.message,
  });

  final Duration retryAfter;

  /// The limiting rule when the server named one (`otp_locked` is a lockout,
  /// not a route budget), so a screen can say which one it hit.
  final String? businessCode;

  @override
  String get code => 'rate_limited';
}

/// The server failed (5xx). Retrying later is the only sensible reaction.
final class ServerFailure extends AppFailure {
  const ServerFailure({super.correlationId, super.message});

  @override
  String get code => 'server';
}

/// Anything we could not classify — a bug, a decode error, a cancelled call.
final class UnknownFailure extends AppFailure {
  const UnknownFailure({this.cause, super.correlationId, super.message});

  /// The original error, logged but never shown to the user.
  final Object? cause;

  @override
  String get code => 'unknown';

  @override
  String toString() => cause == null ? super.toString() : '${super.toString()} ($cause)';
}
