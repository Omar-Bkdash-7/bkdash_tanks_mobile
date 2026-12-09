import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../data/dashboard_repository.dart';
import '../domain/dashboard_snapshot.dart';

/// The short cache in front of the dashboard (design 07: cache 60 s).
///
/// The screen's numbers are live but not urgent: a user who leaves Home and
/// comes back within a minute sees the same figures without a second round of
/// five service calls. Pull-to-refresh ignores it.
final dashboardCacheProvider = Provider<DashboardCache>((ref) => DashboardCache());

/// The one stored answer and the moment it was fetched.
final class DashboardCache {
  DashboardSnapshot? snapshot;
  DateTime? fetchedAt;
}

final dashboardRepositoryProvider = Provider<DashboardSource>((ref) {
  return DashboardRepository(ref.watch(authStackProvider).http.dio);
});

/// The dashboard, cached for [DashboardController.cacheFor].
final dashboardProvider = AsyncNotifierProvider<DashboardController, DashboardSnapshot>(
  DashboardController.new,
);

final class DashboardController extends AsyncNotifier<DashboardSnapshot> {
  /// How long one answer serves the screen without another call.
  static const Duration cacheFor = Duration(seconds: 60);

  @override
  Future<DashboardSnapshot> build() async {
    final DashboardCache cache = ref.watch(dashboardCacheProvider);
    final DateTime? fetchedAt = cache.fetchedAt;
    final DashboardSnapshot? snapshot = cache.snapshot;
    if (snapshot != null &&
        fetchedAt != null &&
        ref.read(clockProvider).now().difference(fetchedAt) < cacheFor) {
      return snapshot;
    }
    return _fetch();
  }

  /// One explicit refresh (pull-to-refresh, a retry, a resume): always goes to
  /// the server and keeps the previous figures visible while it runs.
  /// The previous figures stay visible until the new answer replaces them;
  /// the pull-to-refresh spinner is the progress the user sees.
  Future<void> refresh() async {
    state = await AsyncValue.guard(_fetch);
  }

  Future<DashboardSnapshot> _fetch() async {
    final DashboardSnapshot snapshot = await ref.read(dashboardRepositoryProvider).fetch();
    final DashboardCache cache = ref.read(dashboardCacheProvider);
    cache
      ..snapshot = snapshot
      ..fetchedAt = ref.read(clockProvider).now();
    return snapshot;
  }
}

/// The currency the cards are shown in: null means the base currency.
final dashboardCurrencyProvider = NotifierProvider<DashboardCurrencyController, String?>(
  DashboardCurrencyController.new,
);

final class DashboardCurrencyController extends Notifier<String?> {
  @override
  String? build() => null;

  /// Selects [currency]; null returns to the base currency.
  void select(String? currency) => state = currency;
}
