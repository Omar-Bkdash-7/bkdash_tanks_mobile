import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';

/// The localised message of [failure], without repeating its support code.
///
/// Screens that show the support code separately use this so the same failure
/// gets the same sentence everywhere.
String failureMessage(AppLocalizations l10n, AppFailure failure) {
  return ErrorMessageResolver(l10n).forFailure(failure, includeSupportCode: false);
}
