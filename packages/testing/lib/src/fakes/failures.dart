import 'package:bkdash_core/bkdash_core.dart';

/// One failure of every kind, so a screen test can walk the whole taxonomy
/// instead of picking two cases and hoping the rest render.
const List<AppFailure> sampleFailures = [
  NetworkFailure(),
  TimeoutFailure(),
  UnauthorizedFailure(),
  ForbiddenFailure(permission: Permission.salesVoid),
  NotFoundFailure(),
  ConflictFailure(ConflictReason.versionConflict),
  ConflictFailure(ConflictReason.inProgress),
  ValidationFailure({
    'quantity': ['must be greater than 0'],
    'unitPrice': ['too many decimals'],
  }),
  BusinessFailure('insufficient_stock'),
  RateLimitedFailure(retryAfter: Duration(seconds: 30)),
  ServerFailure(),
  UnknownFailure(cause: 'unexpected state'),
];

/// A failure carrying a support code, for the "show the code to the user" path.
const List<AppFailure> sampleFailuresWithSupport = [
  NetworkFailure(correlationId: 'support-network'),
  BusinessFailure('body_validation', correlationId: 'support-validation'),
  ServerFailure(correlationId: 'support-server'),
];

/// The backend's error envelope, as `ErrorEnvelope` in the contract: every
/// refusal is `{code, message, correlationId}`.
///
/// A test that hands this to a repository proves the app reads the contract's
/// shape, including the support code, instead of inventing `error`/`detail`.
Map<String, Object?> errorEnvelope({
  required String code,
  String message = 'Refused',
  String correlationId = 'test-correlation-id',
  int status = 422,
  Map<String, Object?>? details,
}) => {
  'status': status,
  'code': code,
  'message': message,
  'correlationId': correlationId,
  'details': ?details,
};
