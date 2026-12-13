import 'dart:async';

import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/bootstrap.dart';
import '../../../app/providers.dart';
import '../../auth/application/last_email.dart';
import '../../auth/application/otp_service.dart';
import '../../auth/data/last_email_store.dart';
import '../../auth/domain/email_rules.dart';
import '../../auth/domain/otp_code.dart';
import '../../auth/domain/otp_cooldown.dart';
import '../../auth/presentation/otp_code_input.dart';
import '../application/account_controller.dart';
import '../application/delete_account_service.dart';
import '../domain/account_profile.dart';
import '../domain/account_state.dart';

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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final int? cooldownSeconds = _secondsLeft(_cooldownUntil);
    final int? limitedSeconds = _secondsLeft(_limitedUntil);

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
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _Explanation(l10n: l10n),
                    if (_blocked != null) ...<Widget>[
                      const SizedBox(height: BkdSpacing.md),
                      _BlockedNotice(blocked: _blocked!, l10n: l10n),
                    ],
                    if (_failure != null) ...<Widget>[
                      const SizedBox(height: BkdSpacing.md),
                      _FailureNotice(
                        failure: _failure!,
                        title: l10n.account_delete_error_title,
                        body: l10n.account_delete_error_body,
                      ),
                    ],
                    const SizedBox(height: BkdSpacing.lg),
                    BkdTextField(
                      key: const Key('delete_account_email'),
                      controller: _email,
                      label: l10n.account_email,
                      hint: l10n.auth_register_email_hint,
                      helperText: l10n.account_delete_email_helper,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: _codeSent ? TextInputAction.next : TextInputAction.done,
                      autofillHints: const <String>[AutofillHints.email],
                      autocorrect: false,
                      enabled: !_sending && !_deleting,
                      validator: _validateEmail,
                      onChanged: (_) => _resetCode(),
                      onSubmitted: (_) {
                        if (!_codeSent) unawaited(_sendCode());
                      },
                    ),
                    if (_codeSent) ...<Widget>[
                      const SizedBox(height: BkdSpacing.xs),
                      Text(
                        l10n.account_delete_code_for(_email.text.trim()),
                        key: const Key('delete_account_code_for'),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: BkdSpacing.md),
                      Text(l10n.account_delete_code_intro, style: theme.textTheme.bodyMedium),
                      const SizedBox(height: BkdSpacing.sm),
                      BkdTextField(
                        key: const Key('delete_account_code'),
                        controller: _code,
                        focusNode: _codeFocus,
                        label: l10n.auth_otp_code_label,
                        helperText: l10n.auth_otp_code_helper,
                        errorText: _codeError,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        autofillHints: const <String>[AutofillHints.oneTimeCode],
                        autocorrect: false,
                        enabled: !_deleting,
                        inputFormatters: <TextInputFormatter>[
                          OtpCodeInputFormatter(),
                          LengthLimitingTextInputFormatter(
                            ref.watch(bootstrapProvider).requireValue.systemConfig.otpCodeLength ??
                                OtpCodeRules.maxLength,
                          ),
                        ],
                        onChanged: (_) {
                          if (_codeError != null) setState(() => _codeError = null);
                        },
                        onSubmitted: (_) => unawaited(_submit()),
                      ),
                      if (limitedSeconds != null) ...<Widget>[
                        const SizedBox(height: BkdSpacing.sm),
                        Text(
                          _limitCode == 'otp_locked'
                              ? l10n.auth_otp_locked(limitedSeconds)
                              : l10n.auth_otp_rate_limited(limitedSeconds),
                          key: const Key('delete_account_limited'),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.error,
                          ),
                        ),
                      ],
                      TextButton(
                        key: const Key('delete_account_resend'),
                        onPressed: cooldownSeconds == null && limitedSeconds == null && !_deleting
                            ? () => unawaited(_sendCode())
                            : null,
                        child: Text(
                          cooldownSeconds == null
                              ? l10n.auth_otp_resend
                              : l10n.auth_otp_resend_in(cooldownSeconds),
                        ),
                      ),
                    ],
                    const SizedBox(height: BkdSpacing.md),
                    if (!_codeSent)
                      BkdButton(
                        key: const Key('delete_account_send_code'),
                        label: l10n.account_delete_send_code,
                        icon: Icons.mark_email_read_outlined,
                        expand: true,
                        loading: _sending,
                        onPressed: _sending || limitedSeconds != null
                            ? null
                            : () => unawaited(_sendCode()),
                      )
                    else
                      BkdButton(
                        key: const Key('delete_account_submit'),
                        label: _verified && _failure != null
                            ? l10n.account_delete_retry
                            : l10n.account_delete_submit,
                        icon: Icons.delete_forever_outlined,
                        variant: BkdButtonVariant.destructive,
                        expand: true,
                        loading: _deleting,
                        onPressed: _sending || _deleting ? null : () => unawaited(_submit()),
                      ),
                    // A first request can be refused before any code field is
                    // shown; the wait still needs its sentence and its own key.
                    if (!_codeSent && limitedSeconds != null) ...<Widget>[
                      const SizedBox(height: BkdSpacing.sm),
                      Text(
                        _limitCode == 'otp_locked'
                            ? l10n.auth_otp_locked(limitedSeconds)
                            : l10n.auth_otp_rate_limited(limitedSeconds),
                        key: const Key('delete_account_limited'),
                        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String? _validateEmail(String? raw) {
    final l10n = AppLocalizations.of(context);
    return switch (EmailRules.problem(raw)) {
      null => null,
      EmailProblem.required => l10n.auth_register_email_required,
      EmailProblem.invalid => l10n.auth_register_email_invalid,
      EmailProblem.tooLong => l10n.auth_register_email_tooLong(EmailRules.maxLength),
    };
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
            final String? verifiedUserId = _userIdOf(tokens);
            final String? currentUserId = _currentUserId();
            if (verifiedUserId == null ||
                currentUserId == null ||
                verifiedUserId != currentUserId) {
              setState(() {
                _deleting = false;
                _codeError = l10n.account_delete_other_account;
              });
              _focusCode();
              return;
            }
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

/// What deletion means, in the order a person needs it: what goes, what stays,
/// what ends, and when the factory will allow it.
class _Explanation extends StatelessWidget {
  const _Explanation({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return BkdCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l10n.account_delete_intro, style: theme.textTheme.titleSmall),
          const SizedBox(height: BkdSpacing.sm),
          _Bullet(text: l10n.account_delete_profile),
          _Bullet(text: l10n.account_delete_history),
          _Bullet(text: l10n.account_delete_sessions),
          const SizedBox(height: BkdSpacing.sm),
          Text(
            l10n.account_delete_conditions,
            key: const Key('delete_account_conditions'),
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Icon(Icons.circle, size: 6, color: theme.colorScheme.primary),
          ),
          const SizedBox(width: BkdSpacing.xs),
          Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

class _BlockedNotice extends StatelessWidget {
  const _BlockedNotice({required this.blocked, required this.l10n});

  final AccountDeleteBlocked blocked;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final (String title, String body) = switch (blocked.reason) {
      DeleteAccountBlock.balanceNotZero => (
        l10n.account_delete_balance_title,
        l10n.account_delete_balance_body,
      ),
      DeleteAccountBlock.openOrders => (
        l10n.account_delete_orders_title,
        l10n.account_delete_orders_body,
      ),
      DeleteAccountBlock.staffAccount => (
        l10n.account_delete_staff_title,
        l10n.account_delete_staff_body,
      ),
    };
    final String? code = blocked.correlationId;

    return Container(
      key: const Key('delete_account_blocked'),
      padding: const EdgeInsets.all(BkdSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer,
        borderRadius: BkdRadii.mdAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.block, color: theme.colorScheme.onErrorContainer),
              const SizedBox(width: BkdSpacing.xs),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onErrorContainer,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: BkdSpacing.xs),
          Text(
            body,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onErrorContainer),
          ),
          if (code != null) ...<Widget>[
            const SizedBox(height: BkdSpacing.xs),
            Text(
              l10n.error_supportCode(code),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onErrorContainer),
            ),
          ],
        ],
      ),
    );
  }
}

class _FailureNotice extends StatelessWidget {
  const _FailureNotice({required this.failure, required this.title, required this.body});

  final AppFailure failure;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String? code = failure.correlationId;

    return Container(
      key: const Key('delete_account_failure'),
      padding: const EdgeInsets.all(BkdSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer,
        borderRadius: BkdRadii.mdAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.error_outline, color: theme.colorScheme.onErrorContainer),
              const SizedBox(width: BkdSpacing.xs),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onErrorContainer,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: BkdSpacing.xs),
          Text(
            body,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onErrorContainer),
          ),
          if (code != null) ...<Widget>[
            const SizedBox(height: BkdSpacing.xs),
            Text(
              AppLocalizations.of(context).error_supportCode(code),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onErrorContainer),
            ),
          ],
        ],
      ),
    );
  }
}
