import 'package:bkdash_l10n/bkdash_l10n.dart';

import '../domain/email_rules.dart';

/// The localised sentence for an email rule problem, or null when accepted.
String? emailProblemText(AppLocalizations l10n, EmailProblem? problem) {
  return switch (problem) {
    null => null,
    EmailProblem.required => l10n.auth_register_email_required,
    EmailProblem.invalid => l10n.auth_register_email_invalid,
    EmailProblem.tooLong => l10n.auth_register_email_tooLong(EmailRules.maxLength),
  };
}
