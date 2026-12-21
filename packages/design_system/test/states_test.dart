import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pump.dart';

void main() {
  final l10n = l10nAr;

  group('state widgets', () {
    testWidgets('the empty state uses the localised default and its action', (tester) async {
      var tapped = 0;
      await pumpBkd(
        tester,
        BkdEmptyState(actionLabel: 'Add the first item', onAction: () => tapped++),
      );

      expect(find.text(l10n.common_empty), findsOneWidget);
      await tester.tap(find.text('Add the first item'));
      await tester.pump();
      expect(tapped, 1);
    });

    testWidgets('a custom empty state keeps its own copy', (tester) async {
      await pumpBkd(
        tester,
        const BkdEmptyState(title: 'No orders', message: 'Try another filter.'),
      );
      expect(find.text('No orders'), findsOneWidget);
      expect(find.text('Try another filter.'), findsOneWidget);
    });

    testWidgets('the error state shows the message, support code and retry', (tester) async {
      var retried = 0;
      await pumpBkd(
        tester,
        BkdErrorState(
          message: 'The server did not answer.',
          supportCode: '8f14e45f',
          onRetry: () => retried++,
        ),
      );

      expect(find.text(l10n.error_unexpected), findsOneWidget);
      expect(find.text('The server did not answer.'), findsOneWidget);
      expect(find.text(l10n.error_supportCode('8f14e45f')), findsOneWidget);

      await tester.tap(find.text(l10n.common_actionRetry));
      await tester.pump();
      expect(retried, 1);
    });

    testWidgets('offline and forbidden explain the next step', (tester) async {
      await pumpBkd(tester, BkdOfflineState(onRetry: () {}));
      expect(find.text(l10n.common_offline), findsOneWidget);
      expect(find.text(l10n.error_network), findsOneWidget);

      await pumpBkd(tester, const BkdForbiddenState());
      expect(find.text(l10n.common_forbidden), findsOneWidget);
      expect(find.text(l10n.common_askAdmin), findsOneWidget);
    });

    testWidgets('the skeleton animates only when motion is allowed', (tester) async {
      await pumpBkd(tester, const BkdSkeleton());
      // Let the theme's own cross-fade finish so the only remaining callback
      // belongs to the skeleton.
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.binding.transientCallbackCount, greaterThan(0));

      await pumpBkd(tester, const BkdSkeleton(), disableAnimations: true);
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('a skeleton list reserves the final layout', (tester) async {
      await pumpBkd(tester, const BkdSkeletonList(itemCount: 3, itemHeight: 40));
      expect(find.byType(BkdSkeleton), findsNWidgets(3));
      expect(tester.getSize(find.byType(BkdSkeletonList)).height, greaterThan(120));
    });

    testWidgets('a skeleton list clips a short body instead of overflowing', (tester) async {
      // Six 56 px rows need 396 px; the customers list leaves about 340 px on
      // a phone inside the shell. The placeholder must clip, not throw.
      await pumpBkd(tester, const BkdSkeletonList(), size: const Size(420, 240));
      expect(tester.takeException(), isNull);
    });
  });

  group('BkdAsyncView', () {
    testWidgets('data builds the content', (tester) async {
      await pumpBkd(
        tester,
        BkdAsyncView<String>(
          state: const BkdAsyncData('loaded'),
          builder: (context, value) => Text(value),
        ),
      );
      expect(find.text('loaded'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });

    testWidgets('stale data stays visible with a refresh indicator', (tester) async {
      await pumpBkd(
        tester,
        BkdAsyncView<String>(
          state: const BkdAsyncData('cached', stale: true),
          builder: (context, value) => Text(value),
        ),
      );
      expect(find.text('cached'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
    });

    testWidgets('loading uses the provided skeleton or the default list', (tester) async {
      await pumpBkd(
        tester,
        const BkdAsyncView<String>(
          state: BkdAsyncLoading(skeleton: Text('custom skeleton')),
          builder: _never,
        ),
      );
      expect(find.text('custom skeleton'), findsOneWidget);

      await pumpBkd(tester, const BkdAsyncView<String>(state: BkdAsyncLoading(), builder: _never));
      expect(find.byType(BkdSkeletonList), findsOneWidget);
    });

    testWidgets('empty renders the empty state', (tester) async {
      await pumpBkd(tester, const BkdAsyncView<String>(state: BkdAsyncEmpty(), builder: _never));
      expect(find.byType(BkdEmptyState), findsOneWidget);
    });

    testWidgets('a server failure shows its message and support code', (tester) async {
      await pumpBkd(
        tester,
        const BkdAsyncView<String>(
          state: BkdAsyncFailure(
            ServerFailure(message: 'No route to the server', correlationId: 'c-42'),
          ),
          builder: _never,
        ),
      );

      expect(find.text('No route to the server'), findsOneWidget);
      expect(find.text(l10n.error_supportCode('c-42')), findsOneWidget);
    });

    testWidgets('a network failure maps to the offline state', (tester) async {
      await pumpBkd(
        tester,
        const BkdAsyncView<String>(
          state: BkdAsyncFailure(
            NetworkFailure(message: 'No route to the server', correlationId: 'c-42'),
          ),
          builder: _never,
        ),
      );

      expect(find.byType(BkdOfflineState), findsOneWidget);
      expect(find.text(l10n.common_offline), findsOneWidget);
      expect(find.text(l10n.error_network), findsOneWidget);
      expect(find.text('No route to the server'), findsNothing);
    });

    testWidgets('offline and forbidden use their dedicated layouts', (tester) async {
      await pumpBkd(tester, const BkdAsyncView<String>(state: BkdAsyncOffline(), builder: _never));
      expect(find.byType(BkdOfflineState), findsOneWidget);

      await pumpBkd(
        tester,
        const BkdAsyncView<String>(state: BkdAsyncForbidden(), builder: _never),
      );
      expect(find.byType(BkdForbiddenState), findsOneWidget);
    });
  });
}

Widget _never(BuildContext context, String value) => const SizedBox.shrink();
