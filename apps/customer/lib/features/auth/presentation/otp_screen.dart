import 'dart:async';

import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/bootstrap.dart';
import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../application/last_email.dart';
import '../application/otp_service.dart';
import '../data/last_email_store.dart';
import '../domain/otp_code.dart';
import '../domain/otp_cooldown.dart';
import 'otp_code_input.dart';

/// The code step shared by registration and login.
///
/// The screen owns the code entry, the resend wait and the messages; the
/// [OtpService] owns the endpoints and the persisted cooldown. A request is
/// sent only when no active cooldown exists, so arriving from the login form
/// (which already requested one), from registration, from a deep link and from
/// a restarted process all behave the same.
class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final TextEditingController _code = TextEditingController();
  final FocusNode _codeFocus = FocusNode();

  Timer? _ticker;
  String _email = '';
  String? _codeError;
  String? _limitCode;
  DateTime? _cooldownUntil;
  DateTime? _limitedUntil;
  bool _initialised = false;
  bool _requesting = false;
  bool _verifying = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialised) return;
    _initialised = true;
    _email = GoRouterState.of(context).uri.queryParameters['email']?.trim() ?? '';
    if (_email.isNotEmpty) unawaited(_ensureCode());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _code.dispose();
    _codeFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_email.isEmpty) return const _MissingEmailScreen();

    final ThemeData theme = Theme.of(context);
    final int? configuredLength = ref
        .watch(bootstrapProvider)
        .requireValue
        .systemConfig
        .otpCodeLength;
    final int maxLength = configuredLength ?? OtpCodeRules.maxLength;
    final int? cooldownSeconds = _secondsLeft(_cooldownUntil);
    final int? limitedSeconds = _secondsLeft(_limitedUntil);
    final bool blocked = limitedSeconds != null;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.auth_otp_title)),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Icon(Icons.mark_email_read_outlined, size: 44, color: theme.colorScheme.primary),
                  const SizedBox(height: BkdSpacing.md),
                  Text(
                    l10n.auth_otp_for_email(_email),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: BkdSpacing.xs),
                  Text(
                    l10n.auth_otp_intro,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: BkdSpacing.lg),
                  AutofillGroup(
                    child: BkdTextField(
                      key: const Key('otp_code'),
                      controller: _code,
                      focusNode: _codeFocus,
                      label: l10n.auth_otp_code_label,
                      helperText: l10n.auth_otp_code_helper,
                      errorText: _codeError,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      autofillHints: const <String>[AutofillHints.oneTimeCode],
                      autocorrect: false,
                      enabled: !_verifying,
                      inputFormatters: <TextInputFormatter>[
                        OtpCodeInputFormatter(),
                        LengthLimitingTextInputFormatter(maxLength),
                      ],
                      onChanged: (String value) {
                        if (_codeError != null) setState(() => _codeError = null);
                        // Auto-submit only when the deployment publishes the
                        // length; without it, guessing would send a prefix.
                        if (configuredLength != null && value.length == configuredLength) {
                          unawaited(_verify());
                        }
                      },
                      onSubmitted: (_) => unawaited(_verify()),
                    ),
                  ),
                  if (limitedSeconds != null) ...<Widget>[
                    const SizedBox(height: BkdSpacing.md),
                    Text(
                      _limitCode == 'otp_locked'
                          ? l10n.auth_otp_locked(limitedSeconds)
                          : l10n.auth_otp_rate_limited(limitedSeconds),
                      key: const Key('otp_limited'),
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error),
                    ),
                  ],
                  const SizedBox(height: BkdSpacing.lg),
                  BkdButton(
                    key: const Key('otp_submit'),
                    label: l10n.auth_otp_submit,
                    expand: true,
                    loading: _verifying,
                    onPressed: blocked ? null : () => unawaited(_verify()),
                  ),
                  const SizedBox(height: BkdSpacing.xs),
                  TextButton(
                    key: const Key('otp_resend'),
                    onPressed: cooldownSeconds == null && !blocked && !_requesting
                        ? () => unawaited(_request())
                        : null,
                    child: Text(
                      cooldownSeconds == null
                          ? l10n.auth_otp_resend
                          : l10n.auth_otp_resend_in(cooldownSeconds),
                    ),
                  ),
                  TextButton(
                    key: const Key('otp_change_email'),
                    onPressed: _verifying ? null : _changeEmail,
                    child: Text(l10n.auth_otp_change_email),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Sends a code unless a persisted wait says one was already requested.
  Future<void> _ensureCode() async {
    final OtpService service = ref.read(otpServiceProvider);
    final OtpCooldown? active = await service.activeCooldown(_email);
    if (!mounted) return;
    if (active != null) {
      setState(() => _cooldownUntil = active.notBefore);
      _startTicker();
      _focusCode();
      return;
    }
    await _request();
  }

  Future<void> _request() async {
    if (_requesting || _email.isEmpty) return;
    setState(() => _requesting = true);

    final OtpRequestResult result = await ref.read(otpServiceProvider).request(_email);
    if (!mounted) return;
    setState(() => _requesting = false);

    switch (result) {
      case OtpCodeSent(:final cooldown):
        setState(() {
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
        BkdFailureBanner.show(context, failure, onRetry: _request);
    }
  }

  Future<void> _verify() async {
    if (_verifying || _secondsLeft(_limitedUntil) != null) return;
    FocusScope.of(context).unfocus();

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

    setState(() {
      _verifying = true;
      _codeError = null;
    });
    final OtpVerifyResult result = await ref
        .read(otpServiceProvider)
        .verify(email: _email, code: code);
    if (!mounted) return;
    setState(() => _verifying = false);

    switch (result) {
      case OtpVerified(:final TokenPair tokens):
        await _openSession(tokens);
      case OtpCodeRejected(:final attemptsLeft):
        _code.clear();
        setState(() {
          _codeError = attemptsLeft == null
              ? ErrorMessageResolver(l10n).forCode('invalid_code')
              : l10n.auth_otp_attempts_left(attemptsLeft);
        });
        _focusCode();
      case OtpVerifyLimited(:final failure):
        final Duration wait = failure.retryAfter <= Duration.zero
            ? const Duration(seconds: 1)
            : failure.retryAfter;
        setState(() {
          _limitedUntil = ref.read(clockProvider).now().add(wait);
          _limitCode = failure.businessCode;
        });
        _startTicker();
      case OtpVerifyFailed(:final failure):
        BkdFailureBanner.show(context, failure, onRetry: _verify);
    }
  }

  /// Opens the session; the router moves to the account gate from here.
  ///
  /// The address is remembered before the session changes, so a revocation
  /// later can pre-fill the login form: after [signIn] the router may already
  /// have replaced this screen, and the screen's `ref` must not be read then.
  Future<void> _openSession(TokenPair tokens) async {
    final LastEmailStore lastEmail = ref.read(lastEmailStoreProvider);
    final BkdashLogger logger = ref.read(loggerProvider);
    final SessionController controller = ref.read(authModuleProvider).controller;

    try {
      await lastEmail.write(_email);
    } on Object catch (error, stackTrace) {
      // A convenience record must not block the sign-in the code just earned.
      logger.log(
        LogLevel.warning,
        'the last email could not be stored',
        error: error,
        stackTrace: stackTrace,
      );
    }

    try {
      await controller.signIn(tokens);
    } on Object {
      if (!mounted) return;
      // The tokens were valid but the local keystore refused the write; there
      // is no session to continue with, so say so instead of staying silent.
      BkdFailureBanner.show(
        context,
        const UnknownFailure(message: 'the session could not be stored'),
      );
    }
  }

  void _focusCode() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _codeFocus.requestFocus();
    });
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

  int? _secondsLeft(DateTime? until) {
    if (until == null) return null;
    final int milliseconds = until.difference(ref.read(clockProvider).now()).inMilliseconds;
    if (milliseconds <= 0) return null;
    return (milliseconds / 1000).ceil();
  }

  void _changeEmail() {
    final String? from = AppRoutes.intendedTarget(
      GoRouterState.of(context).uri.queryParameters['from'],
    );
    context.go(AppRoutes.loginFor(_email, from: from));
  }
}

/// A deep link to `/otp` without the address the code belongs to.
class _MissingEmailScreen extends StatelessWidget {
  const _MissingEmailScreen();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.auth_otp_title)),
      body: BkdEmptyState(
        icon: Icons.alternate_email,
        message: l10n.auth_otp_missing_email,
        actionLabel: l10n.welcome_sign_in,
        onAction: () => context.go(AppRoutes.login),
      ),
    );
  }
}
