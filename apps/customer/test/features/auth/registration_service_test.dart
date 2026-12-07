import 'dart:convert';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_customer/features/auth/application/registration_service.dart';
import 'package:bkdash_customer/features/auth/domain/registration.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';

void main() {
  const RegistrationDraft draft = RegistrationDraft(
    email: 'new@example.com',
    fullName: 'New Customer',
    phone: '+963999123456',
    locale: RegistrationLocale.ar,
  );

  RegistrationService serviceWith(DioResponder responder) {
    final module = authModuleFor(responder: responder);
    addTearDown(module.dispose);
    return RegistrationService(module.repository);
  }

  test('a registration sends the contract body and returns the new id', () async {
    RequestOptions? captured;
    final service = serviceWith((request) {
      captured = request;
      return jsonResponse(<String, Object?>{'userId': 'user-1'}, statusCode: 201);
    });

    final result = await service.register(draft);

    expect(result, isA<RegistrationAccepted>().having((r) => r.userId, 'userId', 'user-1'));
    expect(captured!.method, 'POST');
    expect(captured!.path, '/v1/auth/register');
    expect(jsonDecode(captured!.data! as String), <String, Object?>{
      'email': 'new@example.com',
      'phone': '+963999123456',
      'fullName': 'New Customer',
      'locale': 'ar',
    });
  });

  test('a body_validation answer keeps the issues by contract path', () async {
    final service = serviceWith((request) {
      return jsonResponse(<String, Object?>{
        'code': 'body_validation',
        'message': 'Validation failed',
        'details': <String, Object?>{
          'issues': <Object?>[
            <String, Object?>{
              'path': 'email',
              'code': 'invalid_string',
              'message': 'Invalid email address',
            },
            <String, Object?>{
              'path': 'fullName',
              'code': 'too_small',
              'message': 'Too small: expected string to have >=1 characters',
            },
          ],
        },
      }, statusCode: 400);
    });

    final result = await service.register(draft);

    expect(result, isA<RegistrationFieldsRejected>());
    final rejected = result as RegistrationFieldsRejected;
    expect(rejected.issues.keys, containsAll(<String>['email', 'fullName']));
    expect(rejected.failure.fieldErrors['email'], contains('Invalid email address'));
  });

  test('a duplicate email is a field result, not a generic failure', () async {
    final service = serviceWith((request) {
      return jsonResponse(<String, Object?>{
        'code': 'duplicate_email',
        'message': 'Email already registered',
      }, statusCode: 409);
    });

    final result = await service.register(draft);

    expect(result, isA<RegistrationDuplicate>());
    final duplicate = result as RegistrationDuplicate;
    expect(duplicate.field, RegistrationField.email);
    expect(duplicate.failure.businessCode, 'duplicate_email');
  });

  test('a duplicate phone is the phone field', () async {
    final service = serviceWith((request) {
      return jsonResponse(<String, Object?>{
        'code': 'duplicate_phone',
        'message': 'Phone already registered',
      }, statusCode: 409);
    });

    final result = await service.register(draft);

    expect(result, isA<RegistrationDuplicate>());
    expect((result as RegistrationDuplicate).field, RegistrationField.phone);
  });

  test('a spent registration budget keeps its RateLimitedFailure', () async {
    final service = serviceWith((request) {
      return jsonResponse(
        <String, Object?>{'code': 'rate_limited', 'message': 'Too many registration attempts'},
        statusCode: 429,
        headers: <String, List<String>>{
          'retry-after': <String>['30'],
        },
      );
    });

    final result = await service.register(draft);

    expect(result, isA<RegistrationFailed>());
    final failure = (result as RegistrationFailed).failure;
    expect(failure, isA<RateLimitedFailure>());
    expect((failure as RateLimitedFailure).retryAfter, const Duration(seconds: 30));
  });

  test('an offline attempt stays a transport failure', () async {
    final service = serviceWith((request) {
      throw DioException.connectionError(requestOptions: request, reason: 'offline');
    });

    final result = await service.register(draft);

    expect(result, isA<RegistrationFailed>());
    expect((result as RegistrationFailed).failure, isA<NetworkFailure>());
  });

  test('a business code the form does not know stays a banner failure', () async {
    final service = serviceWith((request) {
      return jsonResponse(<String, Object?>{
        'code': 'registration_closed',
        'message': 'Registration is closed',
      }, statusCode: 409);
    });

    final result = await service.register(draft);

    expect(result, isA<RegistrationFailed>());
    expect((result as RegistrationFailed).failure, isA<BusinessFailure>());
  });
}
