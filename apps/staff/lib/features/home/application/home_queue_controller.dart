import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../permissions/application/permissions_controller.dart';
import '../data/home_queue_repository.dart';
import '../domain/home_queue.dart';

final homeQueueRepositoryProvider = Provider<HomeQueueRepository>((ref) {
  return HomeQueueRepository(ref.watch(authStackProvider).http.dio);
});

/// The counts of the home action queue, one call per section.
final homeQueueProvider = AsyncNotifierProvider<HomeQueueController, HomeQueue>(
  HomeQueueController.new,
);

final class HomeQueueController extends AsyncNotifier<HomeQueue> {
  @override
  Future<HomeQueue> build() => _load();

  /// Re-reads every count (a resume, a pull-to-refresh, a retry).
  Future<void> refresh() async {
    state = await AsyncValue.guard(_load);
  }

  Future<HomeQueue> _load() async {
    final Permissions? permissions = ref.watch(permissionsProvider);
    // Every queue row is a sales document: a role without `sales:read` gets no
    // numbers at all rather than three 403s on the home screen.
    if (permissions == null || !permissions.can(Permission.salesRead)) {
      return const HomeQueue.empty();
    }
    final HomeQueueRepository repository = ref.read(homeQueueRepositoryProvider);
    final List<int?> counts = await Future.wait<int?>(<Future<int?>>[
      _orNull(repository.pendingOrders),
      _orNull(repository.pendingCustomers),
      _orNull(repository.draftInvoices),
    ]);
    return HomeQueue(orders: counts[0], customers: counts[1], drafts: counts[2]);
  }

  /// One failed section is one missing row, not a failed queue.
  Future<int?> _orNull(Future<int> Function() call) async {
    try {
      return await call();
    } on Object {
      return null;
    }
  }
}
