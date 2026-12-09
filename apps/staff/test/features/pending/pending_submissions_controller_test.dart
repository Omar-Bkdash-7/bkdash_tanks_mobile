import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_staff/features/pending/application/pending_submissions_controller.dart';
import 'package:bkdash_staff/features/pending/data/pending_submission_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

/// An in-memory store that records every write.
final class _MemoryStore implements PendingSubmissionStore {
  _MemoryStore([List<BkdPendingSubmission> seed = const <BkdPendingSubmission>[]]) : stored = seed;

  List<BkdPendingSubmission> stored;
  bool failWrites = false;

  @override
  Future<List<BkdPendingSubmission>> read() async => stored;

  @override
  Future<void> write(List<BkdPendingSubmission> submissions) async {
    if (failWrites) throw StateError('disk full');
    stored = submissions;
  }
}

BkdPendingSubmission _submission({String id = 'one', bool verified = false}) {
  return BkdPendingSubmission(
    id: id,
    idempotencyKey: 'key-$id',
    title: 'Order INV-2026-000123',
    amountLabel: '1,250.00 SYP',
    createdAt: DateTime.utc(2026, 12, 9, 9, 30),
    verified: verified,
  );
}

void main() {
  late _MemoryStore store;
  late ProviderContainer container;

  PendingSubmissionsController controller() => container.read(pendingSubmissionsProvider.notifier);

  setUp(() {
    store = _MemoryStore();
    container = ProviderContainer(
      overrides: <Override>[pendingSubmissionStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);
  });

  test('load reads the stored tray', () async {
    store.stored = <BkdPendingSubmission>[_submission(), _submission(id: 'two', verified: true)];

    await controller().load();

    expect(container.read(pendingSubmissionsProvider).map((item) => item.id), <String>[
      'one',
      'two',
    ]);
    expect(container.read(pendingSubmissionsProvider).last.verified, isTrue);
  });

  test('track puts the newest first and replaces the same id', () async {
    await controller().track(_submission());
    await controller().track(_submission(id: 'two'));
    await controller().track(_submission(id: 'one'));

    expect(container.read(pendingSubmissionsProvider).map((item) => item.id), <String>[
      'one',
      'two',
    ]);
    expect(store.stored.map((item) => item.id), <String>['one', 'two']);
  });

  test('markVerified flips only the matching record', () async {
    await controller().track(_submission());
    await controller().track(_submission(id: 'two'));

    await controller().markVerified('two');

    final items = container.read(pendingSubmissionsProvider);
    expect(items.first.id, 'two');
    expect(items.first.verified, isTrue);
    expect(items.last.verified, isFalse);
    expect(store.stored.first.verified, isTrue);
  });

  test('remove and clear persist the shorter tray', () async {
    await controller().track(_submission());
    await controller().track(_submission(id: 'two'));

    await controller().remove('one');
    expect(container.read(pendingSubmissionsProvider).map((item) => item.id), <String>['two']);
    expect(store.stored.map((item) => item.id), <String>['two']);

    await controller().clear();
    expect(container.read(pendingSubmissionsProvider), isEmpty);
    expect(store.stored, isEmpty);
  });

  test('a failed write keeps the in-memory tray and does not throw', () async {
    store.failWrites = true;

    await controller().track(_submission());

    expect(container.read(pendingSubmissionsProvider).single.id, 'one');
    expect(store.stored, isEmpty);
  });
}
