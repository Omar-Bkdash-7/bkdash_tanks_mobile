// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Bkdash';

  @override
  String get actionRetry => 'Retry';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get stateLoading => 'Loading…';

  @override
  String get stateEmpty => 'Nothing here yet';

  @override
  String get stateOffline => 'No internet connection';

  @override
  String get stateForbidden => 'You do not have permission for this action';

  @override
  String get errorUnexpected => 'Something went wrong';

  @override
  String get errorUnknownCode => 'This message cannot be shown, please contact support';

  @override
  String errorSupportCode(String code) {
    return 'Support code: $code';
  }

  @override
  String get errorNetwork => 'Could not reach the server';

  @override
  String get errorTimeout => 'The connection timed out, please retry';

  @override
  String get errorUnauthorized => 'Your session ended, please sign in again';

  @override
  String get errorRateLimited => 'Too many attempts, please wait';

  @override
  String get timeJustNow => 'just now';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
      zero: 'just now',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
      zero: 'just now',
    );
    return '$_temp0';
  }

  @override
  String get timeYesterday => 'yesterday';
}
