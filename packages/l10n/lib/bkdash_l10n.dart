/// Arabic-first strings, formatters and the error-code message resolver.
///
/// The ARBs live in `lib/l10n` and are generated into `lib/src/l10n` by
/// `flutter gen-l10n` (see `l10n.yaml`); everything else here is hand-written
/// and deliberately independent of the platform's locale data, so the same
/// build renders the same number on every phone.
library;

export 'src/backend_error_codes.g.dart';
export 'src/errors/error_messages.dart';
export 'src/formatting/app_formatter.dart';
export 'src/formatting/bidi.dart';
export 'src/formatting/date_formatter.dart';
export 'src/formatting/factory_zone.dart';
export 'src/formatting/money_formatter.dart';
export 'src/formatting/numeral_system.dart';
export 'src/l10n/app_localizations.dart';
export 'src/pseudo_locale.dart';
