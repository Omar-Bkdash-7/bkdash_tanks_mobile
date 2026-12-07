import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_customer/features/account/domain/account_profile.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_me_backend.dart';

AccountProfile profileOf(Map<String, Object?> json) {
  return AccountProfile.fromResponse(MeControllerMeResponse.fromJson(json));
}

void main() {
  test('a missing customer is not provisioned', () {
    final profile = profileOf(meJson(status: null));

    expect(profile.gate, CustomerGate.notProvisioned);
    expect(profile.isProvisioned, isFalse);
    expect(profile.customerId, isNull);
    expect(profile.wireStatus, isNull);
    expect(profile.userId, meTestUserId);
  });

  test('PENDING provisioning is not provisioned even with a customer body', () {
    final profile = profileOf(meJson(status: 'ACTIVE', provisioning: 'PENDING'));

    expect(profile.gate, CustomerGate.notProvisioned);
  });

  test('each known customer status maps to its gate', () {
    expect(profileOf(meJson(status: 'ACTIVE')).gate, CustomerGate.active);
    expect(profileOf(meJson(status: 'PENDING_APPROVAL')).gate, CustomerGate.pendingApproval);
    expect(profileOf(meJson(status: 'BLOCKED')).gate, CustomerGate.blocked);
    expect(profileOf(meJson(status: 'MERGED')).gate, CustomerGate.blocked);
  });

  test('an older gateway without the provisioning field still reads the customer', () {
    final Map<String, Object?> json = meJson(status: 'ACTIVE')..remove('provisioning');

    final profile = profileOf(json);
    expect(profile.gate, CustomerGate.active);
    expect(profile.customerId, meTestCustomerId);
    expect(profile.wireStatus, 'ACTIVE');
  });

  test('an unknown status fails closed to blocked', () {
    expect(profileOf(meJson(status: 'FROZEN_BY_A_NEWER_GATEWAY')).gate, CustomerGate.blocked);
  });
}
