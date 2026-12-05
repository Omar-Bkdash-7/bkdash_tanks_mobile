import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  group('token claims', () {
    test('the four claims the app reads are read', () {
      final read = TokenClaims.fromAccessToken(jwt(claims()));

      expect(read.userId, 'user-1');
      expect(read.role, Role.staff);
      expect(read.permissions, {Permission.salesRead});
      expect(read.sid, 'sid-1');
      expect(read.toJson(), claims());
    });

    test('a permission this build does not know is dropped, not fatal', () {
      // The server ships a permission before the app is updated; a session
      // that refused to open on it would strand every user of that build.
      final parsed = TokenClaims.fromAccessToken(
        jwt(claims(permissions: ['sales:read', 'reports:future'])),
      );

      expect(parsed.permissions, {Permission.salesRead});
    });

    test('a token that is not three parts is refused', () {
      expect(() => TokenClaims.fromAccessToken('not-a-jwt'), throwsA(isA<FormatException>()));
    });

    test('a payload that is not base64url JSON is refused', () {
      expect(() => TokenClaims.fromAccessToken('a.%%%.c'), throwsA(isA<FormatException>()));
    });

    test('a token with no sid is refused: a session has one to revoke', () {
      final withoutSid = {...claims()}..remove('sid');

      expect(() => TokenClaims.fromAccessToken(jwt(withoutSid)), throwsA(isA<FormatException>()));
    });

    test('an unknown role is refused, case-insensitively parsed otherwise', () {
      expect(
        () => TokenClaims.fromAccessToken(jwt(claims(role: 'GOD'))),
        throwsA(isA<ArgumentError>()),
      );
      expect(TokenClaims.fromAccessToken(jwt(claims(role: 'staff'))).role, Role.staff);
    });
  });

  group('token pair', () {
    final issuedAt = DateTime.utc(2026, 12, 3, 9);

    test('the lifetime becomes an absolute expiry', () {
      final pair = TokenPair.fromResponse(
        accessToken: 'a',
        refreshToken: 'r',
        tokenType: 'Bearer',
        expiresInSeconds: 900,
        issuedAt: issuedAt,
      );

      expect(pair.accessExpiresAt, DateTime.utc(2026, 12, 3, 9, 15));
      expect(pair.toJson(), {
        'accessToken': 'a',
        'refreshToken': 'r',
        'accessExpiresAt': '2026-12-03T09:15:00.000Z',
      });
    });

    test('anything but Bearer is refused instead of sent as a header', () {
      expect(
        () => TokenPair.fromResponse(
          accessToken: 'a',
          refreshToken: 'r',
          tokenType: 'Basic',
          expiresInSeconds: 900,
          issuedAt: issuedAt,
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test('a lifetime of zero is refused: it would refresh on every request', () {
      expect(
        () => TokenPair.fromResponse(
          accessToken: 'a',
          refreshToken: 'r',
          tokenType: 'Bearer',
          expiresInSeconds: 0,
          issuedAt: issuedAt,
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test('the stored pair round-trips', () {
      final pair = TokenPair.fromResponse(
        accessToken: 'a',
        refreshToken: 'r',
        tokenType: 'Bearer',
        expiresInSeconds: 900,
        issuedAt: issuedAt,
      );

      final read = TokenPair.fromJson(pair.toJson());

      expect(read.accessToken, 'a');
      expect(read.refreshToken, 'r');
      expect(read.accessExpiresAt, pair.accessExpiresAt);
    });

    test('the window is inclusive of its edge: exp − 60 s is inside it', () {
      final pair = TokenPair.fromResponse(
        accessToken: 'a',
        refreshToken: 'r',
        tokenType: 'Bearer',
        expiresInSeconds: 900,
        issuedAt: issuedAt,
      );

      expect(
        pair.expiresWithin(const Duration(minutes: 1), DateTime.utc(2026, 12, 3, 9, 14)),
        isTrue,
      );
      expect(
        pair.expiresWithin(const Duration(minutes: 1), DateTime.utc(2026, 12, 3, 9, 13, 59)),
        isFalse,
      );
    });
  });
}
