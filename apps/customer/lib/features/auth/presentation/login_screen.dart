import 'dart:async';

import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../application/last_email.dart';
import '../application/otp_service.dart';
import '../data/last_email_store.dart';
import '../domain/email_rules.dart';

/// The first step of the login map: an email, a neutral code request and the
/// shared code screen.
///
/// The request answer never says whether the address has an account (design/04,
/// anti-enumeration), so this screen always moves on unless the request itself
/// failed. A 429 keeps the person here with the server's `Retry-After` counted
/// down; an already-running cooldown goes straight to code entry, because the
/// code was requested by the previous visit or process.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();

  Timer? _timer;
  DateTime? _limitedUntil;
  bool _prefilled = false;
  bool _submitting = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_prefilled) return;
    _prefilled = true;
    final String? email = GoRouterState.of(context).uri.queryParameters['email'];
    if (email != null && email.isNotEmpty) {
      _email.text = email;
      return;
    }
    // A session that ended has no form left over, but the device remembers the
    // address it belonged to; ask for it without blocking the first frame.
    unawaited(_prefillLastEmail());
  }

  Future<void> _prefillLastEmail() async {
    final LastEmailStore store = ref.read(lastEmailStoreProvider);
    final BkdashLogger logger = ref.read(loggerProvider);
    final String? email;
    try {
      email = await store.read();
    } on Object catch (error, stackTrace) {
      logger.log(
        LogLevel.warning,
        'the last email could not be read',
        error: error,
        stackTrace: stackTrace,
      );
      return;
    }
    if (!mounted || email == null || _email.text.isNotEmpty) return;
    _email.text = email;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final int? limitedSeconds = _limitedSeconds;
    final SessionState session = ref.watch(sessionStateProvider);
    final SessionLostNotice? lost = switch (session) {
      SessionSignedOut(:final notice) => notice,
      _ => null,
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.auth_login_title)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: AutofillGroup(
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
                      BkdIllustrationView(illustration: BkdIllustration.authLogin, height: 140),
                      const SizedBox(height: BkdSpacing.md),
                      Text(
                        l10n.auth_login_intro,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (lost != null) ...<Widget>[
                        const SizedBox(height: BkdSpacing.md),
                        _SessionLostNotice(reason: lost.reason),
                      ],
                      const SizedBox(height: BkdSpacing.lg),
                      BkdTextField(
                        key: const Key('login_email'),
                        controller: _email,
                        label: l10n.auth_register_email,
                        hint: l10n.auth_register_email_hint,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        autofillHints: const <String>[AutofillHints.email],
                        autocorrect: false,
                        enabled: !_submitting,
                        validator: _validateEmail,
                        onSubmitted: (_) => _submit(),
                      ),
                      if (limitedSeconds != null) ...<Widget>[
                        const SizedBox(height: BkdSpacing.md),
                        Text(
                          l10n.auth_otp_rate_limited(limitedSeconds),
                          key: const Key('login_rate_limited'),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.error,
                          ),
                        ),
                      ],
                      const SizedBox(height: BkdSpacing.lg),
                      BkdButton(
                        key: const Key('login_submit'),
                        label: l10n.auth_login_submit,
                        expand: true,
                        loading: _submitting,
                        onPressed: limitedSeconds == null ? _submit : null,
                      ),
                      const SizedBox(height: BkdSpacing.sm),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          Text(l10n.auth_login_no_account, style: theme.textTheme.bodyMedium),
                          TextButton(
                            onPressed: _submitting ? null : _goToRegister,
                            child: Text(l10n.auth_register_title),
                          ),
                        ],
                      ),
                    ],
                  ),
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

  /// The seconds left on a 429, or null once the wait elapsed (or never began).
  int? get _limitedSeconds {
    final DateTime? until = _limitedUntil;
    if (until == null) return null;
    final int left = until.difference(ref.read(clockProvider).now()).inMilliseconds;
    if (left <= 0) return null;
    return (left / 1000).ceil();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final String email = _email.text.trim();
    final OtpService service = ref.read(otpServiceProvider);
    setState(() => _submitting = true);

    // A request made moments ago (this process or a previous one) is still on
    // the server's cooldown; asking again would only spend the route budget.
    if (await service.activeCooldown(email) != null) {
      if (!mounted) return;
      _openCode(email);
      return;
    }

    final OtpRequestResult result = await service.request(email);
    if (!mounted) return;
    setState(() => _submitting = false);

    switch (result) {
      case OtpCodeSent():
        _openCode(email);
      case OtpRequestLimited(:final RateLimitedFailure failure):
        _startLimit(failure.retryAfter);
      case OtpRequestFailed(:final failure):
        BkdFailureBanner.show(context, failure, onRetry: _submit);
    }
  }

  void _openCode(String email) {
    setState(() => _submitting = false);
    final String? from = AppRoutes.intendedTarget(
      GoRouterState.of(context).uri.queryParameters['from'],
    );
    context.go(AppRoutes.otpFor(email: email, from: from));
  }

  void _startLimit(Duration retryAfter) {
    _timer?.cancel();
    setState(() => _limitedUntil = retryAfter <= Duration.zero ? null : _after(retryAfter));
    if (_limitedUntil == null) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (!mounted) return;
    if (_limitedUntil == null || _limitedSeconds == null) {
      _timer?.cancel();
      _timer = null;
      setState(() => _limitedUntil = null);
      return;
    }
    setState(() {});
  }

  DateTime _after(Duration wait) => ref.read(clockProvider).now().add(wait);

  void _goToRegister() {
    final String? from = AppRoutes.intendedTarget(
      GoRouterState.of(context).uri.queryParameters['from'],
    );
    context.go(AppRoutes.withFrom(AppRoutes.register, from));
  }
}

/// Why the person is here instead of in the shell, in the app's own words.
///
/// The server's 401 body says only "invalid or revoked", so expiry and
/// revocation share one explanation; a local refusal (the store could not keep
/// the rotated pair) is the other. Neither shows a raw code.
class _SessionLostNotice extends StatelessWidget {
  const _SessionLostNotice({required this.reason});

  final SessionLostReason reason;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Container(
      key: const Key('login_session_lost'),
      padding: const EdgeInsets.all(BkdSpacing.sm),
      decoration: BoxDecoration(color: scheme.errorContainer, borderRadius: BkdRadii.mdAll),
      child: Row(
        children: <Widget>[
          Icon(Icons.lock_clock, color: scheme.onErrorContainer),
          const SizedBox(width: BkdSpacing.xs),
          Expanded(
            child: Text(switch (reason) {
              SessionLostReason.revoked => l10n.auth_session_revoked,
              SessionLostReason.refused => l10n.auth_session_refused,
            }, style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onErrorContainer)),
          ),
        ],
      ),
    );
  }
}
