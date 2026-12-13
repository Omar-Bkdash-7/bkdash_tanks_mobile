import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/bootstrap.dart';
import '../../../app/providers.dart';
import '../../catalogue/application/catalogue_providers.dart';
import '../data/order_repository.dart';
import '../data/order_seen_store.dart';
import '../domain/checkout_rules.dart';
import '../domain/customer_order.dart';
import 'reorder_service.dart';

/// `GET/POST /me/orders` on the same transport as every other call.
final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepository(ref.watch(authStackProvider).http.api.me);
});

/// The last status the customer saw for each order, per user id.
///
/// The seam exists so a widget test reads and seeds the badge's baseline
/// without the preferences channel.
final orderSeenStoreProvider = Provider<OrderSeenStore>((ref) {
  return SharedPreferencesOrderSeenStore();
});

/// The factory's calendar, from the deployment's `factoryTimezone`.
final factoryCalendarProvider = Provider<FactoryCalendar>((ref) {
  final config = ref.watch(bootstrapProvider).requireValue.systemConfig;
  return FactoryCalendar.fromTimezone(config.factoryTimezone);
});

/// design/02: a visible order that is not terminal refreshes every 30 s.
///
/// A provider, so a widget test can shorten it instead of pumping real time.
final ordersAutoRefreshIntervalProvider = Provider<Duration>((ref) {
  return const Duration(seconds: 30);
});

/// One order by id; a `404` is this customer's not-found state.
final orderDetailProvider = FutureProvider.family<CustomerOrder, String>((ref, orderId) {
  return ref.watch(orderRepositoryProvider).byId(orderId);
});

/// Order again: reads today's price list for an old order's lines.
final reorderServiceProvider = Provider<ReorderService>((ref) {
  return ReorderService(ref.watch(catalogRepositoryProvider));
});
