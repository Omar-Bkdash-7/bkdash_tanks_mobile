import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('contains the pinned backend error catalogue', () {
    expect(backendErrorCodes, hasLength(150));
    expect(backendErrorCodesContractVersion, '1.0.0');

    final validation = backendErrorCodeFor('body_validation');
    expect(validation, isNotNull);
    expect(validation!.status, 400);
    expect(validation.en, isNotEmpty);
    expect(validation.ar, isNotEmpty);
  });

  test('an unknown code is null, so a newer server cannot crash the app', () {
    expect(backendErrorCodeFor('not_a_code'), isNull);
  });
}
