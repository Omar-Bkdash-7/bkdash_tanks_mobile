import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import 'account_providers.dart';
import 'session_cleanup.dart';

/// What one `DELETE /v1/me` attempt produced.
sealed class DeleteAccountResult {
  const DeleteAccountResult();
}

/// The account is anonymised and every session is revoked; the local wipe ran.
final class AccountDeleted extends DeleteAccountResult {
  const AccountDeleted();
}

/// The refusals the contract names, each with its own explanation.
enum DeleteAccountBlock { balanceNotZero, openOrders, staffAccount }

/// A business refusal: the account is intact and the customer has a next step.
final class AccountDeleteBlocked extends DeleteAccountResult {
  const AccountDeleteBlocked(this.reason, {this.correlationId});

  final DeleteAccountBlock reason;

  /// The server's support code for this refusal, when it sent one.
  final String? correlationId;
}

/// A transport, server or unexpected failure. The account may or may not still
/// exist, so the screen offers a retry of the same intent.
final class AccountDeleteFailed extends DeleteAccountResult {
  const AccountDeleteFailed(this.failure);

  final AppFailure failure;
}

/// `DELETE /me`, then the local wipe and sign-out.
///
/// The OTP proof is the screen's concern; by the time this runs the person is
/// re-authenticated. The deletion endpoint takes no OTP parameter, so the proof
/// cannot travel with the call — it only decides whether the app may make it.
final deleteAccountServiceProvider = Provider<DeleteAccountService>(DeleteAccountService.new);

final class DeleteAccountService {
  DeleteAccountService(this._ref);

  final Ref _ref;

  /// The key of the current deletion intent. A transport failure keeps it, so
  /// the retry asks the gateway to replay the first attempt instead of writing
  /// twice; a definite answer ends the intent and the next one gets a new key.
  String? _key;

  /// The signed-in user the current key belongs to. A key is one person's
  /// intent: if the device signs out and another customer signs in before a
  /// failed attempt is retried, the new attempt must not replay the old key.
  String? _keyUser;

  Future<DeleteAccountResult> delete() async {
    final String? userId = _ref.read(sessionControllerProvider).session?.userId;
    if (_key == null || _keyUser != userId) {
      _key = Idempotency.newKey();
      _keyUser = userId;
    }
    final String key = _key!;

    try {
      await _ref.read(meRepositoryProvider).deleteAccount(idempotencyKey: key);
    } on BusinessFailure catch (failure) {
      _endIntent();
      return switch (failure.businessCode) {
        'balance_not_zero' => AccountDeleteBlocked(
          DeleteAccountBlock.balanceNotZero,
          correlationId: failure.correlationId,
        ),
        'open_orders' => AccountDeleteBlocked(
          DeleteAccountBlock.openOrders,
          correlationId: failure.correlationId,
        ),
        // A business refusal this build does not know: show it as a failure
        // rather than inventing an explanation for a rule the server added.
        _ => AccountDeleteFailed(failure),
      };
    } on ForbiddenFailure catch (failure) {
      _endIntent();
      // The contract's only 403 here is account_not_deletable: STAFF/ADMIN
      // accounts are retired through user management.
      return AccountDeleteBlocked(
        DeleteAccountBlock.staffAccount,
        correlationId: failure.correlationId,
      );
    } on AppFailure catch (failure) {
      return AccountDeleteFailed(failure);
    } on Object catch (error, stackTrace) {
      _log('the account deletion failed unexpectedly', error, stackTrace: stackTrace);
      return AccountDeleteFailed(UnknownFailure(cause: error.toString()));
    }

    _endIntent();
    await _signOutLocally();
    return const AccountDeleted();
  }

  void _endIntent() {
    _key = null;
    _keyUser = null;
  }

  /// Runs the same local wipe as a sign-out, then ends the session.
  ///
  /// The deletion already revoked every server session, so the auth stack's
  /// logout call would only answer 401; its failure is swallowed there and the
  /// local wipe is the promise. If even that path throws, the session store is
  /// still cleared directly so the next person cannot inherit it.
  Future<void> _signOutLocally() async {
    try {
      await _ref.read(sessionSignOutProvider).run();
    } on Object catch (error, stackTrace) {
      _log(
        'the local wipe after deletion failed; the session wipe still runs',
        error,
        stackTrace: stackTrace,
      );
      try {
        await _ref.read(authModuleProvider).controller.signOut();
      } on Object catch (error, stackTrace) {
        _log(
          'the session store could not be cleared after deletion',
          error,
          stackTrace: stackTrace,
        );
      }
    }
  }

  void _log(String message, Object error, {StackTrace? stackTrace}) {
    _ref.read(loggerProvider).log(LogLevel.warning, message, error: error, stackTrace: stackTrace);
  }
}
