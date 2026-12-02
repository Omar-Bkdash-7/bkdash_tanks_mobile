import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pump.dart';

void main() {
  testWidgets('reports after the debounce, not on every keystroke', (tester) async {
    final changes = <String>[];
    await pumpBkd(tester, BkdSearchBar(onChanged: changes.add));

    await tester.enterText(find.byType(TextField), 'a');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.enterText(find.byType(TextField), 'abc');
    await tester.pump(const Duration(milliseconds: 299));
    expect(changes, isEmpty);

    await tester.pump(const Duration(milliseconds: 1));
    expect(changes, ['abc']);
  });

  testWidgets('submitting fires immediately and cancels the debounce', (tester) async {
    final changes = <String>[];
    final submitted = <String>[];
    await pumpBkd(tester, BkdSearchBar(onChanged: changes.add, onSubmitted: submitted.add));

    await tester.enterText(find.byType(TextField), 'invoice');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();

    expect(submitted, ['invoice']);
    await tester.pump(const Duration(milliseconds: 300));
    expect(changes, isEmpty);
  });

  testWidgets('clear empties the field immediately', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final changes = <String>[];
    await pumpBkd(tester, BkdSearchBar(controller: controller, onChanged: changes.add));

    await tester.enterText(find.byType(TextField), 'abc');
    await tester.pump();

    final clear = find.byTooltip(l10nAr.common_actionClear);
    expect(clear, findsOneWidget);

    await tester.tap(clear);
    await tester.pump();

    expect(controller.text, isEmpty);
    expect(changes, ['']);
    await tester.pump(const Duration(milliseconds: 300));
    expect(changes, ['']);
  });

  testWidgets('the hint is localised and the search icon is shown', (tester) async {
    await pumpBkd(tester, BkdSearchBar(onChanged: (_) {}));
    expect(find.text(l10nAr.common_searchHint), findsOneWidget);
    expect(find.byIcon(Icons.search), findsOneWidget);

    await pumpBkd(tester, BkdSearchBar(onChanged: (_) {}), locale: en);
    expect(find.text('Search'), findsOneWidget);
  });

  testWidgets('an explicit hint wins', (tester) async {
    await pumpBkd(tester, BkdSearchBar(hintText: 'Find a customer', onChanged: (_) {}));
    expect(find.text('Find a customer'), findsOneWidget);
  });

  testWidgets('swapping the controller detaches the old one', (tester) async {
    final first = TextEditingController();
    final second = TextEditingController();
    addTearDown(first.dispose);
    addTearDown(second.dispose);

    await pumpBkd(tester, _SwapHarness(first: first, second: second));
    await tester.enterText(find.byType(TextField), 'first');
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Swap'));
    await tester.pump();
    expect(tester.takeException(), isNull);

    await tester.enterText(find.byType(TextField), 'second');
    await tester.pump(const Duration(milliseconds: 300));
    expect(second.text, 'second');

    // The detached controller no longer drives the widget.
    first.text = 'changed elsewhere';
    await tester.pump();
    expect(find.text('second'), findsOneWidget);
  });

  testWidgets('a changed debounce replaces the pending timer', (tester) async {
    final changes = <String>[];
    await pumpBkd(tester, _DebounceHarness(onChanged: changes.add));

    await tester.enterText(find.byType(TextField), 'abc');
    await tester.tap(find.text('Shorten'));
    await tester.pump();

    // The shortened debounce applies to the next edit; the pending report from
    // the old timer is dropped rather than fired with the old delay.
    await tester.enterText(find.byType(TextField), 'abcd');
    await tester.pump(const Duration(milliseconds: 60));
    expect(changes, ['abcd']);
  });
}

class _SwapHarness extends StatefulWidget {
  const _SwapHarness({required this.first, required this.second});

  final TextEditingController first;
  final TextEditingController second;

  @override
  State<_SwapHarness> createState() => _SwapHarnessState();
}

class _SwapHarnessState extends State<_SwapHarness> {
  late TextEditingController _current = widget.first;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        BkdSearchBar(controller: _current),
        TextButton(
          onPressed: () => setState(() {
            _current = _current == widget.first ? widget.second : widget.first;
          }),
          child: const Text('Swap'),
        ),
      ],
    );
  }
}

class _DebounceHarness extends StatefulWidget {
  const _DebounceHarness({required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  State<_DebounceHarness> createState() => _DebounceHarnessState();
}

class _DebounceHarnessState extends State<_DebounceHarness> {
  Duration _debounce = const Duration(milliseconds: 300);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        BkdSearchBar(onChanged: widget.onChanged, debounce: _debounce),
        TextButton(
          onPressed: () => setState(() => _debounce = const Duration(milliseconds: 50)),
          child: const Text('Shorten'),
        ),
      ],
    );
  }
}
