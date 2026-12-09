import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter_test/flutter_test.dart';

final class _FixedKeys implements KeyGenerator {
  _FixedKeys(this._keys);

  final List<String> _keys;
  int _next = 0;

  @override
  String newKey() => _keys[_next++];
}

void main() {
  test('the key survives retries and clears only on success', () async {
    final intent = BkdIdempotentIntent(generator: _FixedKeys(<String>['key-1', 'key-2']));
    final attempts = <String>[];

    await expectLater(
      intent.run<void>((key) async {
        attempts.add(key);
        throw StateError('timeout');
      }),
      throwsStateError,
    );
    expect(intent.hasKey, isTrue);

    await expectLater(
      intent.run<void>((key) async {
        attempts.add(key);
        throw StateError('timeout again');
      }),
      throwsStateError,
    );
    expect(attempts, <String>['key-1', 'key-1']);

    await intent.run<void>((key) async => attempts.add(key));
    expect(attempts.last, 'key-1');
    expect(intent.hasKey, isFalse);

    await intent.run<void>((key) async => attempts.add(key));
    expect(attempts.last, 'key-2');
  });

  test('an adopted key is the one the next attempt uses', () async {
    final intent = BkdIdempotentIntent(generator: _FixedKeys(<String>['new-key']))
      ..adopt('stored-key');

    final seen = <String>[];
    await intent.run<void>((key) async => seen.add(key));

    expect(seen, <String>['stored-key']);
  });

  test('discard forgets an unresolved key', () async {
    final intent = BkdIdempotentIntent(generator: _FixedKeys(<String>['first', 'second']));
    expect(intent.key, 'first');
    intent.discard();
    expect(intent.key, 'second');
  });

  test('two concurrent runs are a programming error, not a double post', () async {
    final intent = BkdIdempotentIntent();
    final started = Completer<void>();
    final release = Completer<void>();

    final first = intent.run<void>((key) async {
      started.complete();
      await release.future;
    });
    await started.future;

    expect(() => intent.run<void>((key) async {}), throwsStateError);
    release.complete();
    await first;
  });

  test('a key cannot be swapped while the action is in flight', () async {
    final intent = BkdIdempotentIntent();
    final gate = Completer<void>();
    final running = intent.run<void>((key) async => gate.future);

    expect(() => intent.adopt('other'), throwsStateError);
    gate.complete();
    await running;
  });
}
