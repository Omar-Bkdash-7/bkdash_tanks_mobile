import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_customer/features/account/data/me_repository.dart';
import 'package:bkdash_customer/features/account/domain/account_profile.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_me_backend.dart';

/// Reads the mapping through the repository, the only layer allowed to know
/// the generated DTO: a domain entity that imported it would let a contract
/// change leak into the gate.
Future<AccountProfile> profileOf(Map<String, Object?> json) async {
  final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
    ..httpClientAdapter = MockDioAdapter.json(json);
  addTearDown(dio.close);
  return MeRepository(MeClient(dio)).load();
}

void main() {
  test('a missing customer is not provisioned', () async {
    final profile = await profileOf(meJson(status: null));

    expect(profile.gate, CustomerGate.notProvisioned);
    expect(profile.isProvisioned, isFalse);
    expect(profile.customerId, isNull);
    expect(profile.wireStatus, isNull);
    expect(profile.userId, meTestUserId);
  });

  test('PENDING provisioning is not provisioned even with a customer body', () async {
    final profile = await profileOf(meJson(status: 'ACTIVE', provisioning: 'PENDING'));

    expect(profile.gate, CustomerGate.notProvisioned);
  });

  test('each known customer status maps to its gate', () async {
    expect((await profileOf(meJson(status: 'ACTIVE'))).gate, CustomerGate.active);
    expect(
      (await profileOf(meJson(status: 'PENDING_APPROVAL'))).gate,
      CustomerGate.pendingApproval,
    );
    expect((await profileOf(meJson(status: 'BLOCKED'))).gate, CustomerGate.blocked);
    expect((await profileOf(meJson(status: 'MERGED'))).gate, CustomerGate.blocked);
  });

  test('an older gateway without the provisioning field still reads the customer', () async {
    final Map<String, Object?> json = meJson(status: 'ACTIVE')..remove('provisioning');

    final profile = await profileOf(json);
    expect(profile.gate, CustomerGate.active);
    expect(profile.customerId, meTestCustomerId);
    expect(profile.wireStatus, 'ACTIVE');
  });

  test('an unknown status fails closed to blocked', () async {
    expect(
      (await profileOf(meJson(status: 'FROZEN_BY_A_NEWER_GATEWAY'))).gate,
      CustomerGate.blocked,
    );
  });

  test('the active profile carries the read-only customer identifiers', () async {
    final profile = await profileOf(
      meJson(
        status: 'ACTIVE',
        contactName: 'Rana',
        phone: '+963 11 123 4567',
        email: 'rana@example.com',
        address: 'Factory road',
        city: 'Damascus',
      ),
    );

    final details = profile.customer!;
    expect(details.code, 'C-0001');
    expect(details.name, 'Contract Customer');
    expect(details.contactName, 'Rana');
    expect(details.phone, '+963 11 123 4567');
    expect(details.email, 'rana@example.com');
    expect(details.address, 'Factory road');
    expect(details.city, 'Damascus');
    expect(details.hasContact, isTrue);
    expect(details.hasLocation, isTrue);
  });

  test('blank profile fields are absent, not empty rows', () async {
    final profile = await profileOf(
      meJson(status: 'ACTIVE', contactName: '  ', phone: '', email: ' ', address: '', city: ''),
    );

    final details = profile.customer!;
    expect(details.contactName, isNull);
    expect(details.phone, isNull);
    expect(details.email, isNull);
    expect(details.address, isNull);
    expect(details.city, isNull);
    expect(details.hasContact, isFalse);
    expect(details.hasLocation, isFalse);
  });

  test('a customer detail never prints the phone, e-mail or address', () async {
    final profile = await profileOf(
      meJson(
        status: 'ACTIVE',
        contactName: 'Rana',
        phone: '+963111234567',
        email: 'rana@example.com',
        address: 'Factory road',
        city: 'Damascus',
      ),
    );

    final text = '${profile.customer}';
    expect(text, contains('C-0001'));
    expect(text, isNot(contains('+963111234567')));
    expect(text, isNot(contains('rana@example.com')));
    expect(text, isNot(contains('Factory road')));
    expect(text, isNot(contains('Damascus')));
  });
}
