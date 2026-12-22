import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_l10n/src/l10n/app_localizations_ar.dart';
import 'package:bkdash_l10n/src/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pump.dart';

void main() {
  final ar = AppLocalizationsAr();
  final arStrings = ar;
  final enStrings = AppLocalizationsEn();
  final bodyValidation = backendErrorCodeFor('body_validation')!;

  group('FailurePolicy', () {
    test('every failure has exactly one presentation', () {
      expect(FailurePolicy.of(const ValidationFailure({})), FailurePresentation.inline);

      for (final failure in <AppFailure>[
        const ForbiddenFailure(),
        const BusinessFailure('sales_credit_exceeded'),
        const RateLimitedFailure(retryAfter: Duration(seconds: 30)),
        const ConflictFailure(ConflictReason.versionConflict),
      ]) {
        expect(
          FailurePolicy.of(failure),
          FailurePresentation.banner,
          reason: '$failure must not take the whole screen for a refusal',
        );
      }
      for (final failure in <AppFailure>[
        const NetworkFailure(),
        const TimeoutFailure(),
        const UnauthorizedFailure(),
        const NotFoundFailure(),
        const ServerFailure(),
        const UnknownFailure(),
      ]) {
        expect(
          FailurePolicy.of(failure),
          FailurePresentation.fullScreen,
          reason: '$failure leaves nothing to show, so it takes the content area',
        );
      }
    });

    test('only a validation failure carries field errors', () {
      final fields = FailurePolicy.fieldErrors(
        const ValidationFailure({
          'customerName': ['required'],
        }),
      );

      expect(fields, isNotNull);
      expect(fields!['customerName'], 'required');
      expect(FailurePolicy.fieldErrors(const BusinessFailure('sales_credit_exceeded')), isNull);
    });
  });

  group('BkdFailureView', () {
    testWidgets('the full-screen failure shows the message once, with its code', (tester) async {
      var retried = 0;
      await pumpBkd(
        tester,
        BkdFailureView(
          failure: const TimeoutFailure(correlationId: 'c-42'),
          onRetry: () => retried++,
        ),
      );

      expect(find.text(arStrings.error_timeout), findsOneWidget);
      expect(find.text(arStrings.error_supportCode('c-42')), findsOneWidget);
      expect(
        find.textContaining('c-42'),
        findsOneWidget,
        reason: 'the code is written once, under the message',
      );

      await tester.tap(find.text(arStrings.common_actionRetry));
      await tester.pump();
      expect(retried, 1);
    });

    testWidgets('the English build reads English, not the Arabic copy', (tester) async {
      await pumpBkd(
        tester,
        BkdFailureView(failure: const ServerFailure(correlationId: 'c-7')),
        locale: en,
      );

      expect(find.text(enStrings.error_unexpected), findsOneWidget);
      expect(find.text(enStrings.error_unexpected), isNot(arStrings.error_unexpected));
      expect(find.text(enStrings.error_supportCode('c-7')), findsOneWidget);
    });

    testWidgets('without a retry the screen offers no button', (tester) async {
      await pumpBkd(tester, BkdFailureView(failure: const NotFoundFailure()));

      expect(find.text(arStrings.common_actionRetry), findsNothing);
    });

    testWidgets('a network failure maps to the offline state', (tester) async {
      await pumpBkd(
        tester,
        BkdFailureView(
          failure: const NetworkFailure(correlationId: 'c-42'),
          onRetry: () {},
        ),
      );

      expect(find.byType(BkdOfflineState), findsOneWidget);
      expect(find.text(arStrings.common_offline), findsOneWidget);
      expect(find.text(arStrings.error_network), findsOneWidget);
      expect(find.textContaining('c-42'), findsNothing);
    });
  });

  group('BkdFailureBanner', () {
    testWidgets('a business refusal shows a localised banner', (tester) async {
      await pumpBkd(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () =>
                BkdFailureBanner.show(context, const BusinessFailure('body_validation')),
            child: const Text('refuse'),
          ),
        ),
      );

      await tester.tap(find.text('refuse'));
      await tester.pump();

      expect(find.text(bodyValidation.ar), findsOneWidget);
    });
  });
}
