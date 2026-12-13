import 'dart:async';

import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../domain/customer_order.dart';
import '../domain/order_changes.dart';
import 'order_providers.dart';

/// The number of orders whose status changed since the customer last looked at
/// the Orders list; zero hides the badge (design/04).
///
/// The badge is v1's only notification: there is no push. It is computed from
/// the seen-orders record on this device and one read of the list's first page
/// at launch and on every resume, so a status that moved while the app was
/// closed is visible the next time it opens. Opening the Orders tab records
/// what is on screen and clears the badge; no other screen writes that record.
final ordersBadgeProvider = NotifierProvider<OrdersBadgeController, int>(OrdersBadgeController.new);

final class OrdersBadgeController extends Notifier<int> {
  /// The page the orders list opens on: a status change here is what the
  /// customer would meet at the top of the list, which is what the badge
  /// promises. The list pages the rest on demand.
  static const int checkLimit = 20;

  int _generation = 0;

  /// Bumped when the screen records statuses: a check that started earlier is
  /// looking at an older list and must not overwrite what was just seen.
  int _revision = 0;

  int? _checkingGeneration;
  CancelToken? _token;
  String? _userId;
  bool _seenLoaded = false;
  bool _disposed = false;
  Map<String, String> _seen = const <String, String>{};
  Map<String, String> _latest = const <String, String>{};
  int _count = 0;

  @override
  int build() {
    final SessionState session = ref.watch(sessionStateProvider);
    final int generation = ++_generation;

    _disposed = false;
    ref.onDispose(() {
      _disposed = true;
      _cancel();
    });

    final String? userId = switch (session) {
      SessionSignedIn(:final session) => session.userId,
      SessionExpired(:final session) => session.userId,
      _ => null,
    };
    if (userId == null) {
      _reset();
      return _count;
    }
    if (userId != _userId) _reset();
    _userId = userId;

    // An expired session has a user but no readable list; keep the badge it
    // already had and let the next signed-in build check again.
    if (session is SessionSignedIn) unawaited(_load(generation));
    return _count;
  }

  /// Re-reads the first page and recomputes the badge; the app calls this on
  /// resume, next to the profile refresh.
  Future<void> refresh() async {
    if (_disposed) return;
    final SessionState session = ref.read(sessionStateProvider);
    if (session is! SessionSignedIn) return;
    if (session.session.userId != _userId) return;
    await _load(_generation);
  }

  /// Records [orders] as seen; the shell calls this only for the visible list.
  ///
  /// The merge keeps orders a filter or a later page did not cover, so a
  /// filtered visit cannot make the rest of the list badge again.
  Future<void> markSeen(Iterable<CustomerOrder> orders) async {
    if (_disposed) return;
    final String? userId = _userId;
    final List<CustomerOrder> visible = orders.toList(growable: false);
    if (userId == null || visible.isEmpty) return;

    _revision++;
    // What is on screen is the freshest status this device has for these
    // orders; the badge is about the ones it cannot see yet.
    _latest = mergeOrderStatuses(_latest, visible);
    final Map<String, String> merged = mergeOrderStatuses(_seen, visible);
    final bool changed = !_sameStatuses(_seen, merged);
    _seen = merged;
    _setCount(changedOrderIds(_seen, _latest).length);
    if (!changed) return;

    try {
      await ref.read(orderSeenStoreProvider).write(userId, merged);
    } on Object catch (error, stackTrace) {
      _log(
        LogLevel.warning,
        'the seen-orders record could not be saved',
        error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> _load(int generation) async {
    if (_disposed || _checkingGeneration == generation) return;
    final String? userId = _userId;
    if (userId == null) return;

    _checkingGeneration = generation;
    final int revision = _revision;
    final CancelToken token = CancelToken();
    _cancel();
    _token = token;

    try {
      if (!_seenLoaded) {
        final Map<String, String> seen = await ref.read(orderSeenStoreProvider).read(userId);
        if (!_current(generation, userId)) return;
        _seen = seen;
        _seenLoaded = true;
      }
      if (_seen.isEmpty) {
        // Nothing has been seen on this device yet, so no status can have
        // moved since; the first Orders visit writes the baseline. Skipping
        // the read also keeps a fresh install to its one `/me` call.
        _setCount(0);
        return;
      }

      final OrdersPage page = await ref
          .read(orderRepositoryProvider)
          .list(limit: checkLimit, cancelToken: token);
      if (!_current(generation, userId) || revision != _revision) return;
      _latest = orderStatusSnapshot(page.orders);
      _setCount(changedOrderIds(_seen, _latest).length);
    } on AppFailure catch (failure) {
      if (!_current(generation, userId)) return;
      // Offline is an ordinary state: keep the last badge and try on the next
      // resume rather than turning a background check into an error screen.
      _log(LogLevel.debug, 'the orders badge check could not read the list', failure);
    } on Object catch (error, stackTrace) {
      if (!_current(generation, userId)) return;
      _log(
        LogLevel.warning,
        'the orders badge check failed unexpectedly',
        error,
        stackTrace: stackTrace,
      );
    } finally {
      if (_checkingGeneration == generation) _checkingGeneration = null;
      if (identical(_token, token)) _token = null;
    }
  }

  void _reset() {
    _cancel();
    _userId = null;
    _seenLoaded = false;
    _revision++;
    _checkingGeneration = null;
    _seen = const <String, String>{};
    _latest = const <String, String>{};
    _count = 0;
  }

  bool _current(int generation, String userId) {
    return !_disposed && generation == _generation && userId == _userId;
  }

  void _setCount(int value) {
    _count = value;
    if (_disposed) return;
    state = value;
  }

  void _cancel() {
    final CancelToken? token = _token;
    if (token != null && !token.isCancelled) token.cancel();
    _token = null;
  }

  void _log(LogLevel level, String message, Object error, {StackTrace? stackTrace}) {
    if (_disposed) return;
    ref.read(loggerProvider).log(level, message, error: error, stackTrace: stackTrace);
  }

  static bool _sameStatuses(Map<String, String> a, Map<String, String> b) {
    if (a.length != b.length) return false;
    for (final MapEntry<String, String> entry in a.entries) {
      if (b[entry.key] != entry.value) return false;
    }
    return true;
  }
}
