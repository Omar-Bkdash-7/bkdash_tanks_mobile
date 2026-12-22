import 'dart:async';

import 'package:bkdash_customer/app/connectivity.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final class _FakeSource implements ConnectivitySource {
  _FakeSource(this.initial);

  final bool? initial;
  final StreamController<bool> controller = StreamController<bool>.broadcast();

  @override
  Future<bool?> checkOnline() async => initial;

  @override
  Stream<bool> get onOnlineChanged => controller.stream;

  Future<void> close() => controller.close();
}

void main() {
  test('the connectivity hint follows checkConnectivity and stream updates', () async {
    final _FakeSource source = _FakeSource(false);
    addTearDown(source.close);
    final ProviderContainer container = ProviderContainer(
      overrides: [connectivitySourceProvider.overrideWithValue(source)],
    );
    addTearDown(container.dispose);
    container.listen(connectivityProvider, (_, _) {});
    await Future<void>.delayed(Duration.zero);

    expect(container.read(offlineProvider), isTrue);

    source.controller.add(true);
    await Future<void>.delayed(Duration.zero);
    expect(container.read(offlineProvider), isFalse);

    source.controller.add(false);
    await Future<void>.delayed(Duration.zero);
    expect(container.read(offlineProvider), isTrue);
  });

  test('an unknown platform answer is not treated as offline', () async {
    final _FakeSource source = _FakeSource(null);
    addTearDown(source.close);
    final ProviderContainer container = ProviderContainer(
      overrides: [connectivitySourceProvider.overrideWithValue(source)],
    );
    addTearDown(container.dispose);
    container.listen(connectivityProvider, (_, _) {});
    await Future<void>.delayed(Duration.zero);

    expect(container.read(connectivityProvider), isNull);
    expect(container.read(offlineProvider), isFalse);
  });
}
