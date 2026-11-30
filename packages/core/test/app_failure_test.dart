import 'package:bkdash_core/bkdash_core.dart';
import 'package:test/test.dart';

void main() {
  test('every failure carries a stable code for logs and analytics', () {
    expect(const NetworkFailure().code, 'network');
    expect(const TimeoutFailure().code, 'timeout');
    expect(const UnauthorizedFailure().code, 'unauthorized');
    expect(const ForbiddenFailure().code, 'forbidden');
    expect(const NotFoundFailure().code, 'not_found');
    expect(const ConflictFailure(ConflictReason.versionConflict).code, 'conflict_version');
    expect(const ConflictFailure(ConflictReason.inProgress).code, 'conflict_in_progress');
    expect(const ValidationFailure({}).code, 'validation');
    expect(const BusinessFailure('ORDER_LOCKED').code, 'business:ORDER_LOCKED');
    expect(const RateLimitedFailure(retryAfter: Duration(seconds: 30)).code, 'rate_limited');
    expect(const ServerFailure().code, 'server');
    expect(const UnknownFailure().code, 'unknown');
  });

  test('the support code and the message survive in toString', () {
    const failure = ServerFailure(correlationId: 'abc-123', message: 'boom');

    expect(failure.toString(), 'server: boom [abc-123]');
    expect(const NetworkFailure().toString(), 'network');
  });

  test('a forbidden failure names the permission the route required', () {
    const failure = ForbiddenFailure(permission: Permission.salesVoid, correlationId: 'c1');

    expect(failure.permission, Permission.salesVoid);
    expect(failure.toString(), 'forbidden [c1]');
  });

  test('a validation failure lists the fields it failed on', () {
    const failure = ValidationFailure({
      'quantity': ['must be positive'],
      'unitPrice': ['too many decimals', 'out of range'],
    });

    expect(failure.fieldErrors.keys, ['quantity', 'unitPrice']);
    expect(failure.toString(), contains('quantity, unitPrice'));
    expect(const ValidationFailure({}).toString(), 'validation');
  });

  test('an unknown failure keeps the original error out of the message', () {
    final failure = UnknownFailure(cause: StateError('socket closed'), correlationId: 'x');

    expect(failure.cause, isA<StateError>());
    expect(failure.toString(), 'unknown [x] (Bad state: socket closed)');
  });

  test('a failure is an Exception, so a catch clause can hold it', () {
    final Object failure = const TimeoutFailure();

    expect(failure, isA<Exception>());
    expect(failure, isA<AppFailure>());
  });

  test('the sealed hierarchy is exhaustively switchable', () {
    String describe(AppFailure failure) => switch (failure) {
      NetworkFailure() || TimeoutFailure() => 'retry',
      UnauthorizedFailure() => 'login',
      ForbiddenFailure() => 'permission',
      NotFoundFailure() => 'gone',
      ConflictFailure() => 'reload',
      ValidationFailure() => 'fix fields',
      BusinessFailure() => 'explain',
      RateLimitedFailure() => 'wait',
      ServerFailure() || UnknownFailure() => 'support',
    };

    expect(describe(const NetworkFailure()), 'retry');
    expect(describe(const ConflictFailure(ConflictReason.inProgress)), 'reload');
    expect(describe(const UnknownFailure()), 'support');
  });
}
