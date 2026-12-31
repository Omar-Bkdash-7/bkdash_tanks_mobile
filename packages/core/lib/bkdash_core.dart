/// Primitives every Bkdash app and package shares.
///
/// Nothing here may import Flutter: `core` is plain Dart so it can be tested
/// without a widget binding and reused by a CLI or an isolate later.
library;

export 'src/cache/cache_cipher.dart';
export 'src/concurrency/debouncer.dart';
export 'src/config/app_config.dart';
export 'src/config/app_environment.dart';
export 'src/diagnostics/diagnostics_report.dart';
export 'src/failures/app_failure.dart';
export 'src/failures/field_errors.dart';
export 'src/ids/id_generator.dart';
export 'src/logging/log_level.dart';
export 'src/logging/log_redactor.dart';
export 'src/logging/logger.dart';
export 'src/paging/paged.dart';
export 'src/permissions/permission.dart';
export 'src/permissions/role.dart';
export 'src/phone/phone_rules.dart';
export 'src/time/business_date.dart';
export 'src/time/clock.dart';
export 'src/version/app_version.dart';
export 'src/version/update_policy.dart';
