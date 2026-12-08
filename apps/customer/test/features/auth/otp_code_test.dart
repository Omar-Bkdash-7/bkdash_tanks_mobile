import 'package:bkdash_customer/features/auth/domain/otp_code.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the code length follows the contract 4-10', () {
    expect(OtpCodeRules.isSubmittable('123'), isFalse);
    expect(OtpCodeRules.isSubmittable('1234'), isTrue);
    expect(OtpCodeRules.isSubmittable('1234567890'), isTrue);
    expect(OtpCodeRules.isSubmittable('12345678901'), isFalse);
    expect(OtpCodeRules.isSubmittable(''), isFalse);
  });

  test('only ASCII digits pass, even if the formatter was bypassed', () {
    expect(OtpCodeRules.isSubmittable('12 345'), isFalse);
    expect(OtpCodeRules.isSubmittable('12345a'), isFalse);
    expect(OtpCodeRules.isSubmittable('١٢٣٤٥٦'), isFalse);
  });
}
