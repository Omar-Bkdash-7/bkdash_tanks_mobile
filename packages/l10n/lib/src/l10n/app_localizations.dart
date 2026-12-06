import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('ar'), Locale('en')];

  /// Application name, shown in the task switcher and the header.
  ///
  /// In ar, this message translates to:
  /// **'بكداش'**
  String get app_title;

  /// Retry button on a failed load.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get common_actionRetry;

  /// Cancel button, the safe choice in a dialog.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get common_actionCancel;

  /// Loading placeholder text.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحميل…'**
  String get common_loading;

  /// Empty list state.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد بيانات بعد'**
  String get common_empty;

  /// Offline banner.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالإنترنت'**
  String get common_offline;

  /// 403 state.
  ///
  /// In ar, this message translates to:
  /// **'لا تملك صلاحية لهذا الإجراء'**
  String get common_forbidden;

  /// Clear the search field.
  ///
  /// In ar, this message translates to:
  /// **'مسح'**
  String get common_actionClear;

  /// Search field placeholder.
  ///
  /// In ar, this message translates to:
  /// **'بحث'**
  String get common_searchHint;

  /// Placeholder for the typed reason in a destructive-action dialog.
  ///
  /// In ar, this message translates to:
  /// **'اكتب السبب'**
  String get common_reasonHint;

  /// Validation message when the typed reason is too short.
  ///
  /// In ar, this message translates to:
  /// **'اكتب سببًا من {min} أحرف على الأقل'**
  String common_reasonRequired(int min);

  /// Footer action for a paged list.
  ///
  /// In ar, this message translates to:
  /// **'تحميل المزيد'**
  String get common_loadMore;

  /// Footer note when a paged list has no more pages.
  ///
  /// In ar, this message translates to:
  /// **'لا مزيد من العناصر'**
  String get common_noMore;

  /// The next step shown in a 403 state.
  ///
  /// In ar, this message translates to:
  /// **'اطلب من المسؤول منحك الصلاحية'**
  String get common_askAdmin;

  /// Generic error headline.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ غير متوقع'**
  String get error_unexpected;

  /// Shown when the server sends an error code this build does not know.
  ///
  /// In ar, this message translates to:
  /// **'تعذر عرض هذه الرسالة، راجع الدعم'**
  String get error_unknownCode;

  /// The correlation id shown under an error message.
  ///
  /// In ar, this message translates to:
  /// **'رمز المتابعة: {code}'**
  String error_supportCode(String code);

  /// Shown for a network failure, before the user retries.
  ///
  /// In ar, this message translates to:
  /// **'تعذر الاتصال بالخادم'**
  String get error_network;

  /// Shown when the server did not answer in time.
  ///
  /// In ar, this message translates to:
  /// **'انتهت مهلة الاتصال، أعد المحاولة'**
  String get error_timeout;

  /// Shown when the session can no longer be refreshed.
  ///
  /// In ar, this message translates to:
  /// **'انتهت الجلسة، سجّل الدخول من جديد'**
  String get error_unauthorized;

  /// Shown when the server throttles the client.
  ///
  /// In ar, this message translates to:
  /// **'محاولات كثيرة، انتظر قليلاً'**
  String get error_rateLimited;

  /// Relative time under a minute.
  ///
  /// In ar, this message translates to:
  /// **'الآن'**
  String get time_justNow;

  /// Relative time in minutes; Arabic has six plural forms.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{الآن} one{قبل دقيقة} two{قبل دقيقتين} few{قبل {count} دقائق} many{قبل {count} دقيقة} other{قبل {count} دقيقة}}'**
  String time_minutesAgo(int count);

  /// Relative time in hours, only used under 24 hours.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{الآن} one{قبل ساعة} two{قبل ساعتين} few{قبل {count} ساعات} many{قبل {count} ساعة} other{قبل {count} ساعة}}'**
  String time_hoursAgo(int count);

  /// Relative day for an event exactly one business day ago.
  ///
  /// In ar, this message translates to:
  /// **'أمس'**
  String get time_yesterday;

  /// Screen title.
  ///
  /// In ar, this message translates to:
  /// **'تشخيص التطبيق'**
  String get diagnostics_title;

  /// Label of the app name, version and build.
  ///
  /// In ar, this message translates to:
  /// **'التطبيق'**
  String get diagnostics_app;

  /// Label of the deployment environment.
  ///
  /// In ar, this message translates to:
  /// **'البيئة'**
  String get diagnostics_environment;

  /// Label of the API origin.
  ///
  /// In ar, this message translates to:
  /// **'الخادم'**
  String get diagnostics_api;

  /// Label of the contract version.
  ///
  /// In ar, this message translates to:
  /// **'نسخة العقد'**
  String get diagnostics_config;

  /// Label of the last connectivity state.
  ///
  /// In ar, this message translates to:
  /// **'الاتصال'**
  String get diagnostics_connectivity;

  /// Label of the recent correlation ids.
  ///
  /// In ar, this message translates to:
  /// **'رموز الدعم'**
  String get diagnostics_supportCodes;

  /// Shown when no correlation id was recorded.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد رموز بعد'**
  String get diagnostics_noCodes;

  /// Button that shares the report.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة مع الدعم'**
  String get diagnostics_share;

  /// Label of the report creation time.
  ///
  /// In ar, this message translates to:
  /// **'وقت التوليد'**
  String get diagnostics_generated;

  /// Tooltip and label of the diagnostics action.
  ///
  /// In ar, this message translates to:
  /// **'تشخيص التطبيق'**
  String get diagnostics_action;

  /// Confirmation after the report is copied for support.
  ///
  /// In ar, this message translates to:
  /// **'تم نسخ التقرير'**
  String get diagnostics_copied;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
