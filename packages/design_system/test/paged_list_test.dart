import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pump.dart';

void main() {
  final l10n = l10nAr;

  testWidgets('an empty page renders the empty state', (tester) async {
    await pumpBkd(
      tester,
      BkdPagedList<String>(items: const [], itemBuilder: (context, item) => Text(item)),
    );
    expect(find.byType(BkdEmptyState), findsOneWidget);
    expect(find.text(l10n.common_empty), findsOneWidget);
  });

  testWidgets('an empty page with refresh offers a retry', (tester) async {
    var refreshed = 0;
    await pumpBkd(
      tester,
      BkdPagedList<String>(
        items: const [],
        itemBuilder: (context, item) => Text(item),
        onRefresh: () async => refreshed++,
      ),
    );

    await tester.tap(find.text(l10n.common_actionRetry));
    await tester.pump();
    expect(refreshed, 1);
  });

  testWidgets('an empty filtered page keeps the load-more footer reachable', (tester) async {
    var loads = 0;
    await pumpBkd(
      tester,
      BkdPagedList<String>(
        items: const [],
        hasMore: true,
        onLoadMore: () => loads++,
        itemBuilder: (context, item) => Text(item),
      ),
    );

    expect(find.byType(BkdEmptyState), findsOneWidget);
    expect(find.text(l10n.common_loadMore), findsOneWidget);
    await tester.tap(find.text(l10n.common_loadMore));
    await tester.pump();
    expect(loads, 1);
  });

  testWidgets('renders items and the end-of-list note', (tester) async {
    await pumpBkd(
      tester,
      BkdPagedList<String>(items: const ['one', 'two'], itemBuilder: (context, item) => Text(item)),
    );

    expect(find.text('one'), findsOneWidget);
    expect(find.text('two'), findsOneWidget);
    expect(find.text(l10n.common_noMore), findsOneWidget);
    expect(find.text(l10n.common_loadMore), findsNothing);
  });

  testWidgets('a has-more footer loads the next page', (tester) async {
    var loads = 0;
    await pumpBkd(
      tester,
      BkdPagedList<String>(
        items: const ['one'],
        hasMore: true,
        onLoadMore: () => loads++,
        itemBuilder: (context, item) => Text(item),
      ),
    );

    expect(find.text(l10n.common_loadMore), findsOneWidget);
    await tester.tap(find.text(l10n.common_loadMore));
    await tester.pump();
    expect(loads, 1);
  });

  testWidgets('a loading footer shows a spinner', (tester) async {
    await pumpBkd(
      tester,
      BkdPagedList<String>(
        items: const ['one'],
        hasMore: true,
        loadingMore: true,
        onLoadMore: () {},
        itemBuilder: (context, item) => Text(item),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text(l10n.common_loadMore), findsNothing);
  });

  testWidgets('a footer error retries the failed page', (tester) async {
    var retries = 0;
    await pumpBkd(
      tester,
      BkdPagedList<String>(
        items: const ['one'],
        hasMore: true,
        footerError: 'The page did not load.',
        onRetryLoadMore: () => retries++,
        itemBuilder: (context, item) => Text(item),
      ),
    );

    expect(find.text('The page did not load.'), findsOneWidget);
    await tester.tap(find.text(l10n.common_actionRetry));
    await tester.pump();
    expect(retries, 1);
  });

  testWidgets('a first-page error shows the server support code', (tester) async {
    await pumpBkd(
      tester,
      BkdPagedList<String>(
        items: const [],
        errorMessage: 'The list did not load.',
        errorSupportCode: 'c-42',
        onRetryError: () {},
        itemBuilder: (context, item) => Text(item),
      ),
    );

    expect(find.text('The list did not load.'), findsOneWidget);
    expect(find.text(l10n.error_supportCode('c-42')), findsOneWidget);
  });

  testWidgets('scrolling near the end asks for the next page once', (tester) async {
    var loads = 0;
    var loading = false;

    await pumpBkd(
      tester,
      StatefulBuilder(
        builder: (context, setState) => BkdPagedList<int>(
          items: List<int>.generate(8, (index) => index),
          hasMore: true,
          loadingMore: loading,
          onLoadMore: () {
            loads++;
            setState(() => loading = true);
          },
          itemBuilder: (context, item) => SizedBox(height: 80, child: Text('Item $item')),
        ),
      ),
      size: const Size(400, 400),
    );

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pump();
    expect(loads, 1);

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pump();
    expect(loads, 1);
  });

  testWidgets('pull-to-refresh calls the refresh callback', (tester) async {
    var refreshed = 0;
    await pumpBkd(
      tester,
      BkdPagedList<int>(
        items: List<int>.generate(8, (index) => index),
        onRefresh: () async => refreshed++,
        itemBuilder: (context, item) => SizedBox(height: 80, child: Text('Item $item')),
      ),
      size: const Size(400, 400),
    );

    await tester.fling(find.byType(ListView), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();
    expect(refreshed, 1);
  });

  testWidgets('a custom separator is used between rows', (tester) async {
    await pumpBkd(
      tester,
      BkdPagedList<String>(
        items: const ['one', 'two'],
        separator: const Divider(),
        itemBuilder: (context, item) => Text(item),
      ),
    );

    expect(find.byType(Divider), findsNWidgets(2));
  });
}
