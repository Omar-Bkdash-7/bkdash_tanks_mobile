import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pump.dart';

final class _FixedKeys implements KeyGenerator {
  _FixedKeys(this._keys);

  final List<String> _keys;
  int _next = 0;

  @override
  String newKey() => _keys[_next++];
}

void main() {
  testWidgets('a failed attempt reuses the key; a success starts a new intent', (tester) async {
    final keys = <String>[];
    var fail = true;
    final intent = BkdIdempotentIntent(generator: _FixedKeys(<String>['key-1', 'key-2']));

    await pumpBkd(
      tester,
      BkdIdempotentButton(
        label: 'Confirm',
        completedLabel: 'Confirmed',
        intent: intent,
        onAttempt: (key) async => keys.add(key),
        onSubmit: (key) async {
          if (fail) throw StateError('timeout');
        },
        onError: (_) {},
      ),
      locale: en,
    );

    await tester.tap(find.text('Confirm'));
    await tester.pump();
    await tester.pump();
    expect(keys, <String>['key-1']);

    await tester.tap(find.text('Confirm'));
    await tester.pump();
    await tester.pump();
    expect(keys, <String>['key-1', 'key-1']);
    expect(find.text('Confirm'), findsOneWidget);

    fail = false;
    await tester.tap(find.text('Confirm'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Confirmed'), findsOneWidget);

    // A second intent after the success gets a new key, not the spent one.
    await tester.pump(const Duration(milliseconds: 2100));
    await tester.tap(find.text('Confirm'));
    await tester.pump();
    await tester.pump();
    expect(keys, <String>['key-1', 'key-1', 'key-1', 'key-2']);
  });
}
