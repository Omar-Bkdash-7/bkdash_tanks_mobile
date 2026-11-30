import 'package:bkdash_core/bkdash_core.dart';
import 'package:test/test.dart';

class _Recorded {
  _Recorded(this.level, this.message, this.fields, this.error, this.correlationId);

  final LogLevel level;
  final String message;
  final Map<String, Object?>? fields;
  final Object? error;
  final String? correlationId;
}

class _RecordingLogger implements BkdashLogger {
  final List<_Recorded> records = [];

  @override
  void log(
    LogLevel level,
    String message, {
    Map<String, Object?>? fields,
    Object? error,
    StackTrace? stackTrace,
    String? correlationId,
  }) {
    records.add(_Recorded(level, message, fields, error, correlationId));
  }
}

void main() {
  const redactor = LogRedactor();

  group('sensitive keys', () {
    test('recognises the names that hold secrets, whatever their casing', () {
      for (final key in [
        'token',
        'accessToken',
        'refresh_token',
        'Authorization',
        'OTP',
        'otpCode',
        'verification-code',
        'password',
        'api_key',
        'cookie',
        'cvv',
      ]) {
        expect(redactor.isSensitiveKey(key), isTrue, reason: key);
      }
      for (final key in ['amount', 'correlationId', 'businessCode', 'orderNo', 'quantity']) {
        expect(redactor.isSensitiveKey(key), isFalse, reason: key);
      }
    });

    test('drops the whole value of a sensitive key, whatever its type', () {
      final fields = redactor.redactFields({
        'otp': 123456,
        'accessToken': 'abc.def.ghi',
        'customerId': 'c-1',
        'amount': '100.00',
      });

      expect(fields, {
        'otp': LogRedactor.mask,
        'accessToken': LogRedactor.mask,
        'customerId': 'c-1',
        'amount': '100.00',
      });
      expect(redactor.redactFields(null), isNull);
    });

    test('recurses into nested maps and lists', () {
      final fields = redactor.redactFields({
        'request': {
          'headers': {'authorization': 'Bearer abcdefghijklmnop'},
          'phone': '+963 999 123 456',
          'lines': [
            {'sku': 'A-1', 'quantity': 3},
          ],
        },
      });

      final request = fields!['request']! as Map<String, Object?>;
      final headers = request['headers']! as Map<String, Object?>;
      expect(headers['authorization'], LogRedactor.mask);
      expect(request['phone'], '•••456');
      expect((request['lines']! as List<Object?>).single, {'sku': 'A-1', 'quantity': 3});
    });
  });

  group('patterns in free text', () {
    test('masks a bearer token and keeps the scheme readable', () {
      expect(
        redactor.redact('retry with header Authorization: Bearer eyJhbGciOi.payload.sig'),
        'retry with header Authorization: Bearer «redacted»',
      );
    });

    test('masks a JWT that appears without the scheme', () {
      expect(
        redactor.redact(
          'token=eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxMjM0NTY3ODkwIn0.dBjftJeZ4CVPmB92K27uhbUJU1p1r_wW1gFWFOEjXk',
        ),
        'token=«redacted»',
      );
    });

    test('masks an e-mail but keeps the domain', () {
      expect(
        redactor.redact('login for Omar@bkdash.local failed'),
        'login for O***@bkdash.local failed',
      );
    });

    test('masks international and local phone numbers, keeping the last digits', () {
      expect(redactor.redact('call +963 999 123 456'), 'call •••456');
      expect(redactor.redact('call 0999123456'), 'call •••456');
    });

    test('leaves amounts, quantities and ids alone', () {
      const text = 'order O-2026-0001 total 1250.00 for 3 lines, customer c-42';

      expect(redactor.redact(text), text);
    });

    test('returns an empty string unchanged and ignores non-strings', () {
      expect(redactor.redact(''), '');
      expect(redactor.redactValue(42), 42);
      expect(redactor.redactValue(null), isNull);
    });
  });

  group('RedactingLogger', () {
    test('redacts the message, the fields and the error before the sink sees them', () {
      final sink = _RecordingLogger();
      final logger = RedactingLogger(inner: sink);

      logger.log(
        LogLevel.error,
        'login failed for omar@bkdash.local',
        fields: {'otp': '123456', 'attempt': 2},
        error: StateError('token abcdefghijklmnop'),
        correlationId: 'support-1',
      );

      final record = sink.records.single;
      expect(record.level, LogLevel.error);
      expect(record.message, 'login failed for o***@bkdash.local');
      expect(record.fields, {'otp': LogRedactor.mask, 'attempt': 2});
      expect(record.error, 'Bad state: token abcdefghijklmnop');
      expect(record.correlationId, 'support-1');
    });

    test('passes a null error through as null', () {
      final sink = _RecordingLogger();

      RedactingLogger(inner: sink).log(LogLevel.info, 'ok');

      expect(sink.records.single.error, isNull);
      expect(sink.records.single.fields, isNull);
    });
  });

  test('the noop logger accepts anything and records nothing', () {
    const logger = NoopLogger();

    expect(() => logger.log(LogLevel.debug, 'anything', fields: {'token': 'x'}), returnsNormally);
  });

  test('a level threshold drops quieter records', () {
    expect(LogLevel.warning.allows(LogLevel.error), isTrue);
    expect(LogLevel.warning.allows(LogLevel.warning), isTrue);
    expect(LogLevel.warning.allows(LogLevel.info), isFalse);
    expect(LogLevel.debug.allows(LogLevel.debug), isTrue);
    expect(
      [LogLevel.debug, LogLevel.info, LogLevel.warning, LogLevel.error].map((l) => l.severity),
      [10, 20, 30, 40],
    );
  });
}
