import 'dart:async';

import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/account_profile.dart';
import '../domain/account_state.dart';
import 'account_providers.dart';

/// The account state every screen and the router read.
///
/// The provider value is an [AccountState], so “signed out”, “loaded” and
/// “unavailable” are all data. A failed read must not become an `AsyncError`:
/// Riverpod retries errors in the background, which would turn the account
/// screen into a spinner/error loop and take the retry away from the user.
final accountProfileProvider = AsyncNotifierProvider<AccountController, AccountState>(
  AccountController.new,
);

/// Reads `GET /me`, maps it to the gate, and polls only while the sales record
/// is still being provisioned.
///
/// The rules:
/// * a signed-out scope never calls the network;
/// * a poll keeps the last known gate visible, so Preparing does not flash the
///   splash between attempts;
/// * a failed poll keeps the gate that is on screen — a transient error must
///   not end “setting up your account”;
/// * the poll budget is bounded; “Check again” starts it over.
final class AccountController extends AsyncNotifier<AccountState> {
  Timer? _timer;
  int _nextPoll = 0;
  int _generation = 0;
  bool _disposed = false;

  @override
  Future<AccountState> build() async {
    _disposed = false;
    final int generation = ++_generation;
    ref.onDispose(() {
      _disposed = true;
      _stopPolling();
    });

    final SessionState session = ref.watch(sessionStateProvider);
    if (session is SessionUnknown || session is SessionSignedOut) {
      _nextPoll = 0;
      return const AccountSignedOut();
    }

    final AccountState next = await _read();
    if (_disposed || generation != _generation) return next;
    if (next is AccountLoaded) _schedule(profile: next.profile, restart: true);
    return next;
  }

  /// Re-reads `/me`: the gate's “Check again”, the account screen's retry and
  /// the resume path all use it.
  ///
  /// A failure replaces the state with [AccountUnavailable], which the router
  /// maps to the retryable screen; a gate already on screen stays visible for
  /// the duration of the call.
  Future<void> refresh() async {
    _stopPolling();
    final int generation = _generation;
    if (!state.hasValue) state = const AsyncLoading();

    final AccountState next = await _read();
    if (_disposed || generation != _generation) return;
    state = AsyncData(next);

    if (next is AccountLoaded) _schedule(profile: next.profile, restart: true);
  }

  /// One `/me` call, with its failure as a value.
  Future<AccountState> _read() async {
    try {
      return AccountLoaded(await ref.read(meRepositoryProvider).load());
    } on Object catch (error) {
      return AccountUnavailable(error);
    }
  }

  void _schedule({required AccountProfile profile, required bool restart}) {
    _stopPolling();
    if (profile.gate != CustomerGate.notProvisioned) {
      _nextPoll = 0;
      return;
    }
    if (restart) _nextPoll = 0;

    final List<Duration> delays = ref.read(accountPollDelaysProvider);
    if (_nextPoll >= delays.length) return;
    final Duration delay = delays[_nextPoll++];
    final int generation = _generation;
    _timer = Timer(delay, () => unawaited(_poll(generation)));
  }

  Future<void> _poll(int generation) async {
    final AccountState next = await _read();
    if (_disposed || generation != _generation) return;

    if (next is AccountLoaded) {
      state = AsyncData(next);
      _schedule(profile: next.profile, restart: false);
      return;
    }

    // A poll failure is not a gate failure: keep the gate on screen and try
    // again while the budget lasts.
    final AccountState? current = state.value;
    if (current is AccountLoaded) _schedule(profile: current.profile, restart: false);
  }

  void _stopPolling() {
    _timer?.cancel();
    _timer = null;
  }
}
