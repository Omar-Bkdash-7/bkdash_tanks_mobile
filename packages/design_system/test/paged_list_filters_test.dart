import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pump.dart';

void main() {
  final l10n = l10nAr;

  testWidgets('the search waits 350 ms before reporting', (tester) async {
    final queries = <String>[];
    await pumpBkd(
      tester,
      BkdPagedList<String>(
        items: const <String>['one'],
        itemBuilder: (context, item) => Text(item),
        onSearchChanged: queries.add,
      ),
    );

    await tester.enterText(find.byType(TextField), 'cem');
    await tester.pump(const Duration(milliseconds: 349));
    expect(queries, isEmpty);

    await tester.pump(const Duration(milliseconds: 1));
    expect(queries, <String>['cem']);
  });

  testWidgets('a filter chip reports the selected set', (tester) async {
    Set<String> selected = <String>{};
    await pumpBkd(
      tester,
      StatefulBuilder(
        builder: (context, setState) => BkdPagedList<String>(
          items: const <String>['one'],
          itemBuilder: (context, item) => Text(item),
          filters: const <BkdFilterOption>[
            BkdFilterOption(id: 'active', label: 'Active'),
            BkdFilterOption(id: 'draft', label: 'Draft'),
          ],
          selectedFilters: selected,
          onFiltersChanged: (next) => setState(() => selected = next),
        ),
      ),
    );

    await tester.tap(find.text('Active'));
    await tester.pump();

    expect(selected, <String>{'active'});
    expect(tester.widget<FilterChip>(find.widgetWithText(FilterChip, 'Active')).selected, isTrue);
  });

  testWidgets('the clear-filters action empties the selection', (tester) async {
    Set<String> selected = <String>{'active'};
    await pumpBkd(
      tester,
      StatefulBuilder(
        builder: (context, setState) => BkdPagedList<String>(
          items: const <String>['one'],
          itemBuilder: (context, item) => Text(item),
          filters: const <BkdFilterOption>[
            BkdFilterOption(id: 'active', label: 'Active'),
            BkdFilterOption(id: 'draft', label: 'Draft'),
          ],
          selectedFilters: selected,
          onFiltersChanged: (next) => setState(() => selected = next),
        ),
      ),
    );

    await tester.tap(find.text(l10n.document_clearFilters));
    await tester.pump();

    expect(selected, isEmpty);
  });

  testWidgets('the first page renders skeleton rows, not the empty state', (tester) async {
    await pumpBkd(
      tester,
      BkdPagedList<String>(
        items: const <String>[],
        itemBuilder: (context, item) => Text(item),
        loadingFirstPage: true,
      ),
    );

    expect(find.byType(BkdSkeletonList), findsOneWidget);
    expect(find.byType(BkdEmptyState), findsNothing);
  });

  testWidgets('a forbidden list explains the permission instead of showing rows', (tester) async {
    await pumpBkd(
      tester,
      BkdPagedList<String>(
        items: const <String>['one'],
        itemBuilder: (context, item) => Text(item),
        forbidden: true,
      ),
    );

    expect(find.text(l10n.common_forbidden), findsOneWidget);
    expect(find.text('one'), findsNothing);
  });

  testWidgets('a failed first page retries through the shared error state', (tester) async {
    var retries = 0;
    await pumpBkd(
      tester,
      BkdPagedList<String>(
        items: const <String>[],
        itemBuilder: (context, item) => Text(item),
        errorMessage: 'The list did not load.',
        onRetryError: () => retries++,
      ),
    );

    expect(find.text('The list did not load.'), findsOneWidget);
    await tester.tap(find.text(l10n.common_actionRetry));
    await tester.pump();
    expect(retries, 1);
  });
}
