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

    AccountState next = await _read();
    if (_disposed || generation != _generation) return next;
    if (next is AccountLoaded) {
      final bool scheduled = _schedule(profile: next.profile, restart: true);
      next = _withPollOutcome(next, scheduled: scheduled);
    }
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
    // A manual read owns the answer: a poll already in flight belongs to the
    // previous attempt and must not overwrite it when it lands.
    final int generation = ++_generation;
    final AccountState? current = state.value;
    if (current is AccountLoaded &&
        current.profile.gate == CustomerGate.notProvisioned &&
        current.provisioningTimedOut) {
      // Clear the message as soon as the person asks again; the read below
      // either moves the gate on or starts a fresh poll budget.
      state = AsyncData(AccountLoaded(current.profile));
    } else if (!state.hasValue) {
      state = const AsyncLoading();
    }

    AccountState next = await _read();
    if (_disposed || generation != _generation) return;
    if (next is AccountLoaded) {
      final bool scheduled = _schedule(profile: next.profile, restart: true);
      next = _withPollOutcome(next, scheduled: scheduled);
    }
    state = AsyncData(next);
  }

  /// One `/me` call, with its failure as a value.
  Future<AccountState> _read() async {
    try {
      return AccountLoaded(await ref.read(meRepositoryProvider).load());
    } on Object catch (error) {
      return AccountUnavailable(error);
    }
  }

  /// Starts the next poll, or reports that the bounded budget is spent.
  bool _schedule({required AccountProfile profile, required bool restart}) {
    _stopPolling();
    if (profile.gate != CustomerGate.notProvisioned) {
      _nextPoll = 0;
      return false;
    }
    if (restart) _nextPoll = 0;

    final List<Duration> delays = ref.read(accountPollDelaysProvider);
    if (_nextPoll >= delays.length) return false;
    final Duration delay = delays[_nextPoll++];
    final int generation = _generation;
    _timer = Timer(delay, () => unawaited(_poll(generation)));
    return true;
  }

  /// Marks Preparing as timed out only when the budget cannot schedule a poll.
  AccountLoaded _withPollOutcome(AccountLoaded loaded, {required bool scheduled}) {
    if (loaded.profile.gate != CustomerGate.notProvisioned) return loaded;
    return AccountLoaded(loaded.profile, provisioningTimedOut: !scheduled);
  }

  Future<void> _poll(int generation) async {
    final AccountState next = await _read();
    if (_disposed || generation != _generation) return;

    if (next is AccountLoaded) {
      final bool scheduled = _schedule(profile: next.profile, restart: false);
      state = AsyncData(_withPollOutcome(next, scheduled: scheduled));
      return;
    }

    // A poll failure is not a gate failure: keep the gate on screen and try
    // again while the budget lasts.
    final AccountState? current = state.value;
    if (current is AccountLoaded) {
      final bool scheduled = _schedule(profile: current.profile, restart: false);
      state = AsyncData(_withPollOutcome(current, scheduled: scheduled));
    }
  }

  void _stopPolling() {
    _timer?.cancel();
    _timer = null;
  }
}
