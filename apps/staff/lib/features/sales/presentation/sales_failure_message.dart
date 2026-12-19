import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';

/// The message of a failed sales request: the server's own wording when it
/// carries one, or the generic unexpected error otherwise.
String salesFailureMessage(AppLocalizations l10n, Object failure) {
  return failure is AppFailure && failure.message != null
      ? failure.message!
      : l10n.error_unexpected;
}
