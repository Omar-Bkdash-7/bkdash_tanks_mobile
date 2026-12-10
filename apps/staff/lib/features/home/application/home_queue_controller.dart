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
      _orNull('pending orders', repository.pendingOrders),
      _orNull('customers waiting for approval', repository.pendingCustomers),
      _orNull('draft invoices', repository.draftInvoices),
    ]);
    return HomeQueue(orders: counts[0], customers: counts[1], drafts: counts[2]);
  }

  /// One failed section is one missing row, not a failed queue; the reason is
  /// logged so a malformed response is not silently mistaken for nothing to do.
  Future<int?> _orNull(String section, Future<int> Function() call) async {
    try {
      return await call();
    } on Object catch (error, stackTrace) {
      ref
          .read(loggerProvider)
          .log(
            LogLevel.warning,
            'the $section count could not be read; the queue hides that row',
            error: error,
            stackTrace: stackTrace,
          );
      return null;
    }
  }
}
