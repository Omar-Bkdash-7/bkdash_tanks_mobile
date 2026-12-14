import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../auth/domain/email_rules.dart';
import '../../auth/presentation/otp_code_input.dart';
import '../application/delete_account_service.dart';
import 'delete_account_notices.dart';

/// The deletion form: the explanation, the address, the code and its actions.
///
/// It holds no state. The screen owns the controllers, the wait and the result
/// flags, and passes them in with the callbacks.
class DeleteAccountForm extends StatelessWidget {
  const DeleteAccountForm({
    super.key,
    required this.formKey,
    required this.email,
    required this.code,
    required this.codeFocus,
    required this.codeMaxLength,
    required this.blocked,
    required this.failure,
    required this.codeError,
    required this.cooldownSeconds,
    required this.limitedSeconds,
    required this.limitCode,
    required this.codeSent,
    required this.sending,
    required this.deleting,
    required this.verified,
    required this.onSendCode,
    required this.onSubmit,
    required this.onEmailChanged,
    required this.onCodeChanged,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController email;
  final TextEditingController code;
  final FocusNode codeFocus;
  final int codeMaxLength;
  final AccountDeleteBlocked? blocked;
  final AppFailure? failure;
  final String? codeError;

  /// The seconds left on the resend wait, or null when a resend is allowed.
  final int? cooldownSeconds;

  /// The seconds left on a 429 or lockout, or null when none applies.
  final int? limitedSeconds;

  /// The server's word for the wait (`otp_locked`, `rate_limited`), if any.
  final String? limitCode;

  final bool codeSent;
  final bool sending;
  final bool deleting;

  /// A code was verified for this signed-in user in this session.
  final bool verified;

  final VoidCallback onSendCode;
  final VoidCallback onSubmit;
  final VoidCallback onEmailChanged;
  final VoidCallback onCodeChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final int? limited = limitedSeconds;

    return Form(
      key: formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const DeleteAccountExplanation(),
          if (blocked != null) ...<Widget>[
            const SizedBox(height: BkdSpacing.md),
            DeleteAccountBlockedNotice(blocked: blocked!),
          ],
          if (failure != null) ...<Widget>[
            const SizedBox(height: BkdSpacing.md),
            DeleteAccountFailureNotice(
              failure: failure!,
              title: l10n.account_delete_error_title,
              body: l10n.account_delete_error_body,
            ),
          ],
          const SizedBox(height: BkdSpacing.lg),
          BkdTextField(
            key: const Key('delete_account_email'),
            controller: email,
            label: l10n.account_email,
            hint: l10n.auth_register_email_hint,
            helperText: l10n.account_delete_email_helper,
            keyboardType: TextInputType.emailAddress,
            textInputAction: codeSent ? TextInputAction.next : TextInputAction.done,
            autofillHints: const <String>[AutofillHints.email],
            autocorrect: false,
            enabled: !sending && !deleting,
            validator: (String? raw) => _validateEmail(l10n, raw),
            onChanged: (_) => onEmailChanged(),
            onSubmitted: (_) {
              if (!codeSent) onSendCode();
            },
          ),
          if (codeSent) ...<Widget>[
            const SizedBox(height: BkdSpacing.xs),
            Text(
              l10n.account_delete_code_for(email.text.trim()),
              key: const Key('delete_account_code_for'),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: BkdSpacing.md),
            Text(l10n.account_delete_code_intro, style: theme.textTheme.bodyMedium),
            const SizedBox(height: BkdSpacing.sm),
            BkdTextField(
              key: const Key('delete_account_code'),
              controller: code,
              focusNode: codeFocus,
              label: l10n.auth_otp_code_label,
              helperText: l10n.auth_otp_code_helper,
              errorText: codeError,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              autofillHints: const <String>[AutofillHints.oneTimeCode],
              autocorrect: false,
              enabled: !deleting,
              inputFormatters: <TextInputFormatter>[
                OtpCodeInputFormatter(),
                LengthLimitingTextInputFormatter(codeMaxLength),
              ],
              onChanged: (_) => onCodeChanged(),
              onSubmitted: (_) => onSubmit(),
            ),
            if (limited != null) ...<Widget>[
              const SizedBox(height: BkdSpacing.sm),
              Text(
                _limitText(l10n, limited),
                key: const Key('delete_account_limited'),
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error),
              ),
            ],
            TextButton(
              key: const Key('delete_account_resend'),
              onPressed: cooldownSeconds == null && limited == null && !deleting
                  ? onSendCode
                  : null,
              child: Text(_resendText(l10n)),
            ),
          ],
          const SizedBox(height: BkdSpacing.md),
          if (!codeSent)
            BkdButton(
              key: const Key('delete_account_send_code'),
              label: l10n.account_delete_send_code,
              icon: Icons.mark_email_read_outlined,
              expand: true,
              loading: sending,
              onPressed: sending || limited != null ? null : onSendCode,
            )
          else
            BkdButton(
              key: const Key('delete_account_submit'),
              label: verified && failure != null
                  ? l10n.account_delete_retry
                  : l10n.account_delete_submit,
              icon: Icons.delete_forever_outlined,
              variant: BkdButtonVariant.destructive,
              expand: true,
              loading: deleting,
              onPressed: sending || deleting ? null : onSubmit,
            ),
          // A first request can be refused before any code field is shown; the
          // wait still needs its sentence and its own key.
          if (!codeSent && limited != null) ...<Widget>[
            const SizedBox(height: BkdSpacing.sm),
            Text(
              _limitText(l10n, limited),
              key: const Key('delete_account_limited'),
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error),
            ),
          ],
        ],
      ),
    );
  }

  String _limitText(AppLocalizations l10n, int seconds) {
    return limitCode == 'otp_locked'
        ? l10n.auth_otp_locked(seconds)
        : l10n.auth_otp_rate_limited(seconds);
  }

  String _resendText(AppLocalizations l10n) {
    final int? seconds = cooldownSeconds;
    return seconds == null ? l10n.auth_otp_resend : l10n.auth_otp_resend_in(seconds);
  }

  String? _validateEmail(AppLocalizations l10n, String? raw) {
    return switch (EmailRules.problem(raw)) {
      null => null,
      EmailProblem.required => l10n.auth_register_email_required,
      EmailProblem.invalid => l10n.auth_register_email_invalid,
      EmailProblem.tooLong => l10n.auth_register_email_tooLong(EmailRules.maxLength),
    };
  }
}
