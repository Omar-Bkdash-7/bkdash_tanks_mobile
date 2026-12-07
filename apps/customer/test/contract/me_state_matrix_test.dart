import 'package:flutter_test/flutter_test.dart';

import 'contract_runner.dart';
import 'contract_support.dart';

/// C0.2's scripted state-matrix test, kept in the repository as a contract
/// test.
///
/// It runs only when the staging inputs are present; a normal `flutter test`
/// reports it as skipped. See `contract_support.dart` for the environment:
///
/// ```bash
/// CONTRACT_BASE_URL=https://api.staging.example \
/// CONTRACT_MAILBOX_URL=https://mail.staging.example \
/// CONTRACT_STAFF_EMAIL=sales@example.com \
/// CONTRACT_EVIDENCE_OUT=build/contract/c0.2.json \
/// flutter test test/contract
/// ```
void main() {
  final ContractEnvironment environment = ContractEnvironment.fromPlatform();

  test(
    'C0.2: register, provision and record the /me matrix in every state',
    () async {
      final ContractEvidence evidence = await runCustomerStateMatrix(environment);
      expect(evidence.observations, isNotEmpty);
      expect(
        evidence.observations.any((o) => o.step == 'ACTIVE create order'),
        isTrue,
        reason: 'the run must reach the ACTIVE row, not stop at provisioning',
      );
    },
    timeout: const Timeout(Duration(minutes: 10)),
    skip: environment.skipReason,
  );
}
