// Task 2.7 — semantics coverage for the custom document widgets.
//
// Material supplies a label for its own controls, but the widgets in
// `src/document` and the banner/footer/status pieces around them compose their
// own reading order. These tests read the semantics tree (the same tree
// TalkBack and VoiceOver receive in production) so a later layout change
// cannot silently drop a state word, a live region or a loading name.
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/src/l10n/app_localizations_en.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pump.dart';

final AppLocalizationsEn _en = AppLocalizationsEn();

/// Every semantics node currently in the tree, root first.
List<SemanticsNode> _nodes(WidgetTester tester) {
  final nodes = <SemanticsNode>[];
  void visit(SemanticsNode node) {
    nodes.add(node);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  for (final view in tester.binding.renderViews) {
    final root = view.owner?.semanticsOwner?.rootSemanticsNode;
    if (root != null) visit(root);
  }
  return nodes;
}

/// The first node whose label contains every one of [parts].
SemanticsNode _nodeWith(WidgetTester tester, List<String> parts) {
  return _nodes(tester).firstWhere(
    (node) => parts.every(node.label.contains),
    orElse: () => throw StateError(
      'No semantics node contains $parts. Labels: '
      '${_nodes(tester).map((node) => node.label).toList()}',
    ),
  );
}

final MoneyScale _scale = MoneyScale(
  baseCurrency: 'SYP',
  baseDecimals: 0,
  secondaryCurrency: 'USD',
  secondaryDecimals: 2,
);

List<BkdLineItem> _items() => <BkdLineItem>[
  BkdLineItem(id: 'cement', label: 'Cement 50 kg', unitPrice: UnitPrice.parse('1250', 'SYP')),
  BkdLineItem(id: 'steel', label: 'Steel bars 10 mm', unitPrice: UnitPrice.parse('900', 'SYP')),
];

void main() {
  group('BkdDocumentLineEditor', () {
    testWidgets('the total is one reading unit and an incomplete line is a live error', (
      tester,
    ) async {
      await pumpBkd(
        tester,
        BkdDocumentLineEditor(items: _items(), scale: _scale, currency: 'SYP', onChanged: (_) {}),
        locale: en,
      );

      final emptyTotal = _nodeWith(tester, <String>[_en.document_lineTotal, '—']);
      expect(emptyTotal.label, contains(_en.document_lineTotal));

      // A price without an item makes the line incomplete: the error is
      // announced, not merely painted red.
      await tester.enterText(
        find.descendant(
          of: find.byType(BkdNumericField).last,
          matching: find.byType(TextFormField),
        ),
        '1250',
      );
      await tester.pump();

      expect(find.text(_en.document_lineRequired), findsOneWidget);
      final error = _nodeWith(tester, <String>[_en.document_lineRequired]);
      expect(error.flagsCollection.isLiveRegion, isTrue);

      // Choosing the item completes the line and the merged total names both
      // its label and its value.
      await tester.tap(find.byType(TextFormField).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cement 50 kg'));
      await tester.pumpAndSettle();

      expect(find.text(_en.document_lineRequired), findsNothing);
      final total = _nodeWith(tester, <String>[_en.document_lineTotal, '1,250']);
      expect(total.label, contains(_en.document_lineTotal));
    });

    testWidgets('the item picker heading is a header and no results is a live region', (
      tester,
    ) async {
      await pumpBkd(
        tester,
        BkdDocumentLineEditor(items: _items(), scale: _scale, currency: 'SYP', onChanged: (_) {}),
        locale: en,
      );

      await tester.tap(find.byType(TextFormField).first);
      await tester.pumpAndSettle();

      final heading = _nodeWith(tester, <String>[_en.document_lineChoose]);
      expect(heading.flagsCollection.isHeader, isTrue);

      await tester.enterText(find.byType(TextField).last, 'no-such-item');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();

      final empty = _nodeWith(tester, <String>[_en.document_lineNoResults]);
      expect(empty.flagsCollection.isLiveRegion, isTrue);
    });
  });

  group('BkdPendingSubmissionsTray', () {
    BkdPendingSubmission submission({bool verified = false, String id = 'one'}) {
      return BkdPendingSubmission(
        id: id,
        idempotencyKey: '0123456789abcdef0123456789abcdef',
        title: 'Order INV-2026-000123',
        subtitle: 'Al Noor Trading',
        amountLabel: '1,250.00 SYP',
        createdAt: DateTime.utc(2026, 12, 9, 9, 30),
        verified: verified,
      );
    }

    testWidgets('verified and unverified states are named live regions', (tester) async {
      await pumpBkd(
        tester,
        BkdPendingSubmissionsTray(items: <BkdPendingSubmission>[submission()], onDiscard: (_) {}),
        locale: en,
      );

      final unverified = _nodeWith(tester, <String>[_en.document_pendingUnverified]);
      expect(unverified.flagsCollection.isLiveRegion, isTrue);
      // Title, subtitle and the saved/key footer are each readable units.
      _nodeWith(tester, <String>[submission().title, submission().subtitle!]);
      _nodeWith(tester, <String>[_en.document_pendingCreated, _en.document_pendingKey]);
      _nodeWith(tester, <String>[_en.document_pendingDiscardBlocked]);

      await pumpBkd(
        tester,
        BkdPendingSubmissionsTray(
          items: <BkdPendingSubmission>[submission(verified: true)],
          onDiscard: (_) {},
        ),
        locale: en,
      );

      final verified = _nodeWith(tester, <String>[_en.document_pendingVerified]);
      expect(verified.flagsCollection.isLiveRegion, isTrue);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('a status check names both its live state and its spinner', (tester) async {
      await pumpBkd(
        tester,
        BkdPendingSubmissionsTray(
          items: <BkdPendingSubmission>[submission()],
          checkingId: 'one',
          onCheck: (_) {},
          onRetry: (_) {},
          onDiscard: (_) {},
        ),
        locale: en,
      );

      final status = _nodeWith(tester, <String>[_en.document_pendingChecking]);
      expect(status.flagsCollection.isLiveRegion, isTrue);
      expect(
        tester
            .widget<CircularProgressIndicator>(find.byType(CircularProgressIndicator))
            .semanticsLabel,
        _en.document_pendingChecking,
      );
    });
  });

  group('BkdProcessingBanner', () {
    testWidgets('the banner is a live region and its spinner has a name', (tester) async {
      const message = 'The document is processing. You can leave this screen.';
      await pumpBkd(
        tester,
        BkdProcessingBanner(message: message, onRetry: _noop),
        locale: en,
      );

      final banner = _nodeWith(tester, <String>[message]);
      expect(banner.flagsCollection.isLiveRegion, isTrue);
      expect(
        tester
            .widget<CircularProgressIndicator>(find.byType(CircularProgressIndicator))
            .semanticsLabel,
        _en.common_loading,
      );
    });

    testWidgets('a failed saga read becomes the live message with a check-now action', (
      tester,
    ) async {
      final controller = SagaPollController(check: () async => throw StateError('offline'));
      addTearDown(controller.dispose);

      await pumpBkd(tester, BkdProcessingBanner.saga(controller: controller), locale: en);
      await controller.refreshNow();
      await tester.pump();

      final banner = _nodeWith(tester, <String>[_en.document_processingFailed]);
      expect(banner.flagsCollection.isLiveRegion, isTrue);
      expect(find.text(_en.document_actionCheckNow), findsOneWidget);
    });
  });

  group('BkdPagedList', () {
    testWidgets('a first-page skeleton is one named busy placeholder', (tester) async {
      await pumpBkd(
        tester,
        BkdPagedList<String>(
          items: const <String>[],
          loadingFirstPage: true,
          skeletonRows: 3,
          itemBuilder: (context, item) => Text(item),
        ),
        locale: en,
      );

      final loading = _nodeWith(tester, <String>[_en.common_loading]);
      expect(loading.flagsCollection.isLiveRegion, isTrue);
      expect(_nodes(tester).where((node) => node.label == _en.common_loading), hasLength(1));
    });

    testWidgets('a loading-more footer announces itself and names its spinner', (tester) async {
      await pumpBkd(
        tester,
        BkdPagedList<String>(
          items: const <String>['one'],
          hasMore: true,
          loadingMore: true,
          onLoadMore: _noop,
          itemBuilder: (context, item) => Text(item),
        ),
        locale: en,
      );

      final loading = _nodeWith(tester, <String>[_en.common_loading]);
      expect(loading.flagsCollection.isLiveRegion, isTrue);
      expect(
        tester
            .widget<CircularProgressIndicator>(find.byType(CircularProgressIndicator))
            .semanticsLabel,
        _en.common_loading,
      );
    });

    testWidgets('a footer error is a live region with its retry action', (tester) async {
      await pumpBkd(
        tester,
        BkdPagedList<String>(
          items: const <String>['one'],
          hasMore: true,
          footerError: 'The next page did not load.',
          onRetryLoadMore: _noop,
          itemBuilder: (context, item) => Text(item),
        ),
        locale: en,
      );

      final error = _nodeWith(tester, <String>['The next page did not load.']);
      expect(error.flagsCollection.isLiveRegion, isTrue);
      final retry = tester.getSemantics(find.text(_en.common_actionRetry));
      expect(retry.flagsCollection.isButton, isTrue);
    });
  });

  group('BkdDocumentScaffold', () {
    Widget scaffold({required bool actionsEnabled}) {
      return BkdDocumentScaffold(
        number: 'INV-2026-000123',
        status: BkdDocumentStatus.approved,
        statusLabel: 'Approved',
        title: 'Al Noor Trading',
        lines: const <Widget>[Text('Cement 50 kg')],
        totals: const <BkdDocumentTotal>[
          BkdDocumentTotal(label: 'Subtotal', value: '1,250.00'),
          BkdDocumentTotal(label: 'Total', value: '1,250.00', emphasized: true),
        ],
        actionsEnabled: actionsEnabled,
        actions: <Widget>[BkdButton(label: 'Submit invoice', onPressed: _noop)],
      );
    }

    testWidgets('lines and totals headings are headers and totals merge label with value', (
      tester,
    ) async {
      await pumpBkd(tester, scaffold(actionsEnabled: true), locale: en);

      final lines = _nodeWith(tester, <String>[_en.document_lines]);
      expect(lines.flagsCollection.isHeader, isTrue);
      final totals = _nodeWith(tester, <String>[_en.document_totals]);
      expect(totals.flagsCollection.isHeader, isTrue);

      final subtotal = _nodeWith(tester, <String>['Subtotal', '1,250.00']);
      expect(subtotal.label, contains('Subtotal'));
      final total = _nodeWith(tester, <String>['Total', '1,250.00']);
      expect(total.label, contains('Total'));

      final submit = tester.getSemantics(find.text('Submit invoice'));
      expect(submit.flagsCollection.isButton, isTrue);
      expect(submit.flagsCollection.isEnabled.toBoolOrNull(), isTrue);
      expect(_nodes(tester).where((node) => node.label == _en.document_actionsDisabled), isEmpty);
    });

    testWidgets('a disabled action bar is one disabled named node, not live buttons', (
      tester,
    ) async {
      await pumpBkd(tester, scaffold(actionsEnabled: false), locale: en);

      final disabled = _nodeWith(tester, <String>[_en.document_actionsDisabled]);
      expect(disabled.flagsCollection.isEnabled.toBoolOrNull(), isFalse);

      // The dimmed visual buttons remain on screen, but their semantics are
      // replaced so a screen reader cannot focus or activate them.
      expect(find.text('Submit invoice'), findsOneWidget);
      expect(
        _nodes(
          tester,
        ).where((node) => node.label.contains('Submit invoice') || node.flagsCollection.isButton),
        isEmpty,
      );
    });
  });

  group('BkdDocumentTimeline', () {
    testWidgets('every step carries its state word with its text', (tester) async {
      await pumpBkd(
        tester,
        const BkdDocumentTimeline(
          steps: <BkdTimelineStep>[
            BkdTimelineStep(label: 'Created', timestamp: '09:10', state: BkdTimelineStepState.done),
            BkdTimelineStep(
              label: 'Processing',
              note: 'Waiting for the warehouse',
              state: BkdTimelineStepState.current,
            ),
            BkdTimelineStep(label: 'Completed'),
          ],
        ),
        locale: en,
      );

      _nodeWith(tester, <String>['Created', '09:10', _en.document_timelineDone]);
      _nodeWith(tester, <String>[
        'Processing',
        'Waiting for the warehouse',
        _en.document_timelineCurrent,
      ]);
      _nodeWith(tester, <String>['Completed', _en.document_timelinePending]);
    });
  });

  group('BkdKeyValueRow', () {
    testWidgets('label and value merge into one node when there is no trailing control', (
      tester,
    ) async {
      await pumpBkd(
        tester,
        const BkdKeyValueRow(label: 'Total', value: '1,200.00'),
        locale: en,
      );

      final row = _nodeWith(tester, <String>['Total', '1,200.00']);
      expect(row.label, contains('Total'));
      expect(row.label, contains('1,200.00'));
    });

    testWidgets('a trailing action keeps its own button node', (tester) async {
      await pumpBkd(
        tester,
        BkdKeyValueRow(
          label: 'Total',
          value: '1,200.00',
          trailing: IconButton(
            tooltip: 'Explain total',
            icon: const Icon(Icons.info_outline),
            onPressed: _noop,
          ),
        ),
        locale: en,
      );

      final label = _nodeWith(tester, <String>['Total']);
      expect(label.label, isNot(contains('1,200.00')));
      final action = tester.getSemantics(find.byTooltip('Explain total'));
      expect(action.tooltip, 'Explain total');
      expect(action.flagsCollection.isButton, isTrue);
    });
  });

  group('async and shell states', () {
    testWidgets('stale data labels its refresh progress', (tester) async {
      await pumpBkd(
        tester,
        BkdAsyncView<String>(
          state: const BkdAsyncData('cached', stale: true),
          builder: (context, value) => Text(value),
        ),
        locale: en,
      );

      final progress = tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator));
      expect(progress.semanticsLabel, _en.common_loading);
      _nodeWith(tester, <String>[_en.common_loading]);
      _nodeWith(tester, <String>['cached']);
    });

    testWidgets('a skeleton list is one named live placeholder', (tester) async {
      await pumpBkd(tester, const BkdSkeletonList(itemCount: 3), locale: en);

      final loading = _nodeWith(tester, <String>[_en.common_loading]);
      expect(loading.flagsCollection.isLiveRegion, isTrue);
    });

    testWidgets('the splash progress bar is named with what is happening', (tester) async {
      await pumpBkd(
        tester,
        const BkdSplashScreen(label: 'Starting up…', tagline: 'Bkdash for Android'),
        locale: en,
      );

      final progress = tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator));
      expect(progress.semanticsLabel, 'Starting up…');
    });
  });
}

void _noop() {}
