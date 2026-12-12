import 'package:bkdash_customer/features/orders/application/auto_refresh.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ticks while visible and stops when nothing can change', (tester) async {
    var ticks = 0;
    var terminal = false;
    const bool visible = true;

    final refresh = AutoRefresh(
      interval: const Duration(milliseconds: 10),
      shouldContinue: () => !terminal,
      isVisible: () => visible,
      onTick: () => ticks++,
    )..start();
    addTearDown(refresh.stop);

    await tester.pump(const Duration(milliseconds: 10));
    expect(ticks, 1);
    await tester.pump(const Duration(milliseconds: 10));
    expect(ticks, 2);

    terminal = true;
    await tester.pump(const Duration(milliseconds: 30));
    expect(ticks, 2);
    expect(refresh.running, isFalse, reason: 'a terminal order stops the refresh');
  });

  testWidgets('a hidden screen does not refresh', (tester) async {
    var ticks = 0;
    var visible = false;

    final refresh = AutoRefresh(
      interval: const Duration(milliseconds: 10),
      shouldContinue: () => true,
      isVisible: () => visible,
      onTick: () => ticks++,
    )..start();
    addTearDown(refresh.stop);

    await tester.pump(const Duration(milliseconds: 50));
    expect(ticks, 0);
    expect(refresh.running, isFalse);

    // Becoming visible again does not resurrect the chain: the screen re-arms it.
    visible = true;
    await tester.pump(const Duration(milliseconds: 50));
    expect(ticks, 0);
  });
}
