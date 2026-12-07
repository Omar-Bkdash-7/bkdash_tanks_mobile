import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/registration.dart';

/// What one `POST /auth/register` attempt produced, in the form's vocabulary.
///
/// The service classifies the failure once, so the screen only decides how to
/// present each case; it never branches on a status code or a raw error body.
sealed class RegistrationResult {
  const RegistrationResult();
}

/// The account was created; the next step is the OTP screen (C1.3).
final class RegistrationAccepted extends RegistrationResult {
  const RegistrationAccepted(this.userId);

  final String userId;
}

/// The server refused one or more fields (`400 body_validation`).
///
/// [issues] keeps the contract's paths (`email`, `fullName`, `phone`); the
/// screen maps them with [RegistrationField.fromPath]. [failure] is kept so a
/// path the form does not own can still surface its support code.
final class RegistrationFieldsRejected extends RegistrationResult {
  const RegistrationFieldsRejected({required this.issues, required this.failure});

  final Map<String, List<String>> issues;
  final ValidationFailure failure;
}

/// The email or phone already belongs to an account (`409`).
///
/// The gateway uses the two typed codes rather than a generic conflict, so the
/// form can put the message on the right field and offer sign-in.
final class RegistrationDuplicate extends RegistrationResult {
  const RegistrationDuplicate({required this.field, required this.failure});

  final RegistrationField field;
  final BusinessFailure failure;
}

/// Any other refusal: transport, rate limit, server or an untyped business code.
final class RegistrationFailed extends RegistrationResult {
  const RegistrationFailed(this.failure);

  final AppFailure failure;
}

/// The use case behind the registration form.
///
/// It owns the one call and its classification; the screen owns the field
/// values and their messages. A repository failure is a value here, never an
/// exception the widget layer has to catch.
final class RegistrationService {
  const RegistrationService(this._repository);

  final AuthRepository _repository;

  Future<RegistrationResult> register(RegistrationDraft draft) async {
    try {
      final String userId = await _repository.register(
        email: draft.email,
        phone: draft.phone,
        fullName: draft.fullName,
        locale: draft.locale.name,
      );
      return RegistrationAccepted(userId);
    } on ValidationFailure catch (failure) {
      return RegistrationFieldsRejected(issues: failure.fieldErrors, failure: failure);
    } on BusinessFailure catch (failure) {
      return switch (failure.businessCode) {
        'duplicate_email' => RegistrationDuplicate(
          field: RegistrationField.email,
          failure: failure,
        ),
        'duplicate_phone' => RegistrationDuplicate(
          field: RegistrationField.phone,
          failure: failure,
        ),
        _ => RegistrationFailed(failure),
      };
    } on AppFailure catch (failure) {
      return RegistrationFailed(failure);
    }
  }
}

/// The registration use case over the app's one auth stack.
final registrationServiceProvider = Provider<RegistrationService>((ref) {
  return RegistrationService(ref.watch(authModuleProvider).repository);
});
