import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:dio/dio.dart';

import '../session/token_claims.dart';
import '../session/token_pair.dart';

/// The `/v1/auth` endpoints, in the app's own types.
///
/// It is the only place that knows the auth URLs: the session state machine
/// takes a `RefreshTokens` callback, and a screen calls [register],
/// [requestOtp], [verifyOtp] or [me] instead of building a request.
///
/// Every auth route is exempt from `Idempotency-Key` (the gateway's
/// `idempotency-policy.ts`): the answers carry single-use credentials, so a
/// replay would hand back a token that has already been rotated. The requests
/// also skip the session's `Authorization` header — refresh and OTP
/// authenticate with the body they send — except [me], which is the one auth
/// call that is about the current session.
final class AuthRepository {
  AuthRepository(this._api, this._clock);

  final BkdashApi _api;
  final Clock _clock;

  /// `POST /v1/auth/register` — self-registration, always a CUSTOMER.
  ///
  /// [locale] is the contract's `ar`/`en`; the server validates it. The answer
  /// is the new user id; the account is activated by the first OTP verification.
  Future<String> register({
    required String email,
    required String phone,
    required String fullName,
    String? locale,
  }) async {
    final response = await _api.auth.authControllerRegister(
      body: AuthControllerRegisterRequest(
        email: email,
        phone: phone,
        fullName: fullName,
        locale: locale == null ? null : AuthControllerRegisterRequestLocale.fromJson(locale),
      ),
      options: _exempt,
    );
    return response.userId;
  }

  /// `POST /v1/auth/otp/request` — always answers the same neutral `{ ok: true }`.
  ///
  /// The response is deliberately ignored: the UI starts the persisted cooldown
  /// from `GET /v1/config`, and the answer must not reveal whether the address
  /// has an account.
  Future<void> requestOtp(String email) async {
    await _api.auth.authControllerRequestOtp(
      body: AuthControllerRequestOtpRequest(email: email),
      options: _exempt,
    );
  }

  /// `POST /v1/auth/otp/verify` — claims the code and opens the session.
  Future<TokenPair> verifyOtp({required String email, required String code}) async {
    final response = await _api.auth.authControllerVerifyOtp(
      body: AuthControllerVerifyOtpRequest(email: email, code: code),
      options: _exempt,
    );
    return _pair(response);
  }

  /// `POST /v1/auth/refresh` — rotates the family and returns the new pair.
  ///
  /// The session controller calls this through its single-flight seam; a caller
  /// that refreshes directly bypasses that guarantee and should not.
  Future<TokenPair> refresh(String refreshToken) async {
    final response = await _api.auth.authControllerRefresh(
      body: AuthControllerRefreshRequest(refreshToken: refreshToken),
      options: _exempt,
    );
    return _pair(response);
  }

  /// `POST /v1/auth/logout` — revokes the family; idempotent and constant.
  Future<void> logout(String refreshToken) async {
    await _api.auth.authControllerLogout(
      body: AuthControllerLogoutRequest(refreshToken: refreshToken),
      options: _exempt,
    );
  }

  /// `POST /v1/devices` — registers this device's FCM token for the session.
  ///
  /// The owner is the access token subject. Registering the same token again
  /// refreshes its locale and turns push back on. The idempotency key makes a
  /// retry after a timeout replay the first answer instead of creating a
  /// second row.
  Future<String> registerDevice({
    required String token,
    required RegisterDeviceBodyPlatform platform,
    String? locale,
  }) async {
    final String key = Idempotency.newKey();
    final response = await _api.devices.devicesControllerRegister(
      body: RegisterDeviceBody(
        token: token,
        platform: platform,
        locale: locale == null ? null : RegisterDeviceBodyLocale.fromJson(locale),
      ),
      idempotencyKey: key,
      options: Options(extra: <String, Object?>{Idempotency.extraKey: key}),
    );
    return response.device.id;
  }

  /// `DELETE /v1/devices/{id}` — removes one device the session owns.
  ///
  /// It is the opt-out/logout path; removing an already-removed or foreign id
  /// answers `removed: false` and is not an error.
  Future<void> removeDevice(String deviceId) async {
    final String key = Idempotency.newKey();
    await _api.devices.devicesControllerRemove(
      id: deviceId,
      idempotencyKey: key,
      options: Options(extra: <String, Object?>{Idempotency.extraKey: key}),
    );
  }

  /// `GET /v1/auth/me` — the claims the gateway verified locally.
  ///
  /// It uses the same parser as the access token, so a role or a permission the
  /// server adds before the app knows it is handled the same way in both places.
  Future<TokenClaims> me() async {
    final response = await _api.auth.authControllerMe();
    return TokenClaims.fromJson(<String, Object?>{
      'sub': response.sub,
      'role': response.role.toJson(),
      'permissions': response.permissions,
      'sid': response.sid,
    });
  }

  TokenPair _pair(AuthControllerVerifyOtpResponse response) => TokenPair.fromResponse(
    accessToken: response.accessToken,
    refreshToken: response.refreshToken,
    tokenType: response.tokenType.toJson(),
    expiresInSeconds: response.expiresInSeconds,
    issuedAt: _clock.now(),
  );

  /// The two opt-outs of an auth request: no session header, no idempotency key.
  static final Options _exempt = Options(
    extra: <String, Object?>{AuthHeaderInterceptor.skipKey: true, Idempotency.skipKey: true},
  );
}
