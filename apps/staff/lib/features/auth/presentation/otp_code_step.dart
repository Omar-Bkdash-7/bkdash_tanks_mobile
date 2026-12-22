import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'otp_code_input.dart';

/// The code step's layout: the address, the field, the wait and the actions.
///
/// It holds no state. The screen passes the current values and the callbacks,
/// so the form has one reason to rebuild and can be laid out on its own.
class OtpCodeStep extends StatelessWidget {
  const OtpCodeStep({
    super.key,
    required this.email,
    required this.code,
    required this.codeFocus,
    required this.codeError,
    required this.maxLength,
    required this.cooldownSeconds,
    required this.limitedSeconds,
    required this.limitCode,
    required this.requesting,
    required this.verifying,
    required this.onCodeChanged,
    required this.onVerify,
    required this.onResend,
    required this.onChangeEmail,
  });

  final String email;
  final TextEditingController code;
  final FocusNode codeFocus;
  final String? codeError;
  final int maxLength;

  /// The seconds left on the resend wait, or null when a resend is allowed.
  final int? cooldownSeconds;

  /// The seconds left on a 429 or lockout, or null when none applies.
  final int? limitedSeconds;

  /// The server's word for the wait (`otp_locked`, `rate_limited`), if any.
  final String? limitCode;

  final bool requesting;
  final bool verifying;
  final ValueChanged<String> onCodeChanged;
  final VoidCallback onVerify;
  final VoidCallback onResend;
  final VoidCallback onChangeEmail;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final int? limited = limitedSeconds;
    final bool blocked = limited != null;
    final bool offline = BkdOfflineScope.of(context);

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
                  BkdIllustrationView(illustration: BkdIllustration.authOtp, height: 140),
                  const SizedBox(height: BkdSpacing.md),
                  Text(
                    l10n.auth_otp_for_email(email),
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
                  AutofillGroup(child: _codeField(l10n)),
                  if (limited != null) ...<Widget>[
                    const SizedBox(height: BkdSpacing.md),
                    Text(
                      limitCode == 'otp_locked'
                          ? l10n.auth_otp_locked(limited)
                          : l10n.auth_otp_rate_limited(limited),
                      key: const Key('otp_limited'),
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error),
                    ),
                  ],
                  const SizedBox(height: BkdSpacing.lg),
                  BkdButton(
                    key: const Key('otp_submit'),
                    label: l10n.auth_otp_submit,
                    expand: true,
                    loading: verifying,
                    onPressed: blocked || offline ? null : onVerify,
                  ),
                  if (offline) ...<Widget>[
                    const SizedBox(height: BkdSpacing.xs),
                    const BkdOfflineHint(),
                  ],
                  const SizedBox(height: BkdSpacing.xs),
                  TextButton(
                    key: const Key('otp_resend'),
                    onPressed: cooldownSeconds == null && !blocked && !requesting && !offline
                        ? onResend
                        : null,
                    child: Text(
                      cooldownSeconds == null
                          ? l10n.auth_otp_resend
                          : l10n.auth_otp_resend_in(cooldownSeconds!),
                    ),
                  ),
                  TextButton(
                    key: const Key('otp_change_email'),
                    onPressed: verifying ? null : onChangeEmail,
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

  Widget _codeField(AppLocalizations l10n) {
    return BkdTextField(
      key: const Key('otp_code'),
      controller: code,
      focusNode: codeFocus,
      label: l10n.auth_otp_code_label,
      helperText: l10n.auth_otp_code_helper,
      errorText: codeError,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.done,
      autofillHints: const <String>[AutofillHints.oneTimeCode],
      autocorrect: false,
      enabled: !verifying,
      inputFormatters: <TextInputFormatter>[
        OtpCodeInputFormatter(),
        LengthLimitingTextInputFormatter(maxLength),
      ],
      onChanged: onCodeChanged,
      onSubmitted: (_) => onVerify(),
    );
  }
}
