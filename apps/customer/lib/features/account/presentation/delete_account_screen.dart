import 'dart:async';

import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/bootstrap.dart';
import '../../../app/providers.dart';
import '../../auth/application/last_email.dart';
import '../../auth/application/otp_service.dart';
import '../../auth/data/last_email_store.dart';
import '../../auth/domain/otp_code.dart';
import '../../auth/domain/otp_cooldown.dart';
import '../application/account_controller.dart';
import '../application/delete_account_service.dart';
import '../domain/account_profile.dart';
import '../domain/account_state.dart';
import 'delete_account_form.dart';

/// Explains what deletion erases, proves the person owns the account with an
/// e-mail code, then calls `DELETE /me` and ends the session.
///
/// The contract has no server-side re-authentication on the deletion route, so
/// the proof is client-side: an OTP is requested and verified over the normal
/// auth endpoints, the verified token must belong to the signed-in user, and
/// only then does the app make the deletion call. Deleting is not offered as a
/// single tap: the explanation and the code are two deliberate steps, and a
/// final dialog names the permanence.
class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _code = TextEditingController();
  final FocusNode _codeFocus = FocusNode();

  Timer? _ticker;
  DateTime? _cooldownUntil;
  DateTime? _limitedUntil;
  String? _limitCode;
  String? _codeError;
  AccountDeleteBlocked? _blocked;
  AppFailure? _failure;
  bool _prefilled = false;
  bool _codeSent = false;
  bool _sending = false;
  bool _deleting = false;

  /// A code was verified for this signed-in user; a failed `DELETE` may be
  /// retried without a second code, because the OTP itself is already spent.
  bool _verified = false;

  /// The permanence dialog was accepted for this code intent; a wrong code can
  /// be corrected without asking the same question twice.
  bool _confirmed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_prefilled) return;
    _prefilled = true;
    _prefillEmail();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _email.dispose();
    _code.dispose();
    _codeFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int codeMaxLength =
        ref.watch(bootstrapProvider).requireValue.systemConfig.otpCodeLength ??
        OtpCodeRules.maxLength;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.account_delete_title)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                BkdSpacing.md,
                BkdSpacing.md,
                BkdSpacing.md,
                BkdSpacing.xl,
              ),
              child: DeleteAccountForm(
                formKey: _formKey,
                email: _email,
                code: _code,
                codeFocus: _codeFocus,
                codeMaxLength: codeMaxLength,
                blocked: _blocked,
                failure: _failure,
                codeError: _codeError,
                cooldownSeconds: _secondsLeft(_cooldownUntil),
                limitedSeconds: _secondsLeft(_limitedUntil),
                limitCode: _limitCode,
                codeSent: _codeSent,
                sending: _sending,
                deleting: _deleting,
                verified: _verified,
                onSendCode: () => unawaited(_sendCode()),
                onSubmit: () => unawaited(_submit()),
                onEmailChanged: _resetCode,
                onCodeChanged: () {
                  if (_codeError != null) setState(() => _codeError = null);
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _prefillEmail() {
    final AccountState? account = ref.read(accountProfileProvider).value;
    if (account is AccountLoaded) {
      final CustomerDetails? customer = account.profile.customer;
      final String? email = customer?.email;
      if (email != null && email.isNotEmpty) {
        _email.text = email;
        return;
      }
    }
    unawaited(_prefillLastEmail());
  }

  /// The address the session was opened with, when the profile does not carry
  /// one. It is only a pre-fill: the person can replace it, and the verified
  /// token is checked against the session before anything is deleted.
  Future<void> _prefillLastEmail() async {
    final LastEmailStore store = ref.read(lastEmailStoreProvider);
    try {
      final String? email = await store.read();
      if (!mounted || email == null || _email.text.isNotEmpty) return;
      _email.text = email;
    } on Object catch (error, stackTrace) {
      ref
          .read(loggerProvider)
          .log(
            LogLevel.warning,
            'the last email could not be read for the deletion form',
            error: error,
            stackTrace: stackTrace,
          );
    }
  }

  Future<void> _sendCode() async {
    if (_sending || _deleting) return;
    if (_secondsLeft(_limitedUntil) != null) return;
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final String email = _email.text.trim();
    final OtpService service = ref.read(otpServiceProvider);
    setState(() {
      _sending = true;
      _blocked = null;
      _failure = null;
      _codeError = null;
    });

    final OtpCooldown? active = await service.activeCooldown(email);
    if (!mounted) return;
    if (active != null) {
      setState(() {
        _sending = false;
        _codeSent = true;
        _verified = false;
        _cooldownUntil = active.notBefore;
      });
      _startTicker();
      _focusCode();
      return;
    }

    final OtpRequestResult result = await service.request(email);
    if (!mounted) return;
    setState(() => _sending = false);

    switch (result) {
      case OtpCodeSent(:final OtpCooldown cooldown):
        setState(() {
          _codeSent = true;
          _verified = false;
          _cooldownUntil = cooldown.notBefore;
          _limitedUntil = null;
          _limitCode = null;
        });
        _startTicker();
        _focusCode();
      case OtpRequestLimited(:final failure, :final cooldown):
        setState(() {
          _cooldownUntil = cooldown.notBefore;
          _limitedUntil = cooldown.notBefore;
          _limitCode = failure.businessCode;
        });
        _startTicker();
      case OtpRequestFailed(:final failure):
        setState(() => _failure = failure);
    }
  }

  Future<void> _submit() async {
    if (_sending || _deleting) return;
    if (_secondsLeft(_limitedUntil) != null) return;
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final AppLocalizations l10n = AppLocalizations.of(context);
    final String code = _code.text;
    if (code.isEmpty) {
      setState(() => _codeError = l10n.auth_otp_code_required);
      return;
    }
    if (!OtpCodeRules.isSubmittable(code)) {
      setState(() => _codeError = l10n.auth_otp_code_invalid);
      return;
    }

    if (!_verified && !_confirmed) {
      if (!await _confirm()) return;
      if (!mounted) return;
      _confirmed = true;
    }

    setState(() {
      _deleting = true;
      _codeError = null;
      _blocked = null;
      _failure = null;
    });

    try {
      if (!_verified) {
        final OtpVerifyResult verify = await ref
            .read(otpServiceProvider)
            .verify(email: _email.text.trim(), code: code);
        if (!mounted) return;

        switch (verify) {
          case OtpVerified(:final TokenPair tokens):
            if (!_belongsToSession(tokens, l10n)) return;
            _verified = true;
          case OtpCodeRejected(:final attemptsLeft):
            _code.clear();
            setState(() {
              _deleting = false;
              _codeError = attemptsLeft == null
                  ? ErrorMessageResolver(l10n).forCode('invalid_code')
                  : l10n.auth_otp_attempts_left(attemptsLeft);
            });
            _focusCode();
            return;
          case OtpVerifyLimited(:final failure):
            final Duration wait = failure.retryAfter <= Duration.zero
                ? const Duration(seconds: 1)
                : failure.retryAfter;
            setState(() {
              _deleting = false;
              _limitedUntil = ref.read(clockProvider).now().add(wait);
              _limitCode = failure.businessCode;
            });
            _startTicker();
            return;
          case OtpVerifyFailed(:final failure):
            setState(() {
              _deleting = false;
              _failure = failure;
            });
            return;
        }
      }

      final DeleteAccountResult result = await ref.read(deleteAccountServiceProvider).delete();
      if (!mounted) return;

      switch (result) {
        case AccountDeleted():
          // The service already ended the session; the router leaves this
          // screen on the next frame.
          return;
        case AccountDeleteBlocked():
          setState(() {
            _deleting = false;
            // The customer must remove the blocker before a new attempt; that
            // attempt is a new intent and proves ownership again.
            _verified = false;
            _confirmed = false;
            _blocked = result;
          });
        case AccountDeleteFailed(:final failure):
          setState(() {
            _deleting = false;
            _failure = failure;
          });
      }
    } on Object catch (error, stackTrace) {
      if (!mounted) return;
      ref
          .read(loggerProvider)
          .log(
            LogLevel.warning,
            'the deletion flow failed unexpectedly',
            error: error,
            stackTrace: stackTrace,
          );
      setState(() {
        _deleting = false;
        _failure = UnknownFailure(cause: error.toString());
      });
    }
  }

  /// Whether the verified code belongs to the signed-in user, and the error
  /// text for the field when it does not.
  bool _belongsToSession(TokenPair tokens, AppLocalizations l10n) {
    final String? verifiedUserId = _userIdOf(tokens);
    final String? currentUserId = _currentUserId();
    if (verifiedUserId != null && currentUserId != null && verifiedUserId == currentUserId) {
      return true;
    }
    setState(() {
      _deleting = false;
      _codeError = l10n.account_delete_other_account;
    });
    _focusCode();
    return false;
  }

  Future<bool> _confirm() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        final ThemeData theme = Theme.of(dialogContext);
        return AlertDialog(
          key: const Key('delete_account_dialog'),
          title: Text(l10n.account_delete_confirm_title),
          content: Text(l10n.account_delete_confirm_body),
          actions: <Widget>[
            TextButton(
              key: const Key('delete_account_cancel'),
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.common_actionCancel),
            ),
            TextButton(
              key: const Key('delete_account_confirm'),
              style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.account_delete_confirm_action),
            ),
          ],
        );
      },
    );
    return confirmed ?? false;
  }

  /// The user id inside a verified code's access token, or null when this build
  /// cannot read it. The tokens themselves are discarded: the deletion uses the
  /// session that is already open.
  String? _userIdOf(TokenPair tokens) {
    try {
      return TokenClaims.fromAccessToken(tokens.accessToken).userId;
    } on Object catch (error, stackTrace) {
      ref
          .read(loggerProvider)
          .log(
            LogLevel.warning,
            'the verified deletion code carried an unreadable token',
            error: error,
            stackTrace: stackTrace,
          );
      return null;
    }
  }

  String? _currentUserId() {
    return switch (ref.read(sessionStateProvider)) {
      SessionSignedIn(:final session) => session.userId,
      SessionExpired(:final session) => session.userId,
      SessionUnknown() || SessionSignedOut() => null,
    };
  }

  /// Editing the address starts a new code intent; the old code is not for it.
  void _resetCode() {
    if (!_codeSent) return;
    _ticker?.cancel();
    _ticker = null;
    _code.clear();
    setState(() {
      _codeSent = false;
      _verified = false;
      _confirmed = false;
      _codeError = null;
      _cooldownUntil = null;
      _limitedUntil = null;
      _limitCode = null;
    });
  }

  void _focusCode() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _codeFocus.requestFocus();
    });
  }

  int? _secondsLeft(DateTime? until) {
    if (until == null) return null;
    final int left = until.difference(ref.read(clockProvider).now()).inMilliseconds;
    if (left <= 0) return null;
    return (left / 1000).ceil();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (!mounted) return;
    final DateTime now = ref.read(clockProvider).now();
    final bool cooldownOver = _cooldownUntil == null || !_cooldownUntil!.isAfter(now);
    final bool limitOver = _limitedUntil == null || !_limitedUntil!.isAfter(now);
    if (cooldownOver && limitOver) {
      _ticker?.cancel();
      _ticker = null;
      setState(() {
        _cooldownUntil = null;
        _limitedUntil = null;
        _limitCode = null;
      });
      return;
    }
    setState(() {
      if (cooldownOver) _cooldownUntil = null;
      if (limitOver) {
        _limitedUntil = null;
        _limitCode = null;
      }
    });
  }
}
