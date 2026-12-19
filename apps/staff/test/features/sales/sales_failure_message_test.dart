import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_staff/features/sales/presentation/sales_failure_message.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('salesFailureMessage', () {
    late AppLocalizations l10n;

    setUp(() async {
      l10n = await AppLocalizations.delegate.load(const Locale('en'));
    });

    test('shows the server wording when the failure carries one', () {
      expect(
        salesFailureMessage(l10n, const NetworkFailure(message: 'No connection')),
        'No connection',
      );
    });

    test('falls back to the generic error when the failure carries no message', () {
      expect(
        salesFailureMessage(l10n, const ValidationFailure(<String, List<String>>{})),
        l10n.error_unexpected,
      );
    });

    test('falls back to the generic error for a non-failure error', () {
      expect(salesFailureMessage(l10n, StateError('boom')), l10n.error_unexpected);
    });
  });
}
