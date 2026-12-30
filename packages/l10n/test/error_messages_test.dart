import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_l10n/src/l10n/app_localizations_ar.dart';
import 'package:bkdash_l10n/src/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final ar = ErrorMessageResolver(AppLocalizationsAr());
  final en = ErrorMessageResolver(AppLocalizationsEn());

  test('every catalogue code has Arabic and English text', () {
    expect(backendErrorCodes, hasLength(154));
    final missing = [
      for (final entry in backendErrorCodes.entries)
        if (entry.value.ar.trim().isEmpty || entry.value.en.trim().isEmpty) entry.key,
    ];

    expect(missing, isEmpty, reason: 'codes without a translation: $missing');
  });

  test('image_required is translated in both app languages', () {
    expect(ar.forCode('image_required'), 'يحتاج الصنف إلى صورة قبل حفظه');
    expect(en.forCode('image_required'), 'An item needs an image before it can be saved');
  });

  test('a known code shows the server message in the app language', () {
    final code = backendErrorCodes.keys.first;

    expect(ar.forCode(code), backendErrorCodeFor(code)!.ar);
    expect(en.forCode(code), backendErrorCodeFor(code)!.en);
    expect(ar.forCode(code), isNot(en.forCode(code)));
  });

  test('an unknown code falls back to a generic sentence, never the raw code', () {
    final message = ar.forCode('a_code_from_a_newer_server');

    expect(message, ar.forCode('a_code_from_a_newer_server'));
    expect(message, AppLocalizationsAr().error_unknownCode);
    expect(message, isNot(contains('a_code_from_a_newer_server')));
    expect(ar.forCode(null), AppLocalizationsAr().error_unknownCode);
  });

  test('the support code is appended when the server sent one', () {
    expect(ar.forCode('body_validation', supportCode: '8f14e45f'), contains('8f14e45f'));
    expect(ar.forCode('body_validation', supportCode: '8f14e45f'), contains('رمز المتابعة'));
    expect(
      en.forCode('body_validation', supportCode: '8f14e45f'),
      contains('Support code: 8f14e45f'),
    );
    expect(ar.forCode('body_validation'), isNot(contains('رمز المتابعة')));
  });

  group('failures map to copy the app owns', () {
    test('transport failures', () {
      expect(ar.forFailure(const NetworkFailure()), AppLocalizationsAr().error_network);
      expect(ar.forFailure(const TimeoutFailure()), AppLocalizationsAr().error_timeout);
      expect(ar.forFailure(const UnauthorizedFailure()), AppLocalizationsAr().error_unauthorized);
      expect(
        ar.forFailure(const RateLimitedFailure(retryAfter: Duration(seconds: 30))),
        AppLocalizationsAr().error_rateLimited,
      );
      expect(ar.forFailure(const ForbiddenFailure()), AppLocalizationsAr().common_forbidden);
    });

    test('a business failure shows the catalogue text for its code', () {
      expect(
        ar.forFailure(const BusinessFailure('body_validation', correlationId: 'c-1')),
        contains(backendErrorCodeFor('body_validation')!.ar),
      );
      expect(
        ar.forFailure(const BusinessFailure('body_validation', correlationId: 'c-1')),
        contains('c-1'),
      );
    });

    test('anything the app could not classify gets the generic sentence', () {
      for (final failure in <AppFailure>[
        const ServerFailure(),
        const UnknownFailure(),
        const NotFoundFailure(),
        const ConflictFailure(ConflictReason.inProgress),
        const ValidationFailure({}),
      ]) {
        expect(ar.forFailure(failure), AppLocalizationsAr().error_unexpected, reason: failure.code);
      }
    });
  });
}
