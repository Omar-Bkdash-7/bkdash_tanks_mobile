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

  /// No description provided for @common_exitTitle.
  ///
  /// In ar, this message translates to:
  /// **'الخروج من التطبيق؟'**
  String get common_exitTitle;

  /// No description provided for @common_exitBody.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد إغلاق التطبيق؟'**
  String get common_exitBody;

  /// No description provided for @common_exitConfirm.
  ///
  /// In ar, this message translates to:
  /// **'خروج'**
  String get common_exitConfirm;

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

  /// Shell banner shown while the device reports no connection.
  ///
  /// In ar, this message translates to:
  /// **'بلا اتصال — تُعرض البيانات المحفوظة'**
  String get offline_banner;

  /// Explains why an online-only action is disabled while offline.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج هذا الإجراء إلى اتصال بالإنترنت'**
  String get offline_actionDisabled;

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

  /// Bottom navigation label: the catalogue tab.
  ///
  /// In ar, this message translates to:
  /// **'الكتالوج'**
  String get nav_catalogue;

  /// Bottom navigation label: the orders tab.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات'**
  String get nav_orders;

  /// Bottom navigation label: the statement tab.
  ///
  /// In ar, this message translates to:
  /// **'كشف الحساب'**
  String get nav_statement;

  /// Bottom navigation label: the account tab.
  ///
  /// In ar, this message translates to:
  /// **'حسابي'**
  String get nav_account;

  /// Headline on the welcome screen before sign-in.
  ///
  /// In ar, this message translates to:
  /// **'اطلب من المصنع مباشرة'**
  String get welcome_headline;

  /// One-sentence explanation under the welcome headline.
  ///
  /// In ar, this message translates to:
  /// **'أسعارك، طلباتك، وكشف حسابك في مكان واحد.'**
  String get welcome_body;

  /// Primary action on the welcome screen.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get welcome_sign_in;

  /// Secondary action on the welcome screen for new customers.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حساب'**
  String get welcome_create_account;

  /// The Arabic language, named in its own script.
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get language_name_ar;

  /// The English language, named in its own script.
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get language_name_en;

  /// Position of the current onboarding page, read by a screen reader.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة {current} من {total}'**
  String onboarding_page_of(int current, int total);

  /// Skips the first-run introduction and opens Welcome.
  ///
  /// In ar, this message translates to:
  /// **'تخطي'**
  String get onboarding_skip;

  /// Moves to the next onboarding page.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get onboarding_next;

  /// Completes the first-run introduction and opens Welcome.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الآن'**
  String get onboarding_start;

  /// First onboarding page title: the customer's own priced catalogue.
  ///
  /// In ar, this message translates to:
  /// **'أسعار المصنع في متناول يدك'**
  String get onboarding_catalogue_title;

  /// First onboarding page explanation.
  ///
  /// In ar, this message translates to:
  /// **'اطّلع على الأصناف والأسعار المخصّصة لحسابك، مع توافر يحدّثه المصنع.'**
  String get onboarding_catalogue_body;

  /// Second onboarding page title: placing an order.
  ///
  /// In ar, this message translates to:
  /// **'اطلب بلمسات قليلة'**
  String get onboarding_orders_title;

  /// Second onboarding page explanation.
  ///
  /// In ar, this message translates to:
  /// **'جهّز طلبك، اختر الاستلام أو التوصيل، وتابع كل تغيير من الطلب حتى الفاتورة.'**
  String get onboarding_orders_body;

  /// Third onboarding page title: the account statement.
  ///
  /// In ar, this message translates to:
  /// **'كل طلب ودفعة بوضوح'**
  String get onboarding_statement_title;

  /// Third onboarding page explanation.
  ///
  /// In ar, this message translates to:
  /// **'رصيدك الجاري وفواتيرك ودفعاتك في كشف واحد يمكنك مشاركته عند الحاجة.'**
  String get onboarding_statement_body;

  /// One-line tagline under the brand mark on the splash screen.
  ///
  /// In ar, this message translates to:
  /// **'جملة من المصنع مباشرة، على هاتفك.'**
  String get splash_tagline;

  /// Link to the deployment's terms of use.
  ///
  /// In ar, this message translates to:
  /// **'شروط الاستخدام'**
  String get legal_terms_link;

  /// Link to the deployment's privacy policy.
  ///
  /// In ar, this message translates to:
  /// **'سياسة الخصوصية'**
  String get legal_privacy_link;

  /// Shown when the device has no browser to open a legal link.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر فتح الرابط'**
  String get legal_open_failed;

  /// Action that dials the deployment's support phone number.
  ///
  /// In ar, this message translates to:
  /// **'اتصل بالمصنع'**
  String get support_call_factory;

  /// Action that opens the mail app for the deployment's support address.
  ///
  /// In ar, this message translates to:
  /// **'راسل المصنع بالبريد'**
  String get support_email_factory;

  /// Shown when the device cannot dial or mail the configured support contact.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر فتح تطبيق التواصل'**
  String get support_open_failed;

  /// Shown while the bootstrap configuration and the session load.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التهيئة…'**
  String get startup_loading;

  /// Headline when the bootstrap configuration cannot be read.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تشغيل التطبيق'**
  String get startup_failed_title;

  /// Explanation under the startup failure headline.
  ///
  /// In ar, this message translates to:
  /// **'لم نتمكن من قراءة إعدادات الخدمة. تحقق من اتصالك ثم أعد المحاولة.'**
  String get startup_failed_body;

  /// Headline of the development-only server address field.
  ///
  /// In ar, this message translates to:
  /// **'عنوان الخادم'**
  String get startup_devServer_title;

  /// Explanation of why a development build may need another server address.
  ///
  /// In ar, this message translates to:
  /// **'هذا إصدار تطويري. إن لم يستطع الهاتف الوصول إلى عنوان الخدمة المضبوط في البناء، فأدخل عنوان جهاز التطوير على نفس شبكة Wi-Fi ثم أعد المحاولة.'**
  String get startup_devServer_body;

  /// Label of the development server URL field.
  ///
  /// In ar, this message translates to:
  /// **'رابط خدمة API'**
  String get startup_devServer_label;

  /// Button that applies the typed development server URL and retries.
  ///
  /// In ar, this message translates to:
  /// **'استخدام هذا الخادم'**
  String get startup_devServer_action;

  /// Validation message for a development server URL that cannot be parsed.
  ///
  /// In ar, this message translates to:
  /// **'أدخل عنواناً صالحاً مثل http://192.168.1.10:8081'**
  String get startup_devServer_invalid;

  /// Button that drops the saved development server URL.
  ///
  /// In ar, this message translates to:
  /// **'العودة إلى عنوان البناء'**
  String get startup_devServer_reset;

  /// Headline of the hard update gate.
  ///
  /// In ar, this message translates to:
  /// **'التحديث مطلوب'**
  String get update_required_title;

  /// Body of the hard update gate, naming the newest version.
  ///
  /// In ar, this message translates to:
  /// **'هذه النسخة لم تعد مدعومة. ثبّت النسخة {latest} للمتابعة.'**
  String update_required_body(String latest);

  /// Shows the running build on the update gate.
  ///
  /// In ar, this message translates to:
  /// **'نسختك الحالية: {current}'**
  String update_current_version(String current);

  /// Title of the login screen.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get auth_login_title;

  /// Title of the registration screen.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حساب'**
  String get auth_register_title;

  /// Intro on the email step of the login screen.
  ///
  /// In ar, this message translates to:
  /// **'أدخل بريدك الإلكتروني وسنرسل لك رمز الدخول.'**
  String get auth_login_intro;

  /// Requests a sign-in code for the entered email.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الرمز'**
  String get auth_login_submit;

  /// Prompt before the create-account link on the login screen.
  ///
  /// In ar, this message translates to:
  /// **'ليس لديك حساب؟'**
  String get auth_login_no_account;

  /// One-sentence explanation at the top of the registration form.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ حسابك لدى المصنع. سنرسل رمز تأكيد إلى بريدك الإلكتروني.'**
  String get auth_register_intro;

  /// Label of the registration email field.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get auth_register_email;

  /// Example address under the registration email field.
  ///
  /// In ar, this message translates to:
  /// **'you@example.com'**
  String get auth_register_email_hint;

  /// Validation message when the registration email is empty.
  ///
  /// In ar, this message translates to:
  /// **'أدخل بريدك الإلكتروني'**
  String get auth_register_email_required;

  /// Validation message for a malformed registration email.
  ///
  /// In ar, this message translates to:
  /// **'أدخل بريداً إلكترونياً صالحاً'**
  String get auth_register_email_invalid;

  /// Validation message for a registration email past the contract limit.
  ///
  /// In ar, this message translates to:
  /// **'استخدم بريداً إلكترونياً لا يتجاوز {max} حرفاً'**
  String auth_register_email_tooLong(int max);

  /// Label of the registration full-name field.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الكامل'**
  String get auth_register_full_name;

  /// Hint under the registration full-name field.
  ///
  /// In ar, this message translates to:
  /// **'كما يظهر في طلباتك'**
  String get auth_register_full_name_hint;

  /// Validation message when the registration full name is empty.
  ///
  /// In ar, this message translates to:
  /// **'أدخل اسمك الكامل'**
  String get auth_register_full_name_required;

  /// Message under the name field when the server refuses the name.
  ///
  /// In ar, this message translates to:
  /// **'تحقق من الاسم ثم أعد المحاولة'**
  String get auth_register_full_name_invalid;

  /// Validation message for a registration name past the contract limit.
  ///
  /// In ar, this message translates to:
  /// **'استخدم اسماً لا يتجاوز {max} حرفاً'**
  String auth_register_full_name_tooLong(int max);

  /// Label of the registration phone field.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف'**
  String get auth_register_phone;

  /// Example national number under the registration phone field.
  ///
  /// In ar, this message translates to:
  /// **'999 123 456'**
  String get auth_register_phone_hint;

  /// Validation message when the registration phone is empty.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقم هاتفك'**
  String get auth_register_phone_required;

  /// Validation message for a phone that cannot be read as E.164.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقم هاتف دولياً صالحاً'**
  String get auth_register_phone_invalid;

  /// Tooltip and label of the phone country picker.
  ///
  /// In ar, this message translates to:
  /// **'رمز الدولة'**
  String get auth_register_country;

  /// Hint of the country list's search field.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالاسم أو الرمز'**
  String get auth_register_country_search;

  /// No description provided for @phone_countryCode.
  ///
  /// In ar, this message translates to:
  /// **'رمز الدولة'**
  String get phone_countryCode;

  /// No description provided for @phone_number.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف'**
  String get phone_number;

  /// No description provided for @phone_required.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقم الهاتف'**
  String get phone_required;

  /// No description provided for @phone_invalid.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقم هاتف صالحاً للدولة المختارة'**
  String get phone_invalid;

  /// No description provided for @phone_countrySearch.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالاسم أو الرمز'**
  String get phone_countrySearch;

  /// Label of the account message-language choice.
  ///
  /// In ar, this message translates to:
  /// **'لغة الرسائل'**
  String get auth_register_locale;

  /// Explanation under the message-language choice.
  ///
  /// In ar, this message translates to:
  /// **'سنرسل رسائل حسابك بهذه اللغة.'**
  String get auth_register_locale_helper;

  /// Submits the registration form.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء الحساب'**
  String get auth_register_submit;

  /// Notice when the email or phone is already registered.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحساب موجود بالفعل.'**
  String get auth_register_existing;

  /// Footer prompt above the registration form's sign-in link.
  ///
  /// In ar, this message translates to:
  /// **'لديك حساب بالفعل؟'**
  String get auth_register_have_account;

  /// Sign-in link on the registration form.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get auth_register_sign_in;

  /// Title of the shared OTP screen.
  ///
  /// In ar, this message translates to:
  /// **'أدخل الرمز'**
  String get auth_otp_title;

  /// Names the address the sign-in code belongs to.
  ///
  /// In ar, this message translates to:
  /// **'رمز الدخول إلى {email}'**
  String auth_otp_for_email(String email);

  /// Explains which code the OTP screen expects.
  ///
  /// In ar, this message translates to:
  /// **'أدخل الرمز الذي أرسلناه إلى بريدك الإلكتروني.'**
  String get auth_otp_intro;

  /// Label of the one-time-code field.
  ///
  /// In ar, this message translates to:
  /// **'الرمز'**
  String get auth_otp_code_label;

  /// Helper under the code field; paste is supported.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك لصق الرمز من رسالة البريد الإلكتروني.'**
  String get auth_otp_code_helper;

  /// Validation when the code field is empty.
  ///
  /// In ar, this message translates to:
  /// **'أدخل الرمز من البريد الإلكتروني'**
  String get auth_otp_code_required;

  /// Validation when the code is outside the contract's length.
  ///
  /// In ar, this message translates to:
  /// **'أدخل الرمز المكوّن من 4 إلى 10 أرقام من البريد الإلكتروني'**
  String get auth_otp_code_invalid;

  /// Submits the code for verification.
  ///
  /// In ar, this message translates to:
  /// **'تحقق'**
  String get auth_otp_submit;

  /// Requests another code once the cooldown ended.
  ///
  /// In ar, this message translates to:
  /// **'إعادة إرسال الرمز'**
  String get auth_otp_resend;

  /// Resend button while the persisted cooldown is running.
  ///
  /// In ar, this message translates to:
  /// **'إعادة الإرسال بعد {seconds} ثانية'**
  String auth_otp_resend_in(int seconds);

  /// A 401 invalid_code refusal; the server counts the attempts left.
  ///
  /// In ar, this message translates to:
  /// **'الرمز غير صحيح. المحاولات المتبقية: {count}'**
  String auth_otp_attempts_left(int count);

  /// A 429 otp_locked lockout, counted down from Retry-After.
  ///
  /// In ar, this message translates to:
  /// **'محاولات غير صحيحة كثيرة. حاول مجدداً بعد {seconds} ثانية.'**
  String auth_otp_locked(int seconds);

  /// A 429 route budget, counted down from Retry-After.
  ///
  /// In ar, this message translates to:
  /// **'طلبات كثيرة جداً. حاول مجدداً بعد {seconds} ثانية.'**
  String auth_otp_rate_limited(int seconds);

  /// Returns to the login form to request a code for another address.
  ///
  /// In ar, this message translates to:
  /// **'استخدام بريد إلكتروني آخر'**
  String get auth_otp_change_email;

  /// Shown when the OTP route is opened without an email query.
  ///
  /// In ar, this message translates to:
  /// **'لا يحتوي هذا الرابط على بريد إلكتروني. ابدأ من صفحة تسجيل الدخول.'**
  String get auth_otp_missing_email;

  /// Login notice when the server refused the refresh token (expiry and revocation share the 401 body).
  ///
  /// In ar, this message translates to:
  /// **'انتهت جلستك أو أُلغيت. سجّل الدخول مجدداً للمتابعة.'**
  String get auth_session_revoked;

  /// Login notice when a rotated pair could not be stored or read locally.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الاحتفاظ بجلستك على هذا الجهاز. سجّل الدخول مجدداً للمتابعة.'**
  String get auth_session_refused;

  /// Headline while the customer account is being provisioned.
  ///
  /// In ar, this message translates to:
  /// **'نجهّز حسابك'**
  String get gate_preparing_title;

  /// Explanation while the account is provisioning.
  ///
  /// In ar, this message translates to:
  /// **'يستغرق هذا عادةً أقل من دقيقة. سننقلك تلقائياً عند الانتهاء.'**
  String get gate_preparing_body;

  /// Explanation when the bounded provisioning poll has given up.
  ///
  /// In ar, this message translates to:
  /// **'يستغرق هذا وقتاً أطول من المعتاد. أعد المحاولة بعد قليل.'**
  String get gate_preparing_timeout_body;

  /// Headline when the account awaits staff approval.
  ///
  /// In ar, this message translates to:
  /// **'حسابك قيد الموافقة'**
  String get gate_pending_title;

  /// Explanation for a pending account.
  ///
  /// In ar, this message translates to:
  /// **'راجع فريق المبيعات طلبك. سنفتح الطلبات بعد الموافقة.'**
  String get gate_pending_body;

  /// Headline for a blocked account.
  ///
  /// In ar, this message translates to:
  /// **'الحساب موقوف'**
  String get gate_blocked_title;

  /// Explanation for a blocked account.
  ///
  /// In ar, this message translates to:
  /// **'تواصل مع فريق المبيعات لمعرفة سبب الإيقاف.'**
  String get gate_blocked_body;

  /// Placeholder body on the catalogue tab until C1.
  ///
  /// In ar, this message translates to:
  /// **'ستظهر المنتجات وأسعارك هنا.'**
  String get catalogue_placeholder;

  /// Search field hint on the catalogue list.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالاسم أو رمز الصنف'**
  String get catalogue_searchHint;

  /// Title when the customer's price list has no rows.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أصناف بعد'**
  String get catalogue_emptyTitle;

  /// Body under the empty catalogue list.
  ///
  /// In ar, this message translates to:
  /// **'قائمة أسعارك فارغة حالياً. اسحب للتحديث.'**
  String get catalogue_emptyBody;

  /// Title when a catalogue search matches nothing.
  ///
  /// In ar, this message translates to:
  /// **'لا نتائج'**
  String get catalogue_noResultsTitle;

  /// Body when a catalogue search matches nothing.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد صنف يطابق «{query}».'**
  String catalogue_noResultsBody(String query);

  /// Availability badge with the quantity on hand.
  ///
  /// In ar, this message translates to:
  /// **'المتاح: {quantity}'**
  String catalogue_available(String quantity);

  /// Availability badge when nothing is available.
  ///
  /// In ar, this message translates to:
  /// **'غير متوفر'**
  String get catalogue_outOfStock;

  /// Availability badge when inventory does not know the item.
  ///
  /// In ar, this message translates to:
  /// **'التوفر غير معروف'**
  String get catalogue_availabilityUnknown;

  /// Tier hint under a catalogue row's price.
  ///
  /// In ar, this message translates to:
  /// **'يبدأ من {price}'**
  String catalogue_fromPrice(String price);

  /// Stamp showing when the catalogue rows were fetched.
  ///
  /// In ar, this message translates to:
  /// **'آخر تحديث {time}'**
  String catalogue_updatedAt(String time);

  /// One-line notice when a cached list could not revalidate.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر التحديث. تُعرض الأسعار المحفوظة.'**
  String get catalogue_refreshFailed;

  /// Heading of the item detail's tier table.
  ///
  /// In ar, this message translates to:
  /// **'أسعار الكمية'**
  String get catalogue_tierTitle;

  /// One tier row: the minimum quantity of the break.
  ///
  /// In ar, this message translates to:
  /// **'من {quantity}'**
  String catalogue_tierFrom(String quantity);

  /// Label of the quantity field on item detail.
  ///
  /// In ar, this message translates to:
  /// **'الكمية'**
  String get catalogue_quantity;

  /// Validation error for a quantity with more than three decimals.
  ///
  /// In ar, this message translates to:
  /// **'أدخل كمية بحد أقصى 3 منازل عشرية.'**
  String get catalogue_quantityInvalid;

  /// Tooltip of the item detail's minus button.
  ///
  /// In ar, this message translates to:
  /// **'إنقاص الكمية'**
  String get catalogue_decreaseQuantity;

  /// Tooltip of the item detail's plus button.
  ///
  /// In ar, this message translates to:
  /// **'زيادة الكمية'**
  String get catalogue_increaseQuantity;

  /// Label of the item detail's estimated line total.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي التقديري'**
  String get catalogue_estimate;

  /// Disclaimer under the estimated line total.
  ///
  /// In ar, this message translates to:
  /// **'يُثبّت المعمل السعر النهائي عند تنفيذ الطلب.'**
  String get catalogue_estimateNote;

  /// Primary action on item detail.
  ///
  /// In ar, this message translates to:
  /// **'أضف إلى السلة'**
  String get catalogue_addToCart;

  /// Confirmation after adding an item.
  ///
  /// In ar, this message translates to:
  /// **'أُضيف إلى السلة'**
  String get catalogue_addedToCart;

  /// Refusal when the cart already holds its 100-line cap.
  ///
  /// In ar, this message translates to:
  /// **'السلة ممتلئة.'**
  String get catalogue_cartFull;

  /// Refusal when the item has no available stock.
  ///
  /// In ar, this message translates to:
  /// **'هذا الصنف غير متوفر ولا يمكن إضافته إلى السلة.'**
  String get catalogue_cannotAddOutOfStock;

  /// Error when the requested quantity exceeds the stock available.
  ///
  /// In ar, this message translates to:
  /// **'المتاح فقط {quantity}.'**
  String catalogue_exceedsStock(String quantity);

  /// Label of the current unit price on item detail.
  ///
  /// In ar, this message translates to:
  /// **'سعر الوحدة'**
  String get catalogue_unitPrice;

  /// Shown when a detail deep link names an item the list cannot find.
  ///
  /// In ar, this message translates to:
  /// **'هذا الصنف لم يعد في قائمة أسعارك.'**
  String get catalogue_itemUnavailable;

  /// Label of the item's stock-keeping code.
  ///
  /// In ar, this message translates to:
  /// **'رمز الصنف'**
  String get catalogue_sku;

  /// Caption naming the price list the catalogue rows came from.
  ///
  /// In ar, this message translates to:
  /// **'قائمة الأسعار: {code}'**
  String catalogue_priceList(String code);

  /// Placeholder body on the orders tab until C2.
  ///
  /// In ar, this message translates to:
  /// **'ستظهر طلباتك هنا.'**
  String get orders_placeholder;

  /// Title of the statement tab and screen.
  ///
  /// In ar, this message translates to:
  /// **'كشف الحساب'**
  String get statement_title;

  /// Title of the statement error state.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل كشف الحساب'**
  String get statement_loadFailed;

  /// Label of the balance before the selected period.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد الافتتاحي'**
  String get statement_opening;

  /// Label of the balance after the selected period.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد الختامي'**
  String get statement_closing;

  /// Heading of the statement's entry list.
  ///
  /// In ar, this message translates to:
  /// **'الحركات'**
  String get statement_entries;

  /// Subtitle under the entries heading counting the rows in the period.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{لا توجد حركات} one{حركة واحدة} two{حركتان} few{{count} حركات} many{{count} حركة} other{{count} حركة}}'**
  String statement_entryCount(int count);

  /// Empty-range state title when the window has no ledger rows.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حركات في هذه الفترة'**
  String get statement_emptyTitle;

  /// Empty-range state hint; the balances above remain valid.
  ///
  /// In ar, this message translates to:
  /// **'جرّب فترة أخرى أو عملة أخرى، أو تحقق لاحقًا.'**
  String get statement_emptyBody;

  /// Label above the preset period chips.
  ///
  /// In ar, this message translates to:
  /// **'الفترة'**
  String get statement_period;

  /// Preset: the factory's current calendar month.
  ///
  /// In ar, this message translates to:
  /// **'هذا الشهر'**
  String get statement_thisMonth;

  /// Preset: the factory's today and the 29 days before it.
  ///
  /// In ar, this message translates to:
  /// **'آخر 30 يومًا'**
  String get statement_lastThirtyDays;

  /// Preset: the factory's today and the 89 days before it.
  ///
  /// In ar, this message translates to:
  /// **'آخر 90 يومًا'**
  String get statement_lastNinetyDays;

  /// Chip that opens the date-range picker.
  ///
  /// In ar, this message translates to:
  /// **'فترة مخصصة'**
  String get statement_customRange;

  /// Period label when the query has no bounds.
  ///
  /// In ar, this message translates to:
  /// **'كل الحركات'**
  String get statement_periodAll;

  /// Period label's end when the query is open-ended.
  ///
  /// In ar, this message translates to:
  /// **'حتى اليوم'**
  String get statement_untilToday;

  /// Period label with only a lower bound.
  ///
  /// In ar, this message translates to:
  /// **'من {start}'**
  String statement_periodFrom(String start);

  /// Period label with two business dates.
  ///
  /// In ar, this message translates to:
  /// **'من {start} إلى {end}'**
  String statement_periodRange(String start, String end);

  /// Prefix of the balance after each entry row.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد التراكمي'**
  String get statement_runningBalance;

  /// Neutral label for an entry type this build does not know.
  ///
  /// In ar, this message translates to:
  /// **'حركة أخرى'**
  String get statement_entryOther;

  /// Button that opens the share sheet with the server's CSV.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة CSV'**
  String get statement_shareCsv;

  /// Share-sheet subject naming the statement's currency.
  ///
  /// In ar, this message translates to:
  /// **'كشف الحساب ({currency})'**
  String statement_shareSubject(String currency);

  /// Snack bar when the CSV read or the share sheet failed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّرت مشاركة كشف الحساب. حاول مرة أخرى.'**
  String get statement_shareFailed;

  /// Label of the signed-in account id.
  ///
  /// In ar, this message translates to:
  /// **'معرّف الحساب'**
  String get account_user_id;

  /// Label of the signed-in account role.
  ///
  /// In ar, this message translates to:
  /// **'الدور'**
  String get account_role;

  /// Account action that opens the diagnostics screen.
  ///
  /// In ar, this message translates to:
  /// **'تشخيص التطبيق'**
  String get account_diagnostics;

  /// Account action that ends the session.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get account_sign_out;

  /// Title of the confirmation before the local session wipe.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج من هذا الحساب؟'**
  String get account_sign_out_confirm_title;

  /// Body of the sign-out confirmation: what the local wipe removes.
  ///
  /// In ar, this message translates to:
  /// **'ستنتهي الجلسة وتُحذف البيانات المحفوظة لهذا الحساب على هذا الجهاز.'**
  String get account_sign_out_confirm_body;

  /// Account action that opens the account-deletion flow.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحساب'**
  String get account_delete;

  /// Title of the account-deletion screen.
  ///
  /// In ar, this message translates to:
  /// **'حذف حسابك'**
  String get account_delete_title;

  /// Lead-in to the consequences of deleting the account.
  ///
  /// In ar, this message translates to:
  /// **'قبل المتابعة، هذا ما يعنيه حذف الحساب:'**
  String get account_delete_intro;

  /// Deletion consequence: the profile loses its identifiers.
  ///
  /// In ar, this message translates to:
  /// **'يُحذف اسمك وهاتفك وبريدك الإلكتروني وعنوانك من ملف العميل.'**
  String get account_delete_profile;

  /// Deletion consequence: financial documents are retained.
  ///
  /// In ar, this message translates to:
  /// **'تبقى الطلبات والفواتير والمدفوعات محفوظة كسجل مالي للمصنع.'**
  String get account_delete_history;

  /// Deletion consequence: every session is revoked.
  ///
  /// In ar, this message translates to:
  /// **'تنتهي كل الجلسات، بما فيها هذا الهاتف.'**
  String get account_delete_sessions;

  /// Explains the balance and open-order conditions before the attempt.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك حذف الحساب عندما لا يكون عليك أو لك رصيد، وعندما لا يكون هناك طلب قيد التنفيذ.'**
  String get account_delete_conditions;

  /// Title of the confirmation before the deletion call.
  ///
  /// In ar, this message translates to:
  /// **'حذف هذا الحساب نهائياً؟'**
  String get account_delete_confirm_title;

  /// Body of the deletion confirmation: permanence and the local sign-out.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن التراجع عن هذا الإجراء. يُخفى ملفك الشخصي وتُسجَّل خروجك من هذا الجهاز.'**
  String get account_delete_confirm_body;

  /// Destructive action of the deletion confirmation dialog.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحساب'**
  String get account_delete_confirm_action;

  /// Requests the re-authentication code for the deletion.
  ///
  /// In ar, this message translates to:
  /// **'إرسال رمز التأكيد'**
  String get account_delete_send_code;

  /// Names the address the deletion confirmation code belongs to.
  ///
  /// In ar, this message translates to:
  /// **'رمز تأكيد الحذف إلى {email}'**
  String account_delete_code_for(String email);

  /// Explains that the code proves ownership before deletion.
  ///
  /// In ar, this message translates to:
  /// **'أدخل الرمز الذي وصل إلى بريدك الإلكتروني لتأكيد أنك صاحب الحساب.'**
  String get account_delete_code_intro;

  /// Helper under the address field: the code goes to the sign-in address.
  ///
  /// In ar, this message translates to:
  /// **'استخدم البريد الإلكتروني الذي تسجل الدخول به.'**
  String get account_delete_email_helper;

  /// Verifies the code and deletes the account.
  ///
  /// In ar, this message translates to:
  /// **'حذف حسابي'**
  String get account_delete_submit;

  /// Retries the deletion request after an unexpected failure.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get account_delete_retry;

  /// Refusal headline for 409 balance_not_zero.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد غير مسدد'**
  String get account_delete_balance_title;

  /// Explains the 409 balance_not_zero refusal and the next step.
  ///
  /// In ar, this message translates to:
  /// **'لا يزال على الحساب رصيد بعملة واحدة على الأقل. سدده مع المصنع ثم أعد المحاولة.'**
  String get account_delete_balance_body;

  /// Refusal headline for 409 open_orders.
  ///
  /// In ar, this message translates to:
  /// **'هناك طلبات قيد التنفيذ'**
  String get account_delete_orders_title;

  /// Explains the 409 open_orders refusal and the next step.
  ///
  /// In ar, this message translates to:
  /// **'لا يزال أحد الطلبات قيد التنفيذ. انتظر انتهاءه أو ألغِه ثم أعد المحاولة.'**
  String get account_delete_orders_body;

  /// Refusal headline for 403 account_not_deletable.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن حذف هذا الحساب من هنا'**
  String get account_delete_staff_title;

  /// Explains the 403 account_not_deletable refusal.
  ///
  /// In ar, this message translates to:
  /// **'حسابات الموظفين والمشرفين يوقفها مسؤول المصنع.'**
  String get account_delete_staff_body;

  /// Refusal when the verified code belongs to a different user than the session.
  ///
  /// In ar, this message translates to:
  /// **'هذا الرمز يخص حساباً آخر. استخدم بريد الحساب الذي سجلت الدخول به.'**
  String get account_delete_other_account;

  /// Headline when the deletion request fails unexpectedly.
  ///
  /// In ar, this message translates to:
  /// **'لم يكتمل حذف الحساب'**
  String get account_delete_error_title;

  /// Explains an unexpected deletion failure and the next step.
  ///
  /// In ar, this message translates to:
  /// **'لم يكتمل الطلب. أعد المحاولة، وإذا استمرت المشكلة تواصل مع الدعم.'**
  String get account_delete_error_body;

  /// Headline when a deep link does not match a route.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة غير موجودة'**
  String get route_not_found_title;

  /// Explanation for an unknown route.
  ///
  /// In ar, this message translates to:
  /// **'الرابط الذي فتحته لا ينتمي إلى هذا التطبيق.'**
  String get route_not_found_body;

  /// Gate action that re-reads the account state now.
  ///
  /// In ar, this message translates to:
  /// **'إعادة الفحص'**
  String get gate_check_again;

  /// Headline when GET /me fails before the gate is known.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل حسابك'**
  String get account_load_failed_title;

  /// Explanation and next step when GET /me fails.
  ///
  /// In ar, this message translates to:
  /// **'تحقق من اتصالك ثم أعد المحاولة. إذا استمرت المشكلة تواصل مع الدعم.'**
  String get account_load_failed_body;

  /// Account action that opens the language and appearance settings.
  ///
  /// In ar, this message translates to:
  /// **'اللغة والمظهر'**
  String get account_settings;

  /// Label of the read-only sales customer number on the account screen.
  ///
  /// In ar, this message translates to:
  /// **'رمز العميل'**
  String get account_customer_code;

  /// Label of the read-only contact person on the account screen.
  ///
  /// In ar, this message translates to:
  /// **'جهة الاتصال'**
  String get account_contact_name;

  /// Label of the read-only customer phone on the account screen.
  ///
  /// In ar, this message translates to:
  /// **'الهاتف'**
  String get account_phone;

  /// Label of the read-only customer e-mail on the account screen.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get account_email;

  /// Label of the read-only customer address on the account screen.
  ///
  /// In ar, this message translates to:
  /// **'العنوان'**
  String get account_address;

  /// Label of the read-only customer city on the account screen.
  ///
  /// In ar, this message translates to:
  /// **'المدينة'**
  String get account_city;

  /// Heading of the account card with the factory's support contact and legal links.
  ///
  /// In ar, this message translates to:
  /// **'المساعدة والشروط'**
  String get account_help;

  /// Title of the settings screen.
  ///
  /// In ar, this message translates to:
  /// **'اللغة والمظهر'**
  String get settings_title;

  /// Section label of the language choice.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get settings_language;

  /// Explains that the first launch follows the device language.
  ///
  /// In ar, this message translates to:
  /// **'يبدأ التطبيق بلغة جهازك، ويمكنك اختيار لغة أخرى من هنا.'**
  String get settings_language_helper;

  /// Section label of the light/dark choice.
  ///
  /// In ar, this message translates to:
  /// **'المظهر'**
  String get settings_appearance;

  /// Explains what the System appearance option does.
  ///
  /// In ar, this message translates to:
  /// **'خيار «النظام» يتبع إعداد الفاتح أو الداكن في جهازك.'**
  String get settings_appearance_helper;

  /// Appearance option that follows the device.
  ///
  /// In ar, this message translates to:
  /// **'النظام'**
  String get settings_theme_system;

  /// Appearance option that forces the light palette.
  ///
  /// In ar, this message translates to:
  /// **'فاتح'**
  String get settings_theme_light;

  /// Appearance option that forces the dark palette.
  ///
  /// In ar, this message translates to:
  /// **'داكن'**
  String get settings_theme_dark;

  /// States the fixed digit rule; there is no digit setting.
  ///
  /// In ar, this message translates to:
  /// **'تُعرض الأرقام دائمًا بالأرقام اللاتينية (0-9) في كل اللغات.'**
  String get settings_numbers_note;

  /// Settings section that explains where the app's text size comes from.
  ///
  /// In ar, this message translates to:
  /// **'حجم النص'**
  String get settings_text_size;

  /// Explains that the app has no text-size slider of its own.
  ///
  /// In ar, this message translates to:
  /// **'يتبع حجم النص إعداد حجم النص في هاتفك. غيّره من إعدادات الهاتف.'**
  String get settings_text_size_helper;

  /// Live sample that scales with the device's text setting.
  ///
  /// In ar, this message translates to:
  /// **'معاينة: الطلبات والأسعار وكشف الحساب بهذا الحجم.'**
  String get settings_text_size_preview;

  /// Settings section for the device-credential lock.
  ///
  /// In ar, this message translates to:
  /// **'قفل التطبيق'**
  String get settings_app_lock;

  /// Explains what the app lock does.
  ///
  /// In ar, this message translates to:
  /// **'اطلب بصمة إصبعك أو وجهك أو قفل شاشة هاتفك عند العودة.'**
  String get settings_app_lock_helper;

  /// Switch that turns the app lock on or off.
  ///
  /// In ar, this message translates to:
  /// **'قفل التطبيق'**
  String get settings_app_lock_enabled;

  /// Explains that the lock uses the device credential.
  ///
  /// In ar, this message translates to:
  /// **'مفعّل افتراضيًا. يستخدم القفل قفل شاشة هاتفك.'**
  String get settings_app_lock_enabled_helper;

  /// Label of the background timeout choice.
  ///
  /// In ar, this message translates to:
  /// **'بعد مغادرة التطبيق'**
  String get settings_app_lock_background;

  /// Explains the background timeout.
  ///
  /// In ar, this message translates to:
  /// **'يُقفل التطبيق عند عودتك بعد هذه المدة.'**
  String get settings_app_lock_background_helper;

  /// Label of the foreground inactivity timeout choice.
  ///
  /// In ar, this message translates to:
  /// **'بعد عدم النشاط'**
  String get settings_app_lock_inactivity;

  /// Explains the inactivity timeout.
  ///
  /// In ar, this message translates to:
  /// **'يُقفل التطبيق عندما لا تُلمس الشاشة لهذه المدة.'**
  String get settings_app_lock_inactivity_helper;

  /// App-lock timeout that locks as soon as the app leaves the foreground.
  ///
  /// In ar, this message translates to:
  /// **'فورًا'**
  String get settings_app_lock_immediately;

  /// A timeout of this many minutes.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{0 دقيقة} one{دقيقة واحدة} two{دقيقتان} few{{count} دقائق} many{{count} دقيقة} other{{count} دقيقة}}'**
  String settings_app_lock_minutes(int count);

  /// Explains why a phone with no screen lock cannot use the feature.
  ///
  /// In ar, this message translates to:
  /// **'اضبط قفل شاشة على هاتفك لاستخدام قفل التطبيق.'**
  String get settings_app_lock_device_note;

  /// Title of the full-screen app lock.
  ///
  /// In ar, this message translates to:
  /// **'التطبيق مقفل'**
  String get staff_lock_title;

  /// Explains how to leave the app lock.
  ///
  /// In ar, this message translates to:
  /// **'افتح القفل بقفل شاشة هاتفك للمتابعة.'**
  String get staff_lock_body;

  /// Button that shows the device credential prompt.
  ///
  /// In ar, this message translates to:
  /// **'فتح القفل'**
  String get staff_lock_unlock;

  /// Reason the operating system shows in the credential prompt.
  ///
  /// In ar, this message translates to:
  /// **'فتح قفل تطبيق بكداش'**
  String get staff_lock_prompt_reason;

  /// Shown after a refused device credential.
  ///
  /// In ar, this message translates to:
  /// **'لم ينجح ذلك. حاول مرة أخرى.'**
  String get staff_lock_failed;

  /// Signs out from the app lock when the credential cannot be used.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get staff_lock_sign_out;

  /// Name of the staff app, shown in the title and the app bar.
  ///
  /// In ar, this message translates to:
  /// **'بكداش للموظفين'**
  String get staff_app_title;

  /// One-line staff tagline under the brand mark on the splash screen.
  ///
  /// In ar, this message translates to:
  /// **'أدر المصنع من هاتفك.'**
  String get staff_splash_tagline;

  /// Headline of the staff placeholder home until the dashboard lands.
  ///
  /// In ar, this message translates to:
  /// **'مساحة عمل الموظفين'**
  String get staff_home_heading;

  /// Explanation under the staff home headline.
  ///
  /// In ar, this message translates to:
  /// **'لوحة المتابعة والمبيعات والمخزون في مكان واحد.'**
  String get staff_home_subtitle;

  /// Label of the build environment on the staff home.
  ///
  /// In ar, this message translates to:
  /// **'البيئة'**
  String get staff_home_environment;

  /// Label of the API origin on the staff home.
  ///
  /// In ar, this message translates to:
  /// **'الخادم'**
  String get staff_home_origin;

  /// Title of the customers list in the sales module.
  ///
  /// In ar, this message translates to:
  /// **'العملاء'**
  String get customers_title;

  /// Placeholder of the customers list search field.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالاسم أو الرمز أو الهاتف'**
  String get customers_searchHint;

  /// Empty state title of the customers list.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد عملاء'**
  String get customers_empty;

  /// Empty state explanation of the customers list.
  ///
  /// In ar, this message translates to:
  /// **'غيّر البحث أو الفلاتر، أو أضف عميلاً جديداً.'**
  String get customers_emptyBody;

  /// Title of the customer detail while it is loading.
  ///
  /// In ar, this message translates to:
  /// **'بطاقة العميل'**
  String get customers_detailTitle;

  /// Customer label: the account code.
  ///
  /// In ar, this message translates to:
  /// **'الرمز'**
  String get customers_code;

  /// Customer label: the account kind.
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get customers_type;

  /// Customer label: the named contact person.
  ///
  /// In ar, this message translates to:
  /// **'جهة الاتصال'**
  String get customers_contact;

  /// Customer label: the phone number.
  ///
  /// In ar, this message translates to:
  /// **'الهاتف'**
  String get customers_phone;

  /// Customer label: the email address.
  ///
  /// In ar, this message translates to:
  /// **'البريد'**
  String get customers_email;

  /// Customer label: the city.
  ///
  /// In ar, this message translates to:
  /// **'المدينة'**
  String get customers_city;

  /// Customer label: the credit limit in the base currency.
  ///
  /// In ar, this message translates to:
  /// **'سقف الدين'**
  String get customers_creditLimit;

  /// Customer label: the payment terms.
  ///
  /// In ar, this message translates to:
  /// **'مهلة السداد'**
  String get customers_paymentTerms;

  /// Payment terms in days.
  ///
  /// In ar, this message translates to:
  /// **'{days} يوم'**
  String customers_paymentTermsDays(int days);

  /// Customer label: the tax number.
  ///
  /// In ar, this message translates to:
  /// **'الرقم الضريبي'**
  String get customers_taxNumber;

  /// Customer label: free-text notes.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات'**
  String get customers_notes;

  /// Heading of the customer detail's quick links.
  ///
  /// In ar, this message translates to:
  /// **'روابط سريعة'**
  String get customers_quickLinks;

  /// Quick link: the customer's orders.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات'**
  String get customers_openOrders;

  /// Quick link: the customer's invoices.
  ///
  /// In ar, this message translates to:
  /// **'الفواتير'**
  String get customers_openInvoices;

  /// Quick link: the customer's statement.
  ///
  /// In ar, this message translates to:
  /// **'كشف الحساب'**
  String get customers_openStatement;

  /// Shown on a customer that was merged into another record.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحساب مدموج في حساب آخر.'**
  String get customers_mergedNote;

  /// Customer type: wholesale.
  ///
  /// In ar, this message translates to:
  /// **'جملة'**
  String get customers_typeWholesale;

  /// Customer type: retail.
  ///
  /// In ar, this message translates to:
  /// **'مفرق'**
  String get customers_typeRetail;

  /// Customer type: walk-in.
  ///
  /// In ar, this message translates to:
  /// **'زائر'**
  String get customers_typeWalkIn;

  /// Customer status: pending approval.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار الموافقة'**
  String get customers_statusPending;

  /// Customer status: active.
  ///
  /// In ar, this message translates to:
  /// **'نشط'**
  String get customers_statusActive;

  /// Customer status: blocked.
  ///
  /// In ar, this message translates to:
  /// **'موقوف'**
  String get customers_statusBlocked;

  /// No description provided for @customers_statementTitle.
  ///
  /// In ar, this message translates to:
  /// **'كشف الحساب'**
  String get customers_statementTitle;

  /// No description provided for @customers_statementCurrency.
  ///
  /// In ar, this message translates to:
  /// **'العملة'**
  String get customers_statementCurrency;

  /// No description provided for @customers_statementThisMonth.
  ///
  /// In ar, this message translates to:
  /// **'هذا الشهر'**
  String get customers_statementThisMonth;

  /// No description provided for @customers_statementLastMonth.
  ///
  /// In ar, this message translates to:
  /// **'الشهر الماضي'**
  String get customers_statementLastMonth;

  /// No description provided for @customers_statementLastThirtyDays.
  ///
  /// In ar, this message translates to:
  /// **'30 يوماً'**
  String get customers_statementLastThirtyDays;

  /// No description provided for @customers_statementThisYear.
  ///
  /// In ar, this message translates to:
  /// **'هذه السنة'**
  String get customers_statementThisYear;

  /// No description provided for @customers_statementAllTime.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get customers_statementAllTime;

  /// No description provided for @customers_statementCustom.
  ///
  /// In ar, this message translates to:
  /// **'مخصص'**
  String get customers_statementCustom;

  /// No description provided for @customers_statementOpening.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد الافتتاحي'**
  String get customers_statementOpening;

  /// No description provided for @customers_statementClosing.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد الختامي'**
  String get customers_statementClosing;

  /// No description provided for @customers_statementEntries.
  ///
  /// In ar, this message translates to:
  /// **'الحركات'**
  String get customers_statementEntries;

  /// No description provided for @customers_statementEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا حركات في هذه الفترة.'**
  String get customers_statementEmpty;

  /// No description provided for @customers_statementShareCsv.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة CSV'**
  String get customers_statementShareCsv;

  /// No description provided for @customers_statementCsvCopied.
  ///
  /// In ar, this message translates to:
  /// **'تم نسخ CSV إلى الحافظة.'**
  String get customers_statementCsvCopied;

  /// No description provided for @customers_statementCsvFailed.
  ///
  /// In ar, this message translates to:
  /// **'لم يُحمّل CSV. حاول مرة أخرى.'**
  String get customers_statementCsvFailed;

  /// No description provided for @customers_entryOpening.
  ///
  /// In ar, this message translates to:
  /// **'رصيد افتتاحي'**
  String get customers_entryOpening;

  /// No description provided for @customers_entryInvoice.
  ///
  /// In ar, this message translates to:
  /// **'فاتورة'**
  String get customers_entryInvoice;

  /// No description provided for @customers_entryInvoiceCancel.
  ///
  /// In ar, this message translates to:
  /// **'فاتورة ملغاة'**
  String get customers_entryInvoiceCancel;

  /// No description provided for @customers_entryPayment.
  ///
  /// In ar, this message translates to:
  /// **'دفعة'**
  String get customers_entryPayment;

  /// No description provided for @customers_entryPaymentVoid.
  ///
  /// In ar, this message translates to:
  /// **'دفعة ملغاة'**
  String get customers_entryPaymentVoid;

  /// No description provided for @customers_entryReturnCredit.
  ///
  /// In ar, this message translates to:
  /// **'رصيد مرتجع'**
  String get customers_entryReturnCredit;

  /// No description provided for @customers_entryAdjustment.
  ///
  /// In ar, this message translates to:
  /// **'تسوية'**
  String get customers_entryAdjustment;

  /// No description provided for @customers_entryWriteOff.
  ///
  /// In ar, this message translates to:
  /// **'شطب'**
  String get customers_entryWriteOff;

  /// Customer status: merged into another record.
  ///
  /// In ar, this message translates to:
  /// **'مدموج'**
  String get customers_statusMerged;

  /// No description provided for @customers_name.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get customers_name;

  /// No description provided for @customers_address.
  ///
  /// In ar, this message translates to:
  /// **'العنوان'**
  String get customers_address;

  /// No description provided for @customers_new.
  ///
  /// In ar, this message translates to:
  /// **'عميل جديد'**
  String get customers_new;

  /// No description provided for @customers_edit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل العميل'**
  String get customers_edit;

  /// No description provided for @customers_save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get customers_save;

  /// No description provided for @customers_created.
  ///
  /// In ar, this message translates to:
  /// **'تم إنشاء العميل'**
  String get customers_created;

  /// No description provided for @customers_updated.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ العميل'**
  String get customers_updated;

  /// No description provided for @customers_fieldRequired.
  ///
  /// In ar, this message translates to:
  /// **'مطلوب'**
  String get customers_fieldRequired;

  /// No description provided for @customers_fieldCode.
  ///
  /// In ar, this message translates to:
  /// **'من 1 إلى 20 حرفاً أو رقماً أو نقطة أو شرطة'**
  String get customers_fieldCode;

  /// No description provided for @customers_fieldPhone.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج الهاتف 6 أرقام على الأقل'**
  String get customers_fieldPhone;

  /// No description provided for @customers_fieldEmail.
  ///
  /// In ar, this message translates to:
  /// **'أدخل بريداً إلكترونياً صالحاً'**
  String get customers_fieldEmail;

  /// No description provided for @customers_fieldAmount.
  ///
  /// In ar, this message translates to:
  /// **'حتى 16 رقماً ومنزلتين عشريتين'**
  String get customers_fieldAmount;

  /// No description provided for @customers_fieldTerms.
  ///
  /// In ar, this message translates to:
  /// **'أدخل من 0 إلى 365 يوماً'**
  String get customers_fieldTerms;

  /// No description provided for @customers_approve.
  ///
  /// In ar, this message translates to:
  /// **'موافقة'**
  String get customers_approve;

  /// No description provided for @customers_approveTitle.
  ///
  /// In ar, this message translates to:
  /// **'الموافقة على العميل'**
  String get customers_approveTitle;

  /// No description provided for @customers_approveBody.
  ///
  /// In ar, this message translates to:
  /// **'الموافقة تفتح حساب العميل في تطبيق العملاء.'**
  String get customers_approveBody;

  /// No description provided for @customers_approveLocale.
  ///
  /// In ar, this message translates to:
  /// **'لغة الحساب'**
  String get customers_approveLocale;

  /// No description provided for @customers_localeArabic.
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get customers_localeArabic;

  /// No description provided for @customers_localeEnglish.
  ///
  /// In ar, this message translates to:
  /// **'الإنجليزية'**
  String get customers_localeEnglish;

  /// No description provided for @customers_approved.
  ///
  /// In ar, this message translates to:
  /// **'تمت الموافقة على العميل'**
  String get customers_approved;

  /// No description provided for @customers_merge.
  ///
  /// In ar, this message translates to:
  /// **'دمج'**
  String get customers_merge;

  /// No description provided for @customers_mergeTitle.
  ///
  /// In ar, this message translates to:
  /// **'دمج هذا العميل'**
  String get customers_mergeTitle;

  /// No description provided for @customers_mergeBody.
  ///
  /// In ar, this message translates to:
  /// **'تنتقل المستندات والرصيد إلى العميل الباقي. لا يمكن التراجع عن ذلك.'**
  String get customers_mergeBody;

  /// No description provided for @customers_mergeSearch.
  ///
  /// In ar, this message translates to:
  /// **'العميل الباقي'**
  String get customers_mergeSearch;

  /// No description provided for @customers_mergeSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'الاسم أو الرمز أو الهاتف'**
  String get customers_mergeSearchHint;

  /// No description provided for @customers_mergeNoMatch.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد عميل للدمج فيه. ابحث مرة أخرى.'**
  String get customers_mergeNoMatch;

  /// No description provided for @customers_mergeConfirm.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الرمز {code} للتأكيد'**
  String customers_mergeConfirm(String code);

  /// No description provided for @customers_mergeCodeMismatch.
  ///
  /// In ar, this message translates to:
  /// **'الرمز غير مطابق'**
  String get customers_mergeCodeMismatch;

  /// No description provided for @customers_mergeAction.
  ///
  /// In ar, this message translates to:
  /// **'دمج الحسابين'**
  String get customers_mergeAction;

  /// No description provided for @customers_merged.
  ///
  /// In ar, this message translates to:
  /// **'تم دمج العميلين'**
  String get customers_merged;

  /// No description provided for @customers_openingBalance.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد الافتتاحي'**
  String get customers_openingBalance;

  /// No description provided for @customers_openingBalanceTitle.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد الافتتاحي'**
  String get customers_openingBalanceTitle;

  /// No description provided for @customers_openingBalanceBody.
  ///
  /// In ar, this message translates to:
  /// **'قيد افتتاحي واحد لكل عملة. المبلغ موقّع: الرقم الموجب هو ما على العميل.'**
  String get customers_openingBalanceBody;

  /// No description provided for @customers_openingAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get customers_openingAmount;

  /// No description provided for @customers_openingCurrency.
  ///
  /// In ar, this message translates to:
  /// **'العملة'**
  String get customers_openingCurrency;

  /// No description provided for @customers_openingDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ العمل'**
  String get customers_openingDate;

  /// No description provided for @customers_openingNote.
  ///
  /// In ar, this message translates to:
  /// **'السبب'**
  String get customers_openingNote;

  /// No description provided for @customers_openingAllowNonEmpty.
  ///
  /// In ar, this message translates to:
  /// **'الدفتر تحرك؛ أضف القيد مع ذلك'**
  String get customers_openingAllowNonEmpty;

  /// No description provided for @customers_openingAction.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الرصيد الافتتاحي'**
  String get customers_openingAction;

  /// No description provided for @customers_openingPosted.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل الرصيد الافتتاحي'**
  String get customers_openingPosted;

  /// No description provided for @invoices_title.
  ///
  /// In ar, this message translates to:
  /// **'الفواتير'**
  String get invoices_title;

  /// No description provided for @invoices_searchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالرقم أو العميل'**
  String get invoices_searchHint;

  /// No description provided for @invoices_empty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد فواتير'**
  String get invoices_empty;

  /// No description provided for @invoices_emptyBody.
  ///
  /// In ar, this message translates to:
  /// **'غيّر البحث أو الفلاتر، أو أضف فاتورة.'**
  String get invoices_emptyBody;

  /// No description provided for @invoices_new.
  ///
  /// In ar, this message translates to:
  /// **'فاتورة جديدة'**
  String get invoices_new;

  /// No description provided for @invoices_create.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء الفاتورة'**
  String get invoices_create;

  /// No description provided for @invoices_created.
  ///
  /// In ar, this message translates to:
  /// **'تم إنشاء الفاتورة كمسودة'**
  String get invoices_created;

  /// No description provided for @invoices_fromOrder.
  ///
  /// In ar, this message translates to:
  /// **'من الطلب'**
  String get invoices_fromOrder;

  /// No description provided for @invoices_customer.
  ///
  /// In ar, this message translates to:
  /// **'العميل'**
  String get invoices_customer;

  /// No description provided for @invoices_currency.
  ///
  /// In ar, this message translates to:
  /// **'العملة'**
  String get invoices_currency;

  /// No description provided for @invoices_rate.
  ///
  /// In ar, this message translates to:
  /// **'سعر الصرف'**
  String get invoices_rate;

  /// No description provided for @invoices_rateHint.
  ///
  /// In ar, this message translates to:
  /// **'وحدات العملة الأساسية لوحدة واحدة من هذه العملة'**
  String get invoices_rateHint;

  /// No description provided for @invoices_officialRate.
  ///
  /// In ar, this message translates to:
  /// **'السعر الرسمي: {rate}'**
  String invoices_officialRate(String rate);

  /// No description provided for @invoices_deliveryMethod.
  ///
  /// In ar, this message translates to:
  /// **'التسليم'**
  String get invoices_deliveryMethod;

  /// No description provided for @invoices_lines.
  ///
  /// In ar, this message translates to:
  /// **'البنود'**
  String get invoices_lines;

  /// No description provided for @invoices_manualPrice.
  ///
  /// In ar, this message translates to:
  /// **'سعر يدوي'**
  String get invoices_manualPrice;

  /// No description provided for @invoices_manualPriceHint.
  ///
  /// In ar, this message translates to:
  /// **'اتركه فارغاً لاستخدام قائمة أسعار العميل'**
  String get invoices_manualPriceHint;

  /// No description provided for @invoices_manualPriceReason.
  ///
  /// In ar, this message translates to:
  /// **'سبب السعر اليدوي'**
  String get invoices_manualPriceReason;

  /// No description provided for @invoices_manualPriceReasonRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب سبب السعر اليدوي'**
  String get invoices_manualPriceReasonRequired;

  /// No description provided for @invoices_totals.
  ///
  /// In ar, this message translates to:
  /// **'الإجماليات'**
  String get invoices_totals;

  /// No description provided for @invoices_subtotal.
  ///
  /// In ar, this message translates to:
  /// **'المجموع'**
  String get invoices_subtotal;

  /// No description provided for @invoices_discount.
  ///
  /// In ar, this message translates to:
  /// **'الخصم'**
  String get invoices_discount;

  /// No description provided for @invoices_tax.
  ///
  /// In ar, this message translates to:
  /// **'الضريبة'**
  String get invoices_tax;

  /// No description provided for @invoices_deliveryFee.
  ///
  /// In ar, this message translates to:
  /// **'أجرة التوصيل'**
  String get invoices_deliveryFee;

  /// No description provided for @invoices_total.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي'**
  String get invoices_total;

  /// No description provided for @invoices_totalBase.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي بالعملة الأساسية'**
  String get invoices_totalBase;

  /// No description provided for @invoices_paid.
  ///
  /// In ar, this message translates to:
  /// **'المدفوع'**
  String get invoices_paid;

  /// No description provided for @invoices_note.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة'**
  String get invoices_note;

  /// No description provided for @invoices_dueDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الاستحقاق'**
  String get invoices_dueDate;

  /// No description provided for @invoices_order.
  ///
  /// In ar, this message translates to:
  /// **'الطلب'**
  String get invoices_order;

  /// No description provided for @invoices_openOrder.
  ///
  /// In ar, this message translates to:
  /// **'فتح الطلب'**
  String get invoices_openOrder;

  /// No description provided for @invoices_statusDraft.
  ///
  /// In ar, this message translates to:
  /// **'مسودة'**
  String get invoices_statusDraft;

  /// No description provided for @invoices_statusConfirming.
  ///
  /// In ar, this message translates to:
  /// **'قيد التأكيد'**
  String get invoices_statusConfirming;

  /// No description provided for @invoices_statusConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'مؤكدة'**
  String get invoices_statusConfirmed;

  /// No description provided for @invoices_statusRejected.
  ///
  /// In ar, this message translates to:
  /// **'مرفوضة'**
  String get invoices_statusRejected;

  /// No description provided for @invoices_statusCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغاة'**
  String get invoices_statusCancelled;

  /// No description provided for @invoices_paymentUnpaid.
  ///
  /// In ar, this message translates to:
  /// **'غير مدفوعة'**
  String get invoices_paymentUnpaid;

  /// No description provided for @invoices_paymentPartial.
  ///
  /// In ar, this message translates to:
  /// **'مدفوعة جزئياً'**
  String get invoices_paymentPartial;

  /// No description provided for @invoices_paymentPaid.
  ///
  /// In ar, this message translates to:
  /// **'مدفوعة'**
  String get invoices_paymentPaid;

  /// No description provided for @invoices_deliveryNotRequired.
  ///
  /// In ar, this message translates to:
  /// **'بلا توصيل'**
  String get invoices_deliveryNotRequired;

  /// No description provided for @invoices_deliveryPending.
  ///
  /// In ar, this message translates to:
  /// **'التوصيل معلّق'**
  String get invoices_deliveryPending;

  /// No description provided for @invoices_deliveryDelivered.
  ///
  /// In ar, this message translates to:
  /// **'تم التسليم'**
  String get invoices_deliveryDelivered;

  /// No description provided for @invoices_draftNote.
  ///
  /// In ar, this message translates to:
  /// **'المسودة ليست ديناً بعد. التأكيد هو الخطوة التالية.'**
  String get invoices_draftNote;

  /// No description provided for @invoices_confirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الفاتورة'**
  String get invoices_confirm;

  /// No description provided for @invoices_confirming.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التأكيد. فحص المخزون يعمل.'**
  String get invoices_confirming;

  /// No description provided for @invoices_cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الفاتورة'**
  String get invoices_cancel;

  /// No description provided for @invoices_cancelBody.
  ///
  /// In ar, this message translates to:
  /// **'الإلغاء يعكس الدين ويعيد المخزون، ويُحفظ السبب.'**
  String get invoices_cancelBody;

  /// No description provided for @invoices_cancelled.
  ///
  /// In ar, this message translates to:
  /// **'تم إلغاء الفاتورة'**
  String get invoices_cancelled;

  /// No description provided for @invoices_creditOverride.
  ///
  /// In ar, this message translates to:
  /// **'تجاوز حد الائتمان'**
  String get invoices_creditOverride;

  /// No description provided for @invoices_creditOverrideHint.
  ///
  /// In ar, this message translates to:
  /// **'فقط عندما يوافق مدير على البيع.'**
  String get invoices_creditOverrideHint;

  /// No description provided for @invoices_rejectedHint.
  ///
  /// In ar, this message translates to:
  /// **'رفض فحص المخزون هذه الفاتورة.'**
  String get invoices_rejectedHint;

  /// No description provided for @invoices_rejectedFix.
  ///
  /// In ar, this message translates to:
  /// **'افحص المخزون أو سجّل دفعة أولاً، ثم أكّد مرة أخرى.'**
  String get invoices_rejectedFix;

  /// No description provided for @orders_title.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات'**
  String get orders_title;

  /// No description provided for @orders_searchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالرقم أو العميل'**
  String get orders_searchHint;

  /// No description provided for @orders_empty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طلبات'**
  String get orders_empty;

  /// No description provided for @orders_emptyBody.
  ///
  /// In ar, this message translates to:
  /// **'غيّر البحث أو الفلاتر، أو أضف طلباً.'**
  String get orders_emptyBody;

  /// No description provided for @orders_new.
  ///
  /// In ar, this message translates to:
  /// **'طلب جديد'**
  String get orders_new;

  /// No description provided for @orders_customer.
  ///
  /// In ar, this message translates to:
  /// **'العميل'**
  String get orders_customer;

  /// No description provided for @orders_statusDraft.
  ///
  /// In ar, this message translates to:
  /// **'مسودة'**
  String get orders_statusDraft;

  /// No description provided for @orders_statusRequested.
  ///
  /// In ar, this message translates to:
  /// **'مطلوب'**
  String get orders_statusRequested;

  /// No description provided for @orders_statusConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'مؤكد'**
  String get orders_statusConfirmed;

  /// No description provided for @orders_statusPartiallyInvoiced.
  ///
  /// In ar, this message translates to:
  /// **'مفوتر جزئياً'**
  String get orders_statusPartiallyInvoiced;

  /// No description provided for @orders_statusInvoiced.
  ///
  /// In ar, this message translates to:
  /// **'مفوتر'**
  String get orders_statusInvoiced;

  /// No description provided for @orders_statusCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغى'**
  String get orders_statusCancelled;

  /// No description provided for @orders_statusRejected.
  ///
  /// In ar, this message translates to:
  /// **'مرفوض'**
  String get orders_statusRejected;

  /// No description provided for @orders_sourceStaff.
  ///
  /// In ar, this message translates to:
  /// **'الموظفون'**
  String get orders_sourceStaff;

  /// No description provided for @orders_sourceCustomerApp.
  ///
  /// In ar, this message translates to:
  /// **'تطبيق العملاء'**
  String get orders_sourceCustomerApp;

  /// No description provided for @orders_customerAppFlag.
  ///
  /// In ar, this message translates to:
  /// **'من تطبيق العملاء'**
  String get orders_customerAppFlag;

  /// No description provided for @orders_reservation.
  ///
  /// In ar, this message translates to:
  /// **'المخزون'**
  String get orders_reservation;

  /// No description provided for @orders_reservationNotRequired.
  ///
  /// In ar, this message translates to:
  /// **'لا حاجة لفحص المخزون'**
  String get orders_reservationNotRequired;

  /// No description provided for @orders_reservationPending.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ فحص المخزون'**
  String get orders_reservationPending;

  /// No description provided for @orders_reservationApplied.
  ///
  /// In ar, this message translates to:
  /// **'تم حجز المخزون'**
  String get orders_reservationApplied;

  /// No description provided for @orders_reservationFailed.
  ///
  /// In ar, this message translates to:
  /// **'فشل فحص المخزون'**
  String get orders_reservationFailed;

  /// No description provided for @orders_reservationFailedHint.
  ///
  /// In ar, this message translates to:
  /// **'تواصل مع العميل وأعد المحاولة لاحقاً.'**
  String get orders_reservationFailedHint;

  /// No description provided for @orders_lines.
  ///
  /// In ar, this message translates to:
  /// **'البنود'**
  String get orders_lines;

  /// No description provided for @orders_lineCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{لا بنود} =1{بند واحد} =2{بندان} few{{count} بنود} many{{count} بنداً} other{{count} بند}}'**
  String orders_lineCount(int count);

  /// No description provided for @orders_item.
  ///
  /// In ar, this message translates to:
  /// **'المادة'**
  String get orders_item;

  /// No description provided for @orders_quantity.
  ///
  /// In ar, this message translates to:
  /// **'الكمية'**
  String get orders_quantity;

  /// No description provided for @orders_addLine.
  ///
  /// In ar, this message translates to:
  /// **'إضافة بند'**
  String get orders_addLine;

  /// No description provided for @orders_currency.
  ///
  /// In ar, this message translates to:
  /// **'العملة'**
  String get orders_currency;

  /// No description provided for @orders_deliveryMethod.
  ///
  /// In ar, this message translates to:
  /// **'التسليم'**
  String get orders_deliveryMethod;

  /// No description provided for @orders_pickup.
  ///
  /// In ar, this message translates to:
  /// **'استلام'**
  String get orders_pickup;

  /// No description provided for @orders_deliver.
  ///
  /// In ar, this message translates to:
  /// **'توصيل'**
  String get orders_deliver;

  /// No description provided for @orders_requestedFor.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ التسليم المطلوب'**
  String get orders_requestedFor;

  /// No description provided for @orders_orderDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الطلب'**
  String get orders_orderDate;

  /// No description provided for @orders_subtotal.
  ///
  /// In ar, this message translates to:
  /// **'المجموع'**
  String get orders_subtotal;

  /// No description provided for @orders_discount.
  ///
  /// In ar, this message translates to:
  /// **'الخصم'**
  String get orders_discount;

  /// No description provided for @orders_tax.
  ///
  /// In ar, this message translates to:
  /// **'الضريبة'**
  String get orders_tax;

  /// No description provided for @orders_deliveryFee.
  ///
  /// In ar, this message translates to:
  /// **'أجرة التوصيل'**
  String get orders_deliveryFee;

  /// No description provided for @orders_total.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي'**
  String get orders_total;

  /// No description provided for @orders_totalBase.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي بالعملة الأساسية'**
  String get orders_totalBase;

  /// No description provided for @orders_notes.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة العميل'**
  String get orders_notes;

  /// No description provided for @orders_internalNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة داخلية'**
  String get orders_internalNote;

  /// No description provided for @orders_confirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get orders_confirm;

  /// No description provided for @orders_reject.
  ///
  /// In ar, this message translates to:
  /// **'رفض'**
  String get orders_reject;

  /// No description provided for @orders_cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الطلب'**
  String get orders_cancel;

  /// No description provided for @orders_rejectBody.
  ///
  /// In ar, this message translates to:
  /// **'يرى العميل هذا السبب ويبقى على الطلب.'**
  String get orders_rejectBody;

  /// No description provided for @orders_cancelBody.
  ///
  /// In ar, this message translates to:
  /// **'الإلغاء يحرر حجز المخزون ويُحفظ السبب.'**
  String get orders_cancelBody;

  /// No description provided for @orders_confirmed.
  ///
  /// In ar, this message translates to:
  /// **'تم تأكيد الطلب'**
  String get orders_confirmed;

  /// No description provided for @orders_rejected.
  ///
  /// In ar, this message translates to:
  /// **'تم رفض الطلب'**
  String get orders_rejected;

  /// No description provided for @orders_cancelled.
  ///
  /// In ar, this message translates to:
  /// **'تم إلغاء الطلب'**
  String get orders_cancelled;

  /// No description provided for @orders_create.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء الطلب'**
  String get orders_create;

  /// No description provided for @orders_created.
  ///
  /// In ar, this message translates to:
  /// **'تم إنشاء الطلب كمسودة'**
  String get orders_created;

  /// No description provided for @orders_customerHint.
  ///
  /// In ar, this message translates to:
  /// **'الاسم أو الرمز أو الهاتف'**
  String get orders_customerHint;

  /// No description provided for @orders_noCustomer.
  ///
  /// In ar, this message translates to:
  /// **'اختر عميلاً'**
  String get orders_noCustomer;

  /// No description provided for @orders_noLines.
  ///
  /// In ar, this message translates to:
  /// **'أضف بنداً واحداً على الأقل'**
  String get orders_noLines;

  /// No description provided for @orders_fieldQty.
  ///
  /// In ar, this message translates to:
  /// **'أدخل كمية حتى 15 رقماً و3 منازل عشرية'**
  String get orders_fieldQty;

  /// No description provided for @priceLists_title.
  ///
  /// In ar, this message translates to:
  /// **'قوائم الأسعار'**
  String get priceLists_title;

  /// No description provided for @priceLists_searchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالرمز أو الاسم'**
  String get priceLists_searchHint;

  /// No description provided for @priceLists_empty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد قوائم أسعار'**
  String get priceLists_empty;

  /// No description provided for @priceLists_emptyBody.
  ///
  /// In ar, this message translates to:
  /// **'غيّر البحث، أو أضف قائمة أسعار.'**
  String get priceLists_emptyBody;

  /// No description provided for @priceLists_new.
  ///
  /// In ar, this message translates to:
  /// **'قائمة أسعار جديدة'**
  String get priceLists_new;

  /// No description provided for @priceLists_editList.
  ///
  /// In ar, this message translates to:
  /// **'تعديل قائمة الأسعار'**
  String get priceLists_editList;

  /// No description provided for @priceLists_code.
  ///
  /// In ar, this message translates to:
  /// **'الرمز'**
  String get priceLists_code;

  /// No description provided for @priceLists_name.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get priceLists_name;

  /// No description provided for @priceLists_default.
  ///
  /// In ar, this message translates to:
  /// **'افتراضية'**
  String get priceLists_default;

  /// No description provided for @priceLists_active.
  ///
  /// In ar, this message translates to:
  /// **'نشطة'**
  String get priceLists_active;

  /// No description provided for @priceLists_inactive.
  ///
  /// In ar, this message translates to:
  /// **'غير نشطة'**
  String get priceLists_inactive;

  /// No description provided for @priceLists_yes.
  ///
  /// In ar, this message translates to:
  /// **'نعم'**
  String get priceLists_yes;

  /// No description provided for @priceLists_no.
  ///
  /// In ar, this message translates to:
  /// **'لا'**
  String get priceLists_no;

  /// No description provided for @priceLists_save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get priceLists_save;

  /// No description provided for @priceLists_saved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ قائمة الأسعار'**
  String get priceLists_saved;

  /// No description provided for @priceLists_tiers.
  ///
  /// In ar, this message translates to:
  /// **'الشرائح'**
  String get priceLists_tiers;

  /// No description provided for @priceLists_noTiers.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد شرائح بعد'**
  String get priceLists_noTiers;

  /// No description provided for @priceLists_noTiersBody.
  ///
  /// In ar, this message translates to:
  /// **'أضف شريحة لتحديد سعر لمادة.'**
  String get priceLists_noTiersBody;

  /// No description provided for @priceLists_addTier.
  ///
  /// In ar, this message translates to:
  /// **'إضافة شريحة'**
  String get priceLists_addTier;

  /// No description provided for @priceLists_item.
  ///
  /// In ar, this message translates to:
  /// **'المادة'**
  String get priceLists_item;

  /// No description provided for @priceLists_itemHint.
  ///
  /// In ar, this message translates to:
  /// **'الرمز أو الاسم'**
  String get priceLists_itemHint;

  /// No description provided for @priceLists_noItem.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مادة'**
  String get priceLists_noItem;

  /// No description provided for @priceLists_minQty.
  ///
  /// In ar, this message translates to:
  /// **'من الكمية'**
  String get priceLists_minQty;

  /// No description provided for @priceLists_unitPrice.
  ///
  /// In ar, this message translates to:
  /// **'سعر الوحدة'**
  String get priceLists_unitPrice;

  /// No description provided for @priceLists_removeTier.
  ///
  /// In ar, this message translates to:
  /// **'حذف هذه الشريحة؟'**
  String get priceLists_removeTier;

  /// No description provided for @priceLists_remove.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get priceLists_remove;

  /// No description provided for @priceLists_tierSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ الشريحة'**
  String get priceLists_tierSaved;

  /// No description provided for @priceLists_tierRemoved.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف الشريحة'**
  String get priceLists_tierRemoved;

  /// No description provided for @priceLists_catalogueForbidden.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكنك قراءة دليل المواد، فالبحث عن المواد غير متاح.'**
  String get priceLists_catalogueForbidden;

  /// No description provided for @priceLists_fieldRequired.
  ///
  /// In ar, this message translates to:
  /// **'مطلوب'**
  String get priceLists_fieldRequired;

  /// No description provided for @priceLists_fieldCode.
  ///
  /// In ar, this message translates to:
  /// **'من 1 إلى 20 حرفاً أو رقماً أو نقطة أو شرطة'**
  String get priceLists_fieldCode;

  /// No description provided for @priceLists_fieldQty.
  ///
  /// In ar, this message translates to:
  /// **'حتى 15 رقماً و3 منازل عشرية'**
  String get priceLists_fieldQty;

  /// No description provided for @priceLists_fieldPrice.
  ///
  /// In ar, this message translates to:
  /// **'حتى 12 رقماً و6 منازل عشرية'**
  String get priceLists_fieldPrice;

  /// Heading of the live dashboard section on the staff home.
  ///
  /// In ar, this message translates to:
  /// **'لوحة المتابعة'**
  String get dashboard_title;

  /// The moment the dashboard figures were read.
  ///
  /// In ar, this message translates to:
  /// **'حتى {time}'**
  String dashboard_asOf(String time);

  /// One dashboard card whose service is down; the other cards stay.
  ///
  /// In ar, this message translates to:
  /// **'هذا القسم غير متاح مؤقتاً. أعد المحاولة بعد قليل.'**
  String get dashboard_partUnavailable;

  /// Dashboard card: what customers still owe.
  ///
  /// In ar, this message translates to:
  /// **'ذمم العملاء'**
  String get dashboard_receivables;

  /// Dashboard card: what suppliers are still owed.
  ///
  /// In ar, this message translates to:
  /// **'ذمم الموردين'**
  String get dashboard_payables;

  /// Dashboard card: the costed value of stock on hand.
  ///
  /// In ar, this message translates to:
  /// **'قيمة المخزون'**
  String get dashboard_stockValue;

  /// Dashboard card: cash across the accounts.
  ///
  /// In ar, this message translates to:
  /// **'النقد'**
  String get dashboard_cash;

  /// Dashboard card: today's invoiced revenue.
  ///
  /// In ar, this message translates to:
  /// **'مبيعات اليوم'**
  String get dashboard_todaySales;

  /// Receivables caption: how many customers owe money.
  ///
  /// In ar, this message translates to:
  /// **'العملاء: {count}'**
  String dashboard_customerCount(int count);

  /// Receivables caption: how many customers are over their credit limit.
  ///
  /// In ar, this message translates to:
  /// **'تجاوز الحد: {count}'**
  String dashboard_overLimit(int count);

  /// Stock caption: how many items the value covers.
  ///
  /// In ar, this message translates to:
  /// **'الأصناف: {count}'**
  String dashboard_itemCount(int count);

  /// Stock caption: how many items are at or below their minimum.
  ///
  /// In ar, this message translates to:
  /// **'تحت الحد: {count}'**
  String dashboard_lowStock(int count);

  /// Shown on the home when the account cannot read reports.
  ///
  /// In ar, this message translates to:
  /// **'لوحة المتابعة تحتاج صلاحية قراءة التقارير.'**
  String get dashboard_forbidden;

  /// Heading of the home action queue.
  ///
  /// In ar, this message translates to:
  /// **'قائمة العمل'**
  String get home_queue_title;

  /// Action queue row: requested orders.
  ///
  /// In ar, this message translates to:
  /// **'طلبات بانتظار التأكيد: {count}'**
  String home_queue_orders(int count);

  /// Action queue row: customers waiting for approval.
  ///
  /// In ar, this message translates to:
  /// **'عملاء بانتظار الموافقة: {count}'**
  String home_queue_customers(int count);

  /// Action queue row: invoice drafts.
  ///
  /// In ar, this message translates to:
  /// **'مسودات: {count}'**
  String home_queue_drafts(int count);

  /// Shown when every action queue count is zero.
  ///
  /// In ar, this message translates to:
  /// **'لا شيء ينتظرك الآن.'**
  String get home_queue_allClear;

  /// Shown when every action queue count failed to load.
  ///
  /// In ar, this message translates to:
  /// **'تعذر قراءة قائمة المهام.'**
  String get home_queue_unavailable;

  /// Heading of the home quick actions.
  ///
  /// In ar, this message translates to:
  /// **'إجراءات سريعة'**
  String get home_quick_title;

  /// Quick action: start a new invoice (sales:write).
  ///
  /// In ar, this message translates to:
  /// **'فاتورة جديدة'**
  String get home_quick_newInvoice;

  /// Quick action: record a customer payment (sales:pay).
  ///
  /// In ar, this message translates to:
  /// **'تسجيل دفعة'**
  String get home_quick_recordPayment;

  /// Quick action: a cash sale (sales:pay).
  ///
  /// In ar, this message translates to:
  /// **'بيع نقدي'**
  String get home_quick_cashSale;

  /// Quick action: check stock on hand (inventory:read).
  ///
  /// In ar, this message translates to:
  /// **'فحص المخزون'**
  String get home_quick_stockCheck;

  /// Quick action: record attendance (hr:write).
  ///
  /// In ar, this message translates to:
  /// **'الحضور'**
  String get home_quick_attendance;

  /// First staff onboarding page title: the dashboard.
  ///
  /// In ar, this message translates to:
  /// **'المصنع كله في لمحة'**
  String get staff_onboarding_dashboard_title;

  /// First staff onboarding page explanation.
  ///
  /// In ar, this message translates to:
  /// **'تابع مبيعات اليوم والطلبات وتقدّم الإنتاج فور تسجيل الدخول.'**
  String get staff_onboarding_dashboard_body;

  /// Second staff onboarding page title: sales and payments.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ الطلبات وسجّل الدفعات'**
  String get staff_onboarding_sales_title;

  /// Second staff onboarding page explanation.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ طلب العميل وأصدر الفاتورة وسجّل الدفعة في مسار واحد.'**
  String get staff_onboarding_sales_body;

  /// Third staff onboarding page title: inventory.
  ///
  /// In ar, this message translates to:
  /// **'مخزون يطابق الرفوف'**
  String get staff_onboarding_inventory_title;

  /// Third staff onboarding page explanation.
  ///
  /// In ar, this message translates to:
  /// **'تحقق من المتاح وسجّل الحركات وحضّر أوامر الإنتاج من القائمة نفسها.'**
  String get staff_onboarding_inventory_body;

  /// Returns to the staff home from an error or explanation screen.
  ///
  /// In ar, this message translates to:
  /// **'الذهاب إلى الرئيسية'**
  String get staff_action_go_home;

  /// Staff module label: the role-aware home.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get staff_module_home;

  /// Staff module label: customers, orders, invoices and payments.
  ///
  /// In ar, this message translates to:
  /// **'المبيعات'**
  String get staff_module_sales;

  /// Staff module label: items, stock and stocktake.
  ///
  /// In ar, this message translates to:
  /// **'المخزون'**
  String get staff_module_inventory;

  /// Staff module label: equipment, BOMs, runs and fuel.
  ///
  /// In ar, this message translates to:
  /// **'الإنتاج'**
  String get staff_module_production;

  /// Staff module label: suppliers and purchase invoices.
  ///
  /// In ar, this message translates to:
  /// **'المشتريات'**
  String get staff_module_procurement;

  /// Staff module label: workers, attendance and payroll.
  ///
  /// In ar, this message translates to:
  /// **'الموارد البشرية'**
  String get staff_module_hr;

  /// Staff module label: accounts, expenses, transfers and rates.
  ///
  /// In ar, this message translates to:
  /// **'المالية'**
  String get staff_module_finance;

  /// Staff module label: users and permissions.
  ///
  /// In ar, this message translates to:
  /// **'الإدارة'**
  String get staff_module_admin;

  /// Bottom navigation label for the secondary modules and settings.
  ///
  /// In ar, this message translates to:
  /// **'المزيد'**
  String get staff_module_more;

  /// Heading of the home screen's module cards.
  ///
  /// In ar, this message translates to:
  /// **'وحداتك'**
  String get staff_modules_title;

  /// Shown when the account has no module permission.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد وحدات مفعّلة لهذا الحساب بعد. اطلب من المسؤول منحك الوصول.'**
  String get staff_modules_empty;

  /// Placeholder body on a module whose feature screens are not built yet.
  ///
  /// In ar, this message translates to:
  /// **'وحدة {module} مرتبطة بسجل الصلاحيات، وتصل شاشاتها في مهمة لاحقة.'**
  String staff_module_placeholder_body(String module);

  /// Title of the More screen.
  ///
  /// In ar, this message translates to:
  /// **'المزيد'**
  String get staff_more_title;

  /// Opens language and appearance from More.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get staff_more_settings;

  /// Section label for the signed-in account on More.
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get staff_more_account;

  /// Ends the staff session.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get staff_sign_out;

  /// Title of the sign-out confirmation.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج؟'**
  String get staff_sign_out_confirm_title;

  /// Explains the consequence of signing out.
  ///
  /// In ar, this message translates to:
  /// **'ستحتاج إلى رمز بريد جديد لتسجيل الدخول مرة أخرى.'**
  String get staff_sign_out_confirm_body;

  /// Title when a route requires a permission the account lacks.
  ///
  /// In ar, this message translates to:
  /// **'الوصول مطلوب'**
  String get staff_not_allowed_title;

  /// Explains which module the account cannot open.
  ///
  /// In ar, this message translates to:
  /// **'لا يملك حسابك صلاحية فتح {module}. اطلب من المسؤول منحك الوصول.'**
  String staff_not_allowed_body(String module);

  /// Re-reads /auth/me after a permission may have been granted.
  ///
  /// In ar, this message translates to:
  /// **'تحقق مرة أخرى'**
  String get staff_not_allowed_retry;

  /// Title when a customer account signs in to the staff app.
  ///
  /// In ar, this message translates to:
  /// **'يلزم حساب موظف'**
  String get staff_only_title;

  /// Explains why a customer session cannot use the staff app.
  ///
  /// In ar, this message translates to:
  /// **'هذا حساب عميل. استخدم تطبيق بكداش للعملاء، أو سجّل الدخول بحساب موظف.'**
  String get staff_only_body;

  /// Title of the staff login screen.
  ///
  /// In ar, this message translates to:
  /// **'دخول الموظفين'**
  String get staff_login_title;

  /// Intro on the staff login screen.
  ///
  /// In ar, this message translates to:
  /// **'استخدم بريد العمل، وسنرسل لك رمز تسجيل الدخول.'**
  String get staff_login_intro;

  /// Hint above the module cards on the home screen.
  ///
  /// In ar, this message translates to:
  /// **'افتح وحدة'**
  String get staff_home_open_module;

  /// Shows the role of the signed-in account on More.
  ///
  /// In ar, this message translates to:
  /// **'مسجّل الدخول بصفتك {role}'**
  String staff_more_role(String role);

  /// Display name of the ADMIN role.
  ///
  /// In ar, this message translates to:
  /// **'مسؤول'**
  String get staff_role_admin;

  /// Display name of the STAFF role.
  ///
  /// In ar, this message translates to:
  /// **'موظف'**
  String get staff_role_staff;

  /// Display name of the CUSTOMER role.
  ///
  /// In ar, this message translates to:
  /// **'عميل'**
  String get staff_role_customer;

  /// Number of permissions the signed-in account holds.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{لا صلاحيات} one{صلاحية واحدة} other{{count} صلاحيات}}'**
  String staff_permission_count(int count);

  /// Processing banner while a document saga is running.
  ///
  /// In ar, this message translates to:
  /// **'المستند قيد المعالجة…'**
  String get document_processing;

  /// Processing banner after the 60 second polling cap.
  ///
  /// In ar, this message translates to:
  /// **'لا يزال قيد المعالجة؛ يستمر فحص الحالة في الخلفية.'**
  String get document_processingCapped;

  /// Processing banner when the status check failed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر فحص حالة المستند.'**
  String get document_processingFailed;

  /// Manual refresh action on the processing banner.
  ///
  /// In ar, this message translates to:
  /// **'تحقّق الآن'**
  String get document_actionCheckNow;

  /// Screen-reader label of the disabled document action bar while a saga is processing.
  ///
  /// In ar, this message translates to:
  /// **'الإجراءات غير متاحة أثناء معالجة المستند.'**
  String get document_actionsDisabled;

  /// Section title above a document's lines.
  ///
  /// In ar, this message translates to:
  /// **'البنود'**
  String get document_lines;

  /// Action that appends a line to a draft.
  ///
  /// In ar, this message translates to:
  /// **'إضافة بند'**
  String get document_addLine;

  /// Placeholder when a draft has no lines.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد بنود بعد'**
  String get document_noLines;

  /// Section title above a document's totals.
  ///
  /// In ar, this message translates to:
  /// **'الإجماليات'**
  String get document_totals;

  /// Accessibility state of a completed timeline step.
  ///
  /// In ar, this message translates to:
  /// **'مكتمل'**
  String get document_timelineDone;

  /// Accessibility state of the current timeline step.
  ///
  /// In ar, this message translates to:
  /// **'الحالية'**
  String get document_timelineCurrent;

  /// Accessibility state of a timeline step that has not happened yet.
  ///
  /// In ar, this message translates to:
  /// **'قيد الانتظار'**
  String get document_timelinePending;

  /// Title of the 409 version conflict sheet.
  ///
  /// In ar, this message translates to:
  /// **'تغيّر المستند'**
  String get document_conflictTitle;

  /// Explanation in the version conflict sheet.
  ///
  /// In ar, this message translates to:
  /// **'حفظ شخص آخر هذا المستند قبل حفظك. أعد تحميل نسخة الخادم ثم أعد تطبيق التعديلات التي ما زالت تنطبق.'**
  String get document_conflictBody;

  /// Label before the name of the account that saved the newer version.
  ///
  /// In ar, this message translates to:
  /// **'غيّره'**
  String get document_conflictChangedBy;

  /// Label before the server version in the conflict sheet.
  ///
  /// In ar, this message translates to:
  /// **'إصدار الخادم'**
  String get document_conflictVersion;

  /// Reload the server version and re-apply local edits.
  ///
  /// In ar, this message translates to:
  /// **'إعادة التحميل مع إبقاء تعديلاتي'**
  String get document_conflictReapply;

  /// Reload the server version and drop local edits.
  ///
  /// In ar, this message translates to:
  /// **'إعادة التحميل'**
  String get document_conflictReload;

  /// Dismiss the conflict sheet without reloading.
  ///
  /// In ar, this message translates to:
  /// **'متابعة التحرير'**
  String get document_conflictKeepEditing;

  /// Heading for local edits the conflict sheet can re-apply.
  ///
  /// In ar, this message translates to:
  /// **'تعديلات يمكن إعادة تطبيقها'**
  String get document_conflictLocalEdits;

  /// Heading for local edits that conflict with the server version.
  ///
  /// In ar, this message translates to:
  /// **'تعديلات لم تعد تنطبق'**
  String get document_conflictDroppedEdits;

  /// Title of the two-currency section.
  ///
  /// In ar, this message translates to:
  /// **'العملة وسعر الصرف'**
  String get document_moneySection;

  /// Label of the exchange-rate field.
  ///
  /// In ar, this message translates to:
  /// **'سعر الصرف'**
  String get document_rate;

  /// Shown when the account may not override the exchange rate.
  ///
  /// In ar, this message translates to:
  /// **'سعر الصرف محدّد من الخادم.'**
  String get document_rateLocked;

  /// Label of the base-currency equivalent total.
  ///
  /// In ar, this message translates to:
  /// **'المكافئ بالعملة الأساسية'**
  String get document_baseEquivalent;

  /// Non-blocking warning when the rate deviates from the official rate.
  ///
  /// In ar, this message translates to:
  /// **'السعر يختلف عن السعر الرسمي. تحقّق من المبلغ قبل التأكيد.'**
  String get document_deviationWarning;

  /// Title of the pending-submission tray.
  ///
  /// In ar, this message translates to:
  /// **'الإرسالات المعلّقة'**
  String get document_pendingTitle;

  /// Empty state of the pending-submission tray.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد إرسالات معلّقة.'**
  String get document_pendingEmpty;

  /// Check the server status of an unresolved submission.
  ///
  /// In ar, this message translates to:
  /// **'فحص الحالة'**
  String get document_pendingCheck;

  /// Retry an unresolved submission with its stored idempotency key.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة بالمفتاح نفسه'**
  String get document_pendingRetry;

  /// Remove an unresolved submission after its status was checked.
  ///
  /// In ar, this message translates to:
  /// **'تجاهل'**
  String get document_pendingDiscard;

  /// Explains why discard is disabled before a status check.
  ///
  /// In ar, this message translates to:
  /// **'افحص الحالة قبل التجاهل.'**
  String get document_pendingDiscardBlocked;

  /// Label before the time a pending submission was stored.
  ///
  /// In ar, this message translates to:
  /// **'حُفظ'**
  String get document_pendingCreated;

  /// Label before the stored idempotency key.
  ///
  /// In ar, this message translates to:
  /// **'المفتاح'**
  String get document_pendingKey;

  /// Status of a pending submission that a check marked resolved.
  ///
  /// In ar, this message translates to:
  /// **'تم التحقق'**
  String get document_pendingVerified;

  /// Status of a pending submission that has not been checked yet.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار التحقق'**
  String get document_pendingUnverified;

  /// Label of the pending check action while its status read is in flight.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ فحص الحالة…'**
  String get document_pendingChecking;

  /// Label of the item field in the line editor.
  ///
  /// In ar, this message translates to:
  /// **'الصنف'**
  String get document_lineItem;

  /// Placeholder of the line editor's item picker.
  ///
  /// In ar, this message translates to:
  /// **'اختر صنفاً'**
  String get document_lineChoose;

  /// Search field inside the item picker.
  ///
  /// In ar, this message translates to:
  /// **'ابحث في الأصناف'**
  String get document_lineSearch;

  /// Empty state of the item picker.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أصناف مطابقة.'**
  String get document_lineNoResults;

  /// Label of the quantity field in the line editor.
  ///
  /// In ar, this message translates to:
  /// **'الكمية'**
  String get document_lineQuantity;

  /// Label of the unit price field in the line editor.
  ///
  /// In ar, this message translates to:
  /// **'سعر الوحدة'**
  String get document_linePrice;

  /// Label of the computed line total.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي البند'**
  String get document_lineTotal;

  /// Removes a line from a draft.
  ///
  /// In ar, this message translates to:
  /// **'إزالة البند'**
  String get document_lineRemove;

  /// Validation error for a quantity with more than three decimals.
  ///
  /// In ar, this message translates to:
  /// **'الكمية تسمح بثلاث خانات عشرية كحد أقصى.'**
  String get document_lineQuantityInvalid;

  /// Validation error for an unreadable unit price.
  ///
  /// In ar, this message translates to:
  /// **'أدخل سعراً صالحاً.'**
  String get document_linePriceInvalid;

  /// Validation error when a line is incomplete.
  ///
  /// In ar, this message translates to:
  /// **'اختر صنفاً وأدخل الكمية والسعر.'**
  String get document_lineRequired;

  /// Label of the currency picker.
  ///
  /// In ar, this message translates to:
  /// **'العملة'**
  String get document_currency;

  /// Clears every selected filter chip.
  ///
  /// In ar, this message translates to:
  /// **'مسح الفلاتر'**
  String get document_clearFilters;

  /// Snackbar when a pending-submission status check fails.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر فحص الحالة. حاول مرة أخرى.'**
  String get document_pendingCheckFailed;

  /// Snackbar when retrying a pending submission fails.
  ///
  /// In ar, this message translates to:
  /// **'تعذّرت إعادة إرسال الطلب. مفتاحه ما زال محفوظاً.'**
  String get document_pendingRetryFailed;

  /// Snackbar after a verified submission is removed from the tray.
  ///
  /// In ar, this message translates to:
  /// **'تم تجاهل الإرسال.'**
  String get document_pendingDiscarded;

  /// Subtitle of the More tile that opens the pending-submission tray.
  ///
  /// In ar, this message translates to:
  /// **'إرسالات مالية غير محسومة'**
  String get staff_more_pendingSubtitle;

  /// Title of the sample screen that composes the document components.
  ///
  /// In ar, this message translates to:
  /// **'مجموعة المستندات'**
  String get staff_more_documentKit;

  /// App-bar title of the document component sample screen.
  ///
  /// In ar, this message translates to:
  /// **'مجموعة المستندات'**
  String get document_kit_title;

  /// Tab label of the sample document.
  ///
  /// In ar, this message translates to:
  /// **'مستند'**
  String get document_kit_tabDocument;

  /// Tab label of the sample paged list.
  ///
  /// In ar, this message translates to:
  /// **'القوائم'**
  String get document_kit_tabLists;

  /// Intro of the document component sample screen.
  ///
  /// In ar, this message translates to:
  /// **'شاشة تجريبية تجمع مكوّنات المستند.'**
  String get document_kit_intro;

  /// Status label of the sample draft document.
  ///
  /// In ar, this message translates to:
  /// **'مسودة'**
  String get document_kit_statusDraft;

  /// Status label of a confirmed sample document.
  ///
  /// In ar, this message translates to:
  /// **'مؤكد'**
  String get document_kit_statusConfirmed;

  /// Sample action that ends the simulated saga.
  ///
  /// In ar, this message translates to:
  /// **'إنهاء المعالجة'**
  String get document_kit_finish;

  /// Label before the sample document's customer.
  ///
  /// In ar, this message translates to:
  /// **'العميل'**
  String get document_kit_customer;

  /// Name of the sample document's customer.
  ///
  /// In ar, this message translates to:
  /// **'النور للتجارة'**
  String get document_kit_customerName;

  /// Name of a sample catalogue item.
  ///
  /// In ar, this message translates to:
  /// **'إسمنت ٥٠ كغ'**
  String get document_kit_itemCement;

  /// Name of a sample catalogue item.
  ///
  /// In ar, this message translates to:
  /// **'حديد تسليح ١٠ مم'**
  String get document_kit_itemSteel;

  /// Sample idempotent confirm action.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد المستند'**
  String get document_kit_confirm;

  /// Completed label of the sample confirm action.
  ///
  /// In ar, this message translates to:
  /// **'تم التأكيد'**
  String get document_kit_confirmed;

  /// Snackbar of the sample confirm that simulates a timeout.
  ///
  /// In ar, this message translates to:
  /// **'لم يستجب الخادم. المفتاح محفوظ، لذا إعادة المحاولة آمنة.'**
  String get document_kit_timeout;

  /// Sample action that opens the conflict sheet.
  ///
  /// In ar, this message translates to:
  /// **'عرض تعارض الإصدار'**
  String get document_kit_showConflict;

  /// Sample destructive action that asks for a reason.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء المسودة'**
  String get document_kit_void;

  /// Prompt of the sample destructive action's reason dialog.
  ///
  /// In ar, this message translates to:
  /// **'لماذا تُلغى هذه المسودة؟'**
  String get document_kit_voidReason;

  /// Snackbar after the sample reason dialog returns.
  ///
  /// In ar, this message translates to:
  /// **'أُلغيت المسودة.'**
  String get document_kit_voided;

  /// Heading of the sample paged list.
  ///
  /// In ar, this message translates to:
  /// **'المستندات الأخيرة'**
  String get document_kit_recent;

  /// Search hint of the sample paged list.
  ///
  /// In ar, this message translates to:
  /// **'ابحث في المستندات'**
  String get document_kit_search;

  /// Title of the pending submission the sample screen creates.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد INV-2026-000123'**
  String get document_kit_pendingSample;

  /// Subtitle of the pending submission the sample screen creates.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد انتهت مهلته'**
  String get document_kit_pendingSubtitle;

  /// Grand-total row of the sample document.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي'**
  String get document_kit_total;

  /// No description provided for @payments_title.
  ///
  /// In ar, this message translates to:
  /// **'الإيصالات'**
  String get payments_title;

  /// No description provided for @payments_empty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد إيصالات'**
  String get payments_empty;

  /// No description provided for @payments_emptyBody.
  ///
  /// In ar, this message translates to:
  /// **'تظهر الدفعات المسجلة هنا.'**
  String get payments_emptyBody;

  /// No description provided for @payments_new.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل دفعة'**
  String get payments_new;

  /// No description provided for @payments_customer.
  ///
  /// In ar, this message translates to:
  /// **'العميل'**
  String get payments_customer;

  /// No description provided for @payments_customerHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالاسم أو الرمز'**
  String get payments_customerHint;

  /// No description provided for @payments_noCustomer.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد عميل مطابق'**
  String get payments_noCustomer;

  /// No description provided for @payments_method.
  ///
  /// In ar, this message translates to:
  /// **'طريقة الدفع'**
  String get payments_method;

  /// No description provided for @payments_methodCash.
  ///
  /// In ar, this message translates to:
  /// **'نقدًا'**
  String get payments_methodCash;

  /// No description provided for @payments_methodBankTransfer.
  ///
  /// In ar, this message translates to:
  /// **'حوالة مصرفية'**
  String get payments_methodBankTransfer;

  /// No description provided for @payments_methodOther.
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get payments_methodOther;

  /// No description provided for @payments_tenderTitle.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ المستلم'**
  String get payments_tenderTitle;

  /// No description provided for @payments_tenderCurrency.
  ///
  /// In ar, this message translates to:
  /// **'عملة المبلغ المستلم'**
  String get payments_tenderCurrency;

  /// No description provided for @payments_tenderAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ المستلم'**
  String get payments_tenderAmount;

  /// No description provided for @payments_settleCurrency.
  ///
  /// In ar, this message translates to:
  /// **'عملة التسوية'**
  String get payments_settleCurrency;

  /// No description provided for @payments_settleAmount.
  ///
  /// In ar, this message translates to:
  /// **'مبلغ التسوية'**
  String get payments_settleAmount;

  /// No description provided for @payments_settleAmountHint.
  ///
  /// In ar, this message translates to:
  /// **'اتركه فارغًا لتسوية مبلغ الاستلام'**
  String get payments_settleAmountHint;

  /// No description provided for @payments_rate.
  ///
  /// In ar, this message translates to:
  /// **'سعر الصرف'**
  String get payments_rate;

  /// No description provided for @payments_rateHint.
  ///
  /// In ar, this message translates to:
  /// **'وحدات العملة الأساسية لوحدة من عملة التسوية'**
  String get payments_rateHint;

  /// No description provided for @payments_allocation.
  ///
  /// In ar, this message translates to:
  /// **'التخصيص'**
  String get payments_allocation;

  /// No description provided for @payments_allocationAuto.
  ///
  /// In ar, this message translates to:
  /// **'تلقائي'**
  String get payments_allocationAuto;

  /// No description provided for @payments_allocationManual.
  ///
  /// In ar, this message translates to:
  /// **'اختيار الفواتير'**
  String get payments_allocationManual;

  /// No description provided for @payments_allocationAutoHint.
  ///
  /// In ar, this message translates to:
  /// **'تسدد الخدمة أقدم الفواتير المفتوحة أولًا.'**
  String get payments_allocationAutoHint;

  /// No description provided for @payments_invoices.
  ///
  /// In ar, this message translates to:
  /// **'الفواتير المفتوحة'**
  String get payments_invoices;

  /// No description provided for @payments_noInvoices.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد فاتورة مفتوحة لهذا العميل'**
  String get payments_noInvoices;

  /// No description provided for @payments_allocateHint.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ المخصص لهذه الفاتورة'**
  String get payments_allocateHint;

  /// No description provided for @payments_preview.
  ///
  /// In ar, this message translates to:
  /// **'معاينة'**
  String get payments_preview;

  /// No description provided for @payments_previewTender.
  ///
  /// In ar, this message translates to:
  /// **'المستلم'**
  String get payments_previewTender;

  /// No description provided for @payments_previewSettle.
  ///
  /// In ar, this message translates to:
  /// **'التسوية'**
  String get payments_previewSettle;

  /// No description provided for @payments_previewRate.
  ///
  /// In ar, this message translates to:
  /// **'السعر'**
  String get payments_previewRate;

  /// No description provided for @payments_previewUnallocated.
  ///
  /// In ar, this message translates to:
  /// **'غير مخصص'**
  String get payments_previewUnallocated;

  /// No description provided for @payments_record.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدفعة'**
  String get payments_record;

  /// No description provided for @payments_recorded.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل الإيصال'**
  String get payments_recorded;

  /// No description provided for @payments_amountInvalid.
  ///
  /// In ar, this message translates to:
  /// **'أدخل مبلغًا صالحًا'**
  String get payments_amountInvalid;

  /// No description provided for @payments_rateInvalid.
  ///
  /// In ar, this message translates to:
  /// **'أدخل سعر صرف صالحًا'**
  String get payments_rateInvalid;

  /// No description provided for @payments_detailTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإيصال'**
  String get payments_detailTitle;

  /// No description provided for @payments_statusConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'مؤكد'**
  String get payments_statusConfirmed;

  /// No description provided for @payments_statusVoided.
  ///
  /// In ar, this message translates to:
  /// **'ملغى'**
  String get payments_statusVoided;

  /// No description provided for @payments_receiptNo.
  ///
  /// In ar, this message translates to:
  /// **'رقم الإيصال'**
  String get payments_receiptNo;

  /// No description provided for @payments_date.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ'**
  String get payments_date;

  /// No description provided for @payments_baseAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ بالعملة الأساسية'**
  String get payments_baseAmount;

  /// No description provided for @payments_unallocated.
  ///
  /// In ar, this message translates to:
  /// **'غير مخصص'**
  String get payments_unallocated;

  /// No description provided for @payments_allocations.
  ///
  /// In ar, this message translates to:
  /// **'التخصيصات'**
  String get payments_allocations;

  /// No description provided for @payments_allocationTo.
  ///
  /// In ar, this message translates to:
  /// **'الفاتورة {invoiceNo}'**
  String payments_allocationTo(String invoiceNo);

  /// No description provided for @payments_openInvoice.
  ///
  /// In ar, this message translates to:
  /// **'فتح الفاتورة'**
  String get payments_openInvoice;

  /// No description provided for @payments_receivedBy.
  ///
  /// In ar, this message translates to:
  /// **'استلمها'**
  String get payments_receivedBy;

  /// No description provided for @payments_reference.
  ///
  /// In ar, this message translates to:
  /// **'المرجع'**
  String get payments_reference;

  /// No description provided for @payments_note.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة'**
  String get payments_note;

  /// No description provided for @payments_void.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الإيصال'**
  String get payments_void;

  /// No description provided for @payments_voidBody.
  ///
  /// In ar, this message translates to:
  /// **'الإلغاء يعكس الإيصال ويحرر فواتيره. يُحفظ السبب.'**
  String get payments_voidBody;

  /// No description provided for @payments_voidConsequences.
  ///
  /// In ar, this message translates to:
  /// **'النتائج'**
  String get payments_voidConsequences;

  /// No description provided for @payments_voidConsequenceReversal.
  ///
  /// In ar, this message translates to:
  /// **'يُرجع قيد عكسي المبلغ.'**
  String get payments_voidConsequenceReversal;

  /// No description provided for @payments_voidConsequenceInvoices.
  ///
  /// In ar, this message translates to:
  /// **'تعود الفواتير مفتوحة.'**
  String get payments_voidConsequenceInvoices;

  /// No description provided for @payments_voided.
  ///
  /// In ar, this message translates to:
  /// **'تم إلغاء الإيصال'**
  String get payments_voided;

  /// No description provided for @payments_voidNotAllowed.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن إلغاء هذا الإيصال.'**
  String get payments_voidNotAllowed;

  /// No description provided for @payments_shareReceipt.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة الإيصال'**
  String get payments_shareReceipt;

  /// No description provided for @payments_amount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get payments_amount;

  /// No description provided for @payments_currency.
  ///
  /// In ar, this message translates to:
  /// **'العملة'**
  String get payments_currency;

  /// No description provided for @cashSale_title.
  ///
  /// In ar, this message translates to:
  /// **'بيع نقدي'**
  String get cashSale_title;

  /// No description provided for @cashSale_scanHint.
  ///
  /// In ar, this message translates to:
  /// **'امسح أو ابحث عن صنف'**
  String get cashSale_scanHint;

  /// No description provided for @cashSale_add.
  ///
  /// In ar, this message translates to:
  /// **'إضافة'**
  String get cashSale_add;

  /// No description provided for @cashSale_itemNotFound.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد صنف مطابق'**
  String get cashSale_itemNotFound;

  /// No description provided for @cashSale_items.
  ///
  /// In ar, this message translates to:
  /// **'الأصناف'**
  String get cashSale_items;

  /// No description provided for @cashSale_emptyItems.
  ///
  /// In ar, this message translates to:
  /// **'أضف صنفًا واحدًا على الأقل.'**
  String get cashSale_emptyItems;

  /// No description provided for @cashSale_quantity.
  ///
  /// In ar, this message translates to:
  /// **'الكمية'**
  String get cashSale_quantity;

  /// No description provided for @cashSale_remove.
  ///
  /// In ar, this message translates to:
  /// **'إزالة'**
  String get cashSale_remove;

  /// No description provided for @cashSale_total.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي'**
  String get cashSale_total;

  /// No description provided for @cashSale_totalBase.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي بالعملة الأساسية'**
  String get cashSale_totalBase;

  /// No description provided for @cashSale_currency.
  ///
  /// In ar, this message translates to:
  /// **'عملة البيع'**
  String get cashSale_currency;

  /// No description provided for @cashSale_rate.
  ///
  /// In ar, this message translates to:
  /// **'سعر الصرف'**
  String get cashSale_rate;

  /// No description provided for @cashSale_tenderCurrency.
  ///
  /// In ar, this message translates to:
  /// **'الدفع بعملة'**
  String get cashSale_tenderCurrency;

  /// No description provided for @cashSale_tenderAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ المستلم'**
  String get cashSale_tenderAmount;

  /// No description provided for @cashSale_change.
  ///
  /// In ar, this message translates to:
  /// **'الباقي'**
  String get cashSale_change;

  /// No description provided for @cashSale_changeShort.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ أقل من الإجمالي.'**
  String get cashSale_changeShort;

  /// No description provided for @cashSale_confirm.
  ///
  /// In ar, this message translates to:
  /// **'تثبيت البيع'**
  String get cashSale_confirm;

  /// No description provided for @cashSale_posted.
  ///
  /// In ar, this message translates to:
  /// **'تم تثبيت البيع'**
  String get cashSale_posted;

  /// No description provided for @cashSale_newSale.
  ///
  /// In ar, this message translates to:
  /// **'بيع جديد'**
  String get cashSale_newSale;

  /// No description provided for @cashSale_receipt.
  ///
  /// In ar, this message translates to:
  /// **'الإيصال'**
  String get cashSale_receipt;

  /// No description provided for @cashSale_customer.
  ///
  /// In ar, this message translates to:
  /// **'العميل'**
  String get cashSale_customer;

  /// No description provided for @cashSale_customerRequired.
  ///
  /// In ar, this message translates to:
  /// **'اختر عميلًا'**
  String get cashSale_customerRequired;

  /// No description provided for @cashSale_quantityInvalid.
  ///
  /// In ar, this message translates to:
  /// **'أدخل كمية صالحة'**
  String get cashSale_quantityInvalid;

  /// No description provided for @returns_title.
  ///
  /// In ar, this message translates to:
  /// **'المرتجعات'**
  String get returns_title;

  /// No description provided for @returns_empty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مرتجعات'**
  String get returns_empty;

  /// No description provided for @returns_emptyBody.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ مرتجعًا من فاتورة.'**
  String get returns_emptyBody;

  /// No description provided for @returns_new.
  ///
  /// In ar, this message translates to:
  /// **'مرتجع جديد'**
  String get returns_new;

  /// No description provided for @returns_invoice.
  ///
  /// In ar, this message translates to:
  /// **'الفاتورة'**
  String get returns_invoice;

  /// No description provided for @returns_invoiceHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن فاتورة برقمها'**
  String get returns_invoiceHint;

  /// No description provided for @returns_noInvoice.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد فاتورة مطابقة'**
  String get returns_noInvoice;

  /// No description provided for @returns_customer.
  ///
  /// In ar, this message translates to:
  /// **'العميل'**
  String get returns_customer;

  /// No description provided for @returns_reason.
  ///
  /// In ar, this message translates to:
  /// **'السبب'**
  String get returns_reason;

  /// No description provided for @returns_reasonRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب سبب الإرجاع'**
  String get returns_reasonRequired;

  /// No description provided for @returns_lines.
  ///
  /// In ar, this message translates to:
  /// **'البنود المرتجعة'**
  String get returns_lines;

  /// No description provided for @returns_quantity.
  ///
  /// In ar, this message translates to:
  /// **'الكمية'**
  String get returns_quantity;

  /// No description provided for @returns_remaining.
  ///
  /// In ar, this message translates to:
  /// **'قابل للإرجاع: {qty}'**
  String returns_remaining(String qty);

  /// No description provided for @returns_condition.
  ///
  /// In ar, this message translates to:
  /// **'الحالة'**
  String get returns_condition;

  /// No description provided for @returns_conditionRestock.
  ///
  /// In ar, this message translates to:
  /// **'إلى المخزون'**
  String get returns_conditionRestock;

  /// No description provided for @returns_conditionScrap.
  ///
  /// In ar, this message translates to:
  /// **'تالف'**
  String get returns_conditionScrap;

  /// No description provided for @returns_create.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء المرتجع'**
  String get returns_create;

  /// No description provided for @returns_created.
  ///
  /// In ar, this message translates to:
  /// **'تم إنشاء المرتجع'**
  String get returns_created;

  /// No description provided for @returns_statusDraft.
  ///
  /// In ar, this message translates to:
  /// **'مسودة'**
  String get returns_statusDraft;

  /// No description provided for @returns_statusConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'مؤكد'**
  String get returns_statusConfirmed;

  /// No description provided for @returns_statusCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغى'**
  String get returns_statusCancelled;

  /// No description provided for @returns_inventoryNotRequired.
  ///
  /// In ar, this message translates to:
  /// **'لا حاجة لإعادة التخزين'**
  String get returns_inventoryNotRequired;

  /// No description provided for @returns_inventoryPending.
  ///
  /// In ar, this message translates to:
  /// **'إعادة التخزين معلقة'**
  String get returns_inventoryPending;

  /// No description provided for @returns_inventoryApplied.
  ///
  /// In ar, this message translates to:
  /// **'أعيد إلى المخزون'**
  String get returns_inventoryApplied;

  /// No description provided for @returns_inventoryFailed.
  ///
  /// In ar, this message translates to:
  /// **'فشلت إعادة التخزين'**
  String get returns_inventoryFailed;

  /// No description provided for @returns_inventoryFailedBody.
  ///
  /// In ar, this message translates to:
  /// **'رفضت خدمة المخزون إعادة التخزين. أعد المحاولة عندما تستجيب.'**
  String get returns_inventoryFailedBody;

  /// No description provided for @returns_retry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة محاولة التخزين'**
  String get returns_retry;

  /// No description provided for @returns_retryHint.
  ///
  /// In ar, this message translates to:
  /// **'يُعاد استخدام المفتاح نفسه، فلا يمكن أن يتكرر التخزين.'**
  String get returns_retryHint;

  /// No description provided for @returns_retried.
  ///
  /// In ar, this message translates to:
  /// **'أعيدت محاولة التخزين'**
  String get returns_retried;

  /// No description provided for @returns_detailTitle.
  ///
  /// In ar, this message translates to:
  /// **'المرتجع'**
  String get returns_detailTitle;

  /// No description provided for @returns_date.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ'**
  String get returns_date;

  /// No description provided for @returns_total.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي'**
  String get returns_total;

  /// No description provided for @returns_totalBase.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي بالعملة الأساسية'**
  String get returns_totalBase;

  /// No description provided for @returns_openInvoice.
  ///
  /// In ar, this message translates to:
  /// **'فتح الفاتورة'**
  String get returns_openInvoice;

  /// No description provided for @returns_noLines.
  ///
  /// In ar, this message translates to:
  /// **'اختر بندًا واحدًا على الأقل'**
  String get returns_noLines;

  /// No description provided for @returns_quantityInvalid.
  ///
  /// In ar, this message translates to:
  /// **'أدخل كمية صالحة'**
  String get returns_quantityInvalid;

  /// No description provided for @returns_currency.
  ///
  /// In ar, this message translates to:
  /// **'العملة'**
  String get returns_currency;

  /// No description provided for @receipt_title.
  ///
  /// In ar, this message translates to:
  /// **'إيصال'**
  String get receipt_title;

  /// No description provided for @receipt_share.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة PDF'**
  String get receipt_share;

  /// No description provided for @receipt_saved.
  ///
  /// In ar, this message translates to:
  /// **'حُفظ ملف PDF ونُسخ مساره.'**
  String get receipt_saved;

  /// No description provided for @receipt_failed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر إنشاء ملف PDF'**
  String get receipt_failed;

  /// No description provided for @receipt_preview.
  ///
  /// In ar, this message translates to:
  /// **'معاينة'**
  String get receipt_preview;

  /// No description provided for @receipt_number.
  ///
  /// In ar, this message translates to:
  /// **'الرقم'**
  String get receipt_number;

  /// No description provided for @receipt_date.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ'**
  String get receipt_date;

  /// No description provided for @receipt_customer.
  ///
  /// In ar, this message translates to:
  /// **'العميل'**
  String get receipt_customer;

  /// No description provided for @receipt_amount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get receipt_amount;

  /// No description provided for @receipt_total.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي'**
  String get receipt_total;

  /// No description provided for @receipt_preparedBy.
  ///
  /// In ar, this message translates to:
  /// **'أعدّه'**
  String get receipt_preparedBy;

  /// No description provided for @receipt_paymentTitle.
  ///
  /// In ar, this message translates to:
  /// **'إيصال دفع'**
  String get receipt_paymentTitle;

  /// No description provided for @receipt_cashSaleTitle.
  ///
  /// In ar, this message translates to:
  /// **'إيصال بيع نقدي'**
  String get receipt_cashSaleTitle;

  /// No description provided for @receipt_statementTitle.
  ///
  /// In ar, this message translates to:
  /// **'كشف حساب'**
  String get receipt_statementTitle;

  /// No description provided for @receipt_statementPeriod.
  ///
  /// In ar, this message translates to:
  /// **'الفترة'**
  String get receipt_statementPeriod;

  /// No description provided for @receipt_opening.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد الافتتاحي'**
  String get receipt_opening;

  /// No description provided for @receipt_closing.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد الختامي'**
  String get receipt_closing;

  /// No description provided for @receipt_footer.
  ///
  /// In ar, this message translates to:
  /// **'صدر من تطبيق الموظفين'**
  String get receipt_footer;

  /// No description provided for @receipt_lineItem.
  ///
  /// In ar, this message translates to:
  /// **'الصنف'**
  String get receipt_lineItem;

  /// No description provided for @receipt_lineQuantity.
  ///
  /// In ar, this message translates to:
  /// **'الكمية'**
  String get receipt_lineQuantity;

  /// No description provided for @receipt_lineAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get receipt_lineAmount;

  /// No description provided for @cashSale_noPrice.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد سعر لهذا الصنف بعملة البيع.'**
  String get cashSale_noPrice;

  /// No description provided for @payments_voidReason.
  ///
  /// In ar, this message translates to:
  /// **'سبب الإلغاء'**
  String get payments_voidReason;

  /// No description provided for @cart_title.
  ///
  /// In ar, this message translates to:
  /// **'السلة'**
  String get cart_title;

  /// No description provided for @cart_emptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'سلتك فارغة'**
  String get cart_emptyTitle;

  /// No description provided for @cart_emptyBody.
  ///
  /// In ar, this message translates to:
  /// **'أضف أصنافاً من قائمة الأسعار لتبدأ طلباً.'**
  String get cart_emptyBody;

  /// No description provided for @cart_browseCatalogue.
  ///
  /// In ar, this message translates to:
  /// **'تصفّح قائمة الأسعار'**
  String get cart_browseCatalogue;

  /// No description provided for @cart_subtotal.
  ///
  /// In ar, this message translates to:
  /// **'المجموع التقديري'**
  String get cart_subtotal;

  /// No description provided for @cart_estimateNote.
  ///
  /// In ar, this message translates to:
  /// **'هذا تقدير. يؤكد المعمل السعر النهائي عند قبول الطلب.'**
  String get cart_estimateNote;

  /// No description provided for @cart_checkout.
  ///
  /// In ar, this message translates to:
  /// **'متابعة الطلب'**
  String get cart_checkout;

  /// No description provided for @cart_cartFull.
  ///
  /// In ar, this message translates to:
  /// **'السلة ممتلئة (100 صنف كحد أقصى).'**
  String get cart_cartFull;

  /// No description provided for @cart_quantity.
  ///
  /// In ar, this message translates to:
  /// **'الكمية'**
  String get cart_quantity;

  /// No description provided for @cart_unitPrice.
  ///
  /// In ar, this message translates to:
  /// **'سعر الوحدة'**
  String get cart_unitPrice;

  /// No description provided for @cart_lineTotal.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي السطر'**
  String get cart_lineTotal;

  /// No description provided for @cart_remove.
  ///
  /// In ar, this message translates to:
  /// **'إزالة'**
  String get cart_remove;

  /// No description provided for @cart_unavailable.
  ///
  /// In ar, this message translates to:
  /// **'لم يعد هذا الصنف في قائمة الأسعار.'**
  String get cart_unavailable;

  /// No description provided for @cart_outOfStock.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد رصيد متاح الآن.'**
  String get cart_outOfStock;

  /// No description provided for @cart_exceedsStock.
  ///
  /// In ar, this message translates to:
  /// **'الكمية تتجاوز الرصيد المتاح.'**
  String get cart_exceedsStock;

  /// No description provided for @cart_unavailableHint.
  ///
  /// In ar, this message translates to:
  /// **'راجع هذه السطور قبل الإرسال.'**
  String get cart_unavailableHint;

  /// No description provided for @cart_checkingPrices.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحقق من الأسعار…'**
  String get cart_checkingPrices;

  /// No description provided for @cart_checkFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر التحقق من الأسعار. الأسعار المعروضة هي آخر ما وصل.'**
  String get cart_checkFailed;

  /// No description provided for @cart_viewCart.
  ///
  /// In ar, this message translates to:
  /// **'عرض السلة'**
  String get cart_viewCart;

  /// No description provided for @cart_quantityInvalid.
  ///
  /// In ar, this message translates to:
  /// **'أدخل كمية صحيحة.'**
  String get cart_quantityInvalid;

  /// No description provided for @cart_noLinesInCurrency.
  ///
  /// In ar, this message translates to:
  /// **'لا أصناف بهذه العملة.'**
  String get cart_noLinesInCurrency;

  /// No description provided for @cart_openCart.
  ///
  /// In ar, this message translates to:
  /// **'فتح السلة'**
  String get cart_openCart;

  /// No description provided for @cart_lineCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} صنف'**
  String cart_lineCount(int count);

  /// No description provided for @checkout_title.
  ///
  /// In ar, this message translates to:
  /// **'إتمام الطلب'**
  String get checkout_title;

  /// No description provided for @checkout_reviewTitle.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة الطلب'**
  String get checkout_reviewTitle;

  /// No description provided for @checkout_method.
  ///
  /// In ar, this message translates to:
  /// **'طريقة الاستلام'**
  String get checkout_method;

  /// No description provided for @checkout_pickup.
  ///
  /// In ar, this message translates to:
  /// **'استلام من المعمل'**
  String get checkout_pickup;

  /// No description provided for @checkout_delivery.
  ///
  /// In ar, this message translates to:
  /// **'توصيل'**
  String get checkout_delivery;

  /// No description provided for @checkout_address.
  ///
  /// In ar, this message translates to:
  /// **'عنوان التوصيل'**
  String get checkout_address;

  /// No description provided for @checkout_contactName.
  ///
  /// In ar, this message translates to:
  /// **'اسم المستلم'**
  String get checkout_contactName;

  /// No description provided for @checkout_contactPhone.
  ///
  /// In ar, this message translates to:
  /// **'هاتف المستلم'**
  String get checkout_contactPhone;

  /// No description provided for @checkout_requestedDate.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ المطلوب'**
  String get checkout_requestedDate;

  /// No description provided for @checkout_dateHint.
  ///
  /// In ar, this message translates to:
  /// **'بتوقيت المعمل. لا يمكن اختيار يوم ماضٍ.'**
  String get checkout_dateHint;

  /// No description provided for @checkout_note.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة'**
  String get checkout_note;

  /// No description provided for @checkout_noteHint.
  ///
  /// In ar, this message translates to:
  /// **'تعليمات اختيارية للمعمل'**
  String get checkout_noteHint;

  /// No description provided for @checkout_continue.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة'**
  String get checkout_continue;

  /// No description provided for @checkout_back.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get checkout_back;

  /// No description provided for @checkout_submit.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الطلب'**
  String get checkout_submit;

  /// No description provided for @checkout_estimateNote.
  ///
  /// In ar, this message translates to:
  /// **'المجاميع تقديرية. السعر النهائي يحدده المعمل عند القبول.'**
  String get checkout_estimateNote;

  /// No description provided for @checkout_deliveryFeeNote.
  ///
  /// In ar, this message translates to:
  /// **'أجرة التوصيل يحددها المعمل.'**
  String get checkout_deliveryFeeNote;

  /// No description provided for @checkout_required.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحقل مطلوب.'**
  String get checkout_required;

  /// No description provided for @checkout_phoneInvalid.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقماً دولياً صحيحاً مثل ‎+963…'**
  String get checkout_phoneInvalid;

  /// No description provided for @checkout_dateInPast.
  ///
  /// In ar, this message translates to:
  /// **'اختر اليوم أو يوماً بعده.'**
  String get checkout_dateInPast;

  /// No description provided for @checkout_tooLong.
  ///
  /// In ar, this message translates to:
  /// **'النص طويل جداً.'**
  String get checkout_tooLong;

  /// No description provided for @checkout_currency.
  ///
  /// In ar, this message translates to:
  /// **'العملة'**
  String get checkout_currency;

  /// No description provided for @checkout_errorInactive.
  ///
  /// In ar, this message translates to:
  /// **'حسابك غير مفعّل للطلب الآن.'**
  String get checkout_errorInactive;

  /// No description provided for @checkout_errorItemChanged.
  ///
  /// In ar, this message translates to:
  /// **'تغيّرت قائمة الأسعار. راجع السلة ثم أعد المحاولة.'**
  String get checkout_errorItemChanged;

  /// No description provided for @checkout_errorInProgress.
  ///
  /// In ar, this message translates to:
  /// **'طلبك السابق قيد المعالجة. انتظر قليلاً.'**
  String get checkout_errorInProgress;

  /// No description provided for @checkout_placed.
  ///
  /// In ar, this message translates to:
  /// **'أُرسل الطلب.'**
  String get checkout_placed;

  /// No description provided for @checkout_kept.
  ///
  /// In ar, this message translates to:
  /// **'بقيت أصناف سلتك كما هي.'**
  String get checkout_kept;

  /// No description provided for @orders_allStatuses.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get orders_allStatuses;

  /// No description provided for @orders_refreshFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر التحديث.'**
  String get orders_refreshFailed;

  /// No description provided for @orderDetail_title.
  ///
  /// In ar, this message translates to:
  /// **'الطلب'**
  String get orderDetail_title;

  /// No description provided for @orderDetail_notFoundTitle.
  ///
  /// In ar, this message translates to:
  /// **'الطلب غير موجود'**
  String get orderDetail_notFoundTitle;

  /// No description provided for @orderDetail_notFoundBody.
  ///
  /// In ar, this message translates to:
  /// **'قد يكون الرابط قديماً أو لا يخص حسابك.'**
  String get orderDetail_notFoundBody;

  /// No description provided for @orderDetail_timeline.
  ///
  /// In ar, this message translates to:
  /// **'المسار'**
  String get orderDetail_timeline;

  /// No description provided for @orderDetail_rejectReason.
  ///
  /// In ar, this message translates to:
  /// **'سبب الرفض'**
  String get orderDetail_rejectReason;

  /// No description provided for @orderDetail_reservation.
  ///
  /// In ar, this message translates to:
  /// **'المخزون'**
  String get orderDetail_reservation;

  /// No description provided for @orderDetail_reservationPending.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحقق من المخزون…'**
  String get orderDetail_reservationPending;

  /// No description provided for @orderDetail_reservationApplied.
  ///
  /// In ar, this message translates to:
  /// **'حُجز المخزون.'**
  String get orderDetail_reservationApplied;

  /// No description provided for @orderDetail_reservationFailed.
  ///
  /// In ar, this message translates to:
  /// **'سنراجع معك التوفر.'**
  String get orderDetail_reservationFailed;

  /// No description provided for @orderDetail_reservationNotRequired.
  ///
  /// In ar, this message translates to:
  /// **'لا يلزم حجز مخزون.'**
  String get orderDetail_reservationNotRequired;

  /// No description provided for @orderDetail_deliveryTo.
  ///
  /// In ar, this message translates to:
  /// **'التوصيل إلى'**
  String get orderDetail_deliveryTo;

  /// No description provided for @orderDetail_pickupAt.
  ///
  /// In ar, this message translates to:
  /// **'الاستلام من المعمل'**
  String get orderDetail_pickupAt;

  /// No description provided for @orderDetail_note.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظتك'**
  String get orderDetail_note;

  /// No description provided for @orderDetail_placedAt.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الطلب'**
  String get orderDetail_placedAt;

  /// No description provided for @orderDetail_requestedFor.
  ///
  /// In ar, this message translates to:
  /// **'مطلوب في'**
  String get orderDetail_requestedFor;

  /// No description provided for @orderDetail_timelineRequested.
  ///
  /// In ar, this message translates to:
  /// **'أُرسل'**
  String get orderDetail_timelineRequested;

  /// No description provided for @orderDetail_timelineConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'مؤكد'**
  String get orderDetail_timelineConfirmed;

  /// No description provided for @orderDetail_timelinePartiallyInvoiced.
  ///
  /// In ar, this message translates to:
  /// **'فُوترة جزئية'**
  String get orderDetail_timelinePartiallyInvoiced;

  /// No description provided for @orderDetail_timelineInvoiced.
  ///
  /// In ar, this message translates to:
  /// **'مفوتر'**
  String get orderDetail_timelineInvoiced;

  /// No description provided for @orderDetail_timelineRejected.
  ///
  /// In ar, this message translates to:
  /// **'مرفوض'**
  String get orderDetail_timelineRejected;

  /// No description provided for @orderDetail_timelineCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغى'**
  String get orderDetail_timelineCancelled;

  /// No description provided for @orderDetail_updatedAt.
  ///
  /// In ar, this message translates to:
  /// **'آخر تحديث {time}'**
  String orderDetail_updatedAt(String time);

  /// No description provided for @cart_priceChanged.
  ///
  /// In ar, this message translates to:
  /// **'تغيّر السعر من {from} إلى {to}.'**
  String cart_priceChanged(String from, String to);

  /// No description provided for @checkout_totals.
  ///
  /// In ar, this message translates to:
  /// **'المجاميع'**
  String get checkout_totals;

  /// No description provided for @businessDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ العمل'**
  String get businessDate;

  /// No description provided for @common_actionAdd.
  ///
  /// In ar, this message translates to:
  /// **'إضافة'**
  String get common_actionAdd;

  /// No description provided for @common_actionClose.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get common_actionClose;

  /// No description provided for @common_actionContinue.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get common_actionContinue;

  /// No description provided for @common_actionEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get common_actionEdit;

  /// No description provided for @common_actionRemove.
  ///
  /// In ar, this message translates to:
  /// **'إزالة'**
  String get common_actionRemove;

  /// No description provided for @common_actionSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get common_actionSave;

  /// No description provided for @common_more.
  ///
  /// In ar, this message translates to:
  /// **'المزيد'**
  String get common_more;

  /// No description provided for @inventory_title.
  ///
  /// In ar, this message translates to:
  /// **'المخزون'**
  String get inventory_title;

  /// No description provided for @inventory_searchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالاسم أو برمز الصنف'**
  String get inventory_searchHint;

  /// No description provided for @inventory_itemsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أصناف'**
  String get inventory_itemsEmpty;

  /// No description provided for @inventory_itemsEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'غيّر البحث أو المرشحات، أو أنشئ صنفاً.'**
  String get inventory_itemsEmptyBody;

  /// No description provided for @inventory_itemTitle.
  ///
  /// In ar, this message translates to:
  /// **'صنف'**
  String get inventory_itemTitle;

  /// No description provided for @inventory_itemNew.
  ///
  /// In ar, this message translates to:
  /// **'صنف جديد'**
  String get inventory_itemNew;

  /// No description provided for @inventory_itemCreate.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء الصنف'**
  String get inventory_itemCreate;

  /// No description provided for @inventory_itemCreated.
  ///
  /// In ar, this message translates to:
  /// **'تم إنشاء الصنف'**
  String get inventory_itemCreated;

  /// No description provided for @inventory_itemEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الصنف'**
  String get inventory_itemEdit;

  /// No description provided for @inventory_itemSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ الصنف'**
  String get inventory_itemSaved;

  /// No description provided for @inventory_itemArchived.
  ///
  /// In ar, this message translates to:
  /// **'تم أرشفة الصنف'**
  String get inventory_itemArchived;

  /// No description provided for @inventory_itemArchive.
  ///
  /// In ar, this message translates to:
  /// **'أرشفة الصنف'**
  String get inventory_itemArchive;

  /// No description provided for @inventory_itemArchiveBody.
  ///
  /// In ar, this message translates to:
  /// **'يختفي الصنف من كل القوائم، ويبقى سجله في دفتر الحركة.'**
  String get inventory_itemArchiveBody;

  /// No description provided for @inventory_itemArchiveConfirm.
  ///
  /// In ar, this message translates to:
  /// **'أرشفة {name}؟'**
  String inventory_itemArchiveConfirm(String name);

  /// No description provided for @inventory_itemConflict.
  ///
  /// In ar, this message translates to:
  /// **'تغيّر هذا الصنف على الخادم. أعد تحميله وحاول مرة أخرى.'**
  String get inventory_itemConflict;

  /// No description provided for @inventory_itemType.
  ///
  /// In ar, this message translates to:
  /// **'نوع الصنف'**
  String get inventory_itemType;

  /// No description provided for @inventory_typeRawMaterial.
  ///
  /// In ar, this message translates to:
  /// **'مادة أولية'**
  String get inventory_typeRawMaterial;

  /// No description provided for @inventory_typeConsumable.
  ///
  /// In ar, this message translates to:
  /// **'مستهلك'**
  String get inventory_typeConsumable;

  /// No description provided for @inventory_typeFinishedGood.
  ///
  /// In ar, this message translates to:
  /// **'منتج نهائي'**
  String get inventory_typeFinishedGood;

  /// No description provided for @inventory_typeTradedGood.
  ///
  /// In ar, this message translates to:
  /// **'بضاعة متاجرة'**
  String get inventory_typeTradedGood;

  /// No description provided for @inventory_sku.
  ///
  /// In ar, this message translates to:
  /// **'رمز الصنف'**
  String get inventory_sku;

  /// No description provided for @inventory_skuHint.
  ///
  /// In ar, this message translates to:
  /// **'حروف أو أرقام أو نقطة أو شرطة أو شرطة سفلية'**
  String get inventory_skuHint;

  /// No description provided for @inventory_skuInvalid.
  ///
  /// In ar, this message translates to:
  /// **'من 1 إلى 40 حرفاً أو رقماً أو نقطة أو شرطة'**
  String get inventory_skuInvalid;

  /// No description provided for @inventory_name.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get inventory_name;

  /// No description provided for @inventory_nameEn.
  ///
  /// In ar, this message translates to:
  /// **'الاسم بالإنجليزية'**
  String get inventory_nameEn;

  /// No description provided for @inventory_nameRequired.
  ///
  /// In ar, this message translates to:
  /// **'الاسم مطلوب.'**
  String get inventory_nameRequired;

  /// No description provided for @inventory_barcode.
  ///
  /// In ar, this message translates to:
  /// **'الباركود'**
  String get inventory_barcode;

  /// No description provided for @inventory_barcodeHint.
  ///
  /// In ar, this message translates to:
  /// **'امسح الباركود أو اكتبه'**
  String get inventory_barcodeHint;

  /// No description provided for @inventory_barcodeEditHint.
  ///
  /// In ar, this message translates to:
  /// **'اتركه فارغاً للإبقاء على الباركود الحالي.'**
  String get inventory_barcodeEditHint;

  /// No description provided for @inventory_barcodeDuplicate.
  ///
  /// In ar, this message translates to:
  /// **'هذا الباركود مستخدم لصنف آخر.'**
  String get inventory_barcodeDuplicate;

  /// No description provided for @inventory_groupCode.
  ///
  /// In ar, this message translates to:
  /// **'رمز المجموعة'**
  String get inventory_groupCode;

  /// No description provided for @inventory_description.
  ///
  /// In ar, this message translates to:
  /// **'الوصف'**
  String get inventory_description;

  /// No description provided for @inventory_image.
  ///
  /// In ar, this message translates to:
  /// **'الصورة'**
  String get inventory_image;

  /// No description provided for @inventory_imageChoose.
  ///
  /// In ar, this message translates to:
  /// **'اختر صورة'**
  String get inventory_imageChoose;

  /// No description provided for @inventory_imageChange.
  ///
  /// In ar, this message translates to:
  /// **'غيّر الصورة'**
  String get inventory_imageChange;

  /// No description provided for @inventory_imageRemove.
  ///
  /// In ar, this message translates to:
  /// **'أزل الصورة'**
  String get inventory_imageRemove;

  /// No description provided for @inventory_imageHint.
  ///
  /// In ar, this message translates to:
  /// **'JPEG أو PNG أو WebP، بحد أقصى 5 ميغابايت.'**
  String get inventory_imageHint;

  /// No description provided for @inventory_imageInvalidType.
  ///
  /// In ar, this message translates to:
  /// **'اختر صورة JPEG أو PNG أو WebP.'**
  String get inventory_imageInvalidType;

  /// No description provided for @inventory_imageTooLarge.
  ///
  /// In ar, this message translates to:
  /// **'حجم الصورة أكبر من 5 ميغابايت.'**
  String get inventory_imageTooLarge;

  /// No description provided for @inventory_imageRequired.
  ///
  /// In ar, this message translates to:
  /// **'اختر صورة للصنف.'**
  String get inventory_imageRequired;

  /// No description provided for @inventory_minStockLevel.
  ///
  /// In ar, this message translates to:
  /// **'الحد الأدنى للمخزون'**
  String get inventory_minStockLevel;

  /// No description provided for @inventory_unit.
  ///
  /// In ar, this message translates to:
  /// **'الوحدة'**
  String get inventory_unit;

  /// No description provided for @inventory_unitRequired.
  ///
  /// In ar, this message translates to:
  /// **'اختر وحدة.'**
  String get inventory_unitRequired;

  /// No description provided for @inventory_unitsUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'الوحدات غير متاحة. تحقق من صلاحيتك.'**
  String get inventory_unitsUnavailable;

  /// No description provided for @inventory_unitsForTypeEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد وحدات محددة لهذا النوع من الأصناف. اطلب من المشرف إضافتها.'**
  String get inventory_unitsForTypeEmpty;

  /// No description provided for @inventory_unitsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الوحدات'**
  String get inventory_unitsTitle;

  /// No description provided for @inventory_unitsNote.
  ///
  /// In ar, this message translates to:
  /// **'تظهر الوحدات لأنواع الأصناف المختارة هنا. يمكن للمشرف إضافة وحدة أو تعديلها.'**
  String get inventory_unitsNote;

  /// No description provided for @inventory_unitNew.
  ///
  /// In ar, this message translates to:
  /// **'وحدة جديدة'**
  String get inventory_unitNew;

  /// No description provided for @inventory_unitEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الوحدة'**
  String get inventory_unitEdit;

  /// No description provided for @inventory_unitCreated.
  ///
  /// In ar, this message translates to:
  /// **'تم إنشاء الوحدة'**
  String get inventory_unitCreated;

  /// No description provided for @inventory_unitUpdated.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث الوحدة'**
  String get inventory_unitUpdated;

  /// No description provided for @inventory_unitCode.
  ///
  /// In ar, this message translates to:
  /// **'رمز الوحدة'**
  String get inventory_unitCode;

  /// No description provided for @inventory_unitName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الوحدة'**
  String get inventory_unitName;

  /// No description provided for @inventory_unitCodeHint.
  ///
  /// In ar, this message translates to:
  /// **'من 1 إلى 10 أحرف أو أرقام أو نقطة أو شرطة أو شرطة سفلية'**
  String get inventory_unitCodeHint;

  /// No description provided for @inventory_unitCodeInvalid.
  ///
  /// In ar, this message translates to:
  /// **'أدخل من 1 إلى 10 أحرف أو أرقام أو نقطة أو شرطة أو شرطة سفلية.'**
  String get inventory_unitCodeInvalid;

  /// No description provided for @inventory_unitKind.
  ///
  /// In ar, this message translates to:
  /// **'نوع الوحدة'**
  String get inventory_unitKind;

  /// No description provided for @inventory_unitKindWeight.
  ///
  /// In ar, this message translates to:
  /// **'الوزن'**
  String get inventory_unitKindWeight;

  /// No description provided for @inventory_unitKindVolume.
  ///
  /// In ar, this message translates to:
  /// **'الحجم'**
  String get inventory_unitKindVolume;

  /// No description provided for @inventory_unitKindCount.
  ///
  /// In ar, this message translates to:
  /// **'العدد'**
  String get inventory_unitKindCount;

  /// No description provided for @inventory_unitKindLength.
  ///
  /// In ar, this message translates to:
  /// **'الطول'**
  String get inventory_unitKindLength;

  /// No description provided for @inventory_itemTypes.
  ///
  /// In ar, this message translates to:
  /// **'أنواع الأصناف'**
  String get inventory_itemTypes;

  /// No description provided for @inventory_itemTypeAll.
  ///
  /// In ar, this message translates to:
  /// **'كل أنواع الأصناف'**
  String get inventory_itemTypeAll;

  /// No description provided for @inventory_unitItemTypesHint.
  ///
  /// In ar, this message translates to:
  /// **'اترك الكل غير محدد لإظهار هذه الوحدة لكل أنواع الأصناف.'**
  String get inventory_unitItemTypesHint;

  /// No description provided for @inventory_category.
  ///
  /// In ar, this message translates to:
  /// **'الفئة'**
  String get inventory_category;

  /// No description provided for @inventory_categoryNone.
  ///
  /// In ar, this message translates to:
  /// **'بلا فئة'**
  String get inventory_categoryNone;

  /// No description provided for @inventory_categoryName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الفئة'**
  String get inventory_categoryName;

  /// No description provided for @inventory_categoryNew.
  ///
  /// In ar, this message translates to:
  /// **'فئة جديدة'**
  String get inventory_categoryNew;

  /// No description provided for @inventory_categoryCreated.
  ///
  /// In ar, this message translates to:
  /// **'تم إنشاء الفئة'**
  String get inventory_categoryCreated;

  /// No description provided for @inventory_categoryUpdated.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث الفئة'**
  String get inventory_categoryUpdated;

  /// No description provided for @inventory_categoryDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف الفئة'**
  String get inventory_categoryDeleted;

  /// No description provided for @inventory_categoryEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الفئة'**
  String get inventory_categoryEdit;

  /// No description provided for @inventory_categoryDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف الفئة'**
  String get inventory_categoryDelete;

  /// No description provided for @inventory_categoryDeleteConfirm.
  ///
  /// In ar, this message translates to:
  /// **'حذف {name}؟ الأصناف التي تستخدمه ستمنع الحذف.'**
  String inventory_categoryDeleteConfirm(String name);

  /// No description provided for @inventory_categoriesTitle.
  ///
  /// In ar, this message translates to:
  /// **'الفئات'**
  String get inventory_categoriesTitle;

  /// No description provided for @inventory_categoriesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد فئات'**
  String get inventory_categoriesEmpty;

  /// No description provided for @inventory_categoriesNote.
  ///
  /// In ar, this message translates to:
  /// **'تحمل الفئات نوع الصنف وسعات الخزانات وصورة. يمكن للمسؤول إضافة فئة أو تعديلها أو حذفها.'**
  String get inventory_categoriesNote;

  /// No description provided for @inventory_categoryItemTypeHint.
  ///
  /// In ar, this message translates to:
  /// **'تظهر هذه الفئة فقط لنوع الصنف المختار. اختر كل أنواع الأصناف لإظهارها لكل الأنواع.'**
  String get inventory_categoryItemTypeHint;

  /// No description provided for @inventory_categoriesForTypeEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد فئات محددة لهذا النوع من الأصناف. اطلب من المشرف إضافتها.'**
  String get inventory_categoriesForTypeEmpty;

  /// No description provided for @inventory_categorySizes.
  ///
  /// In ar, this message translates to:
  /// **'السعات بالليتر'**
  String get inventory_categorySizes;

  /// No description provided for @inventory_categorySizesHint.
  ///
  /// In ar, this message translates to:
  /// **'أرقام صحيحة موجبة بالليتر، مفصولة بفواصل مثل 500، 1000'**
  String get inventory_categorySizesHint;

  /// No description provided for @inventory_categorySizesInvalid.
  ///
  /// In ar, this message translates to:
  /// **'أدخل أرقاماً صحيحة موجبة بالليتر مفصولة بفواصل.'**
  String get inventory_categorySizesInvalid;

  /// No description provided for @inventory_sortOrder.
  ///
  /// In ar, this message translates to:
  /// **'ترتيب العرض'**
  String get inventory_sortOrder;

  /// No description provided for @inventory_sortOrderInvalid.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقماً صحيحاً بين -1000 و1000.'**
  String get inventory_sortOrderInvalid;

  /// No description provided for @inventory_tankSize.
  ///
  /// In ar, this message translates to:
  /// **'{liters} ليتر ({barrels} برميل)'**
  String inventory_tankSize(int liters, String barrels);

  /// No description provided for @inventory_tankSizeOne.
  ///
  /// In ar, this message translates to:
  /// **'{liters} ليتر ({barrels} برميل)'**
  String inventory_tankSizeOne(int liters, String barrels);

  /// No description provided for @inventory_tankSpec.
  ///
  /// In ar, this message translates to:
  /// **'مواصفات الخزان'**
  String get inventory_tankSpec;

  /// No description provided for @inventory_tankShape.
  ///
  /// In ar, this message translates to:
  /// **'شكل الخزان'**
  String get inventory_tankShape;

  /// No description provided for @inventory_shapeVerticalCylinder.
  ///
  /// In ar, this message translates to:
  /// **'أسطواني عمودي'**
  String get inventory_shapeVerticalCylinder;

  /// No description provided for @inventory_shapeHorizontalCylinder.
  ///
  /// In ar, this message translates to:
  /// **'أسطواني أفقي'**
  String get inventory_shapeHorizontalCylinder;

  /// No description provided for @inventory_shapeRectangular.
  ///
  /// In ar, this message translates to:
  /// **'مستطيل'**
  String get inventory_shapeRectangular;

  /// No description provided for @inventory_shapeConical.
  ///
  /// In ar, this message translates to:
  /// **'مخروطي'**
  String get inventory_shapeConical;

  /// No description provided for @inventory_shapeOther.
  ///
  /// In ar, this message translates to:
  /// **'آخر'**
  String get inventory_shapeOther;

  /// No description provided for @inventory_tankColor.
  ///
  /// In ar, this message translates to:
  /// **'اللون'**
  String get inventory_tankColor;

  /// No description provided for @inventory_tankColorRequired.
  ///
  /// In ar, this message translates to:
  /// **'اختر لون الخزان.'**
  String get inventory_tankColorRequired;

  /// No description provided for @inventory_colorRed.
  ///
  /// In ar, this message translates to:
  /// **'أحمر'**
  String get inventory_colorRed;

  /// No description provided for @inventory_colorWhite.
  ///
  /// In ar, this message translates to:
  /// **'أبيض'**
  String get inventory_colorWhite;

  /// No description provided for @inventory_colorBlack.
  ///
  /// In ar, this message translates to:
  /// **'أسود'**
  String get inventory_colorBlack;

  /// No description provided for @inventory_colorGray.
  ///
  /// In ar, this message translates to:
  /// **'رمادي'**
  String get inventory_colorGray;

  /// No description provided for @inventory_tankCapacity.
  ///
  /// In ar, this message translates to:
  /// **'السعة بالليتر'**
  String get inventory_tankCapacity;

  /// No description provided for @inventory_tankCapacityHint.
  ///
  /// In ar, this message translates to:
  /// **'اختر سعة من الفئة المختارة.'**
  String get inventory_tankCapacityHint;

  /// No description provided for @inventory_tankCapacityRequired.
  ///
  /// In ar, this message translates to:
  /// **'اختر السعة بالليتر.'**
  String get inventory_tankCapacityRequired;

  /// No description provided for @inventory_tankCapacitySelect.
  ///
  /// In ar, this message translates to:
  /// **'اختر السعة'**
  String get inventory_tankCapacitySelect;

  /// No description provided for @inventory_tankCapacityNeedCategory.
  ///
  /// In ar, this message translates to:
  /// **'اختر فئة أولاً.'**
  String get inventory_tankCapacityNeedCategory;

  /// No description provided for @inventory_litersUnit.
  ///
  /// In ar, this message translates to:
  /// **'ليتر'**
  String get inventory_litersUnit;

  /// No description provided for @inventory_quantity.
  ///
  /// In ar, this message translates to:
  /// **'الكمية'**
  String get inventory_quantity;

  /// No description provided for @inventory_quantityInvalid.
  ///
  /// In ar, this message translates to:
  /// **'رقم بثلاث خانات عشرية كحد أقصى'**
  String get inventory_quantityInvalid;

  /// No description provided for @inventory_onHand.
  ///
  /// In ar, this message translates to:
  /// **'الموجود'**
  String get inventory_onHand;

  /// No description provided for @inventory_reserved.
  ///
  /// In ar, this message translates to:
  /// **'المحجوز'**
  String get inventory_reserved;

  /// No description provided for @inventory_available.
  ///
  /// In ar, this message translates to:
  /// **'المتاح'**
  String get inventory_available;

  /// No description provided for @inventory_itemOpenFromList.
  ///
  /// In ar, this message translates to:
  /// **'افتح الصنف من قائمة المخزون لعرضه وتعديله كاملاً.'**
  String get inventory_itemOpenFromList;

  /// No description provided for @inventory_lowStockOnly.
  ///
  /// In ar, this message translates to:
  /// **'المخزون المنخفض فقط'**
  String get inventory_lowStockOnly;

  /// No description provided for @inventory_lowStock.
  ///
  /// In ar, this message translates to:
  /// **'مخزون منخفض'**
  String get inventory_lowStock;

  /// No description provided for @inventory_avgCost.
  ///
  /// In ar, this message translates to:
  /// **'متوسط الكلفة'**
  String get inventory_avgCost;

  /// No description provided for @inventory_stockValue.
  ///
  /// In ar, this message translates to:
  /// **'قيمة المخزون'**
  String get inventory_stockValue;

  /// No description provided for @inventory_value.
  ///
  /// In ar, this message translates to:
  /// **'القيمة'**
  String get inventory_value;

  /// No description provided for @inventory_lastMovement.
  ///
  /// In ar, this message translates to:
  /// **'آخر حركة: {date}'**
  String inventory_lastMovement(String date);

  /// No description provided for @inventory_balancesTitle.
  ///
  /// In ar, this message translates to:
  /// **'أرصدة المخزون'**
  String get inventory_balancesTitle;

  /// No description provided for @inventory_balancesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أرصدة'**
  String get inventory_balancesEmpty;

  /// No description provided for @inventory_balancesEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'غيّر المرشح، أو افتح قائمة الأصناف.'**
  String get inventory_balancesEmptyBody;

  /// No description provided for @inventory_ledgerTitle.
  ///
  /// In ar, this message translates to:
  /// **'دفتر حركة المخزون'**
  String get inventory_ledgerTitle;

  /// No description provided for @inventory_ledgerForItem.
  ///
  /// In ar, this message translates to:
  /// **'افتح دفتر حركة هذا الصنف'**
  String get inventory_ledgerForItem;

  /// No description provided for @inventory_ledgerEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حركات'**
  String get inventory_ledgerEmpty;

  /// No description provided for @inventory_ledgerEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'غيّر المرشحات أو الفترة الزمنية.'**
  String get inventory_ledgerEmptyBody;

  /// No description provided for @inventory_balanceAfter.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد بعد الحركة'**
  String get inventory_balanceAfter;

  /// No description provided for @inventory_oneItem.
  ///
  /// In ar, this message translates to:
  /// **'صنف واحد'**
  String get inventory_oneItem;

  /// No description provided for @inventory_anyDate.
  ///
  /// In ar, this message translates to:
  /// **'أي تاريخ'**
  String get inventory_anyDate;

  /// No description provided for @inventory_movementOpening.
  ///
  /// In ar, this message translates to:
  /// **'رصيد افتتاحي'**
  String get inventory_movementOpening;

  /// No description provided for @inventory_movementPurchase.
  ///
  /// In ar, this message translates to:
  /// **'شراء'**
  String get inventory_movementPurchase;

  /// No description provided for @inventory_movementProductionConsume.
  ///
  /// In ar, this message translates to:
  /// **'استهلاك إنتاج'**
  String get inventory_movementProductionConsume;

  /// No description provided for @inventory_movementProductionOutput.
  ///
  /// In ar, this message translates to:
  /// **'ناتج إنتاج'**
  String get inventory_movementProductionOutput;

  /// No description provided for @inventory_movementFuel.
  ///
  /// In ar, this message translates to:
  /// **'وقود'**
  String get inventory_movementFuel;

  /// No description provided for @inventory_movementSale.
  ///
  /// In ar, this message translates to:
  /// **'بيع'**
  String get inventory_movementSale;

  /// No description provided for @inventory_movementSaleReturn.
  ///
  /// In ar, this message translates to:
  /// **'مرتجع بيع'**
  String get inventory_movementSaleReturn;

  /// No description provided for @inventory_movementAdjustment.
  ///
  /// In ar, this message translates to:
  /// **'تسوية'**
  String get inventory_movementAdjustment;

  /// No description provided for @inventory_availabilityTitle.
  ///
  /// In ar, this message translates to:
  /// **'فحص الإتاحة'**
  String get inventory_availabilityTitle;

  /// No description provided for @inventory_availabilityLines.
  ///
  /// In ar, this message translates to:
  /// **'أصناف للفحص'**
  String get inventory_availabilityLines;

  /// No description provided for @inventory_availabilityEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا أصناف بعد'**
  String get inventory_availabilityEmpty;

  /// No description provided for @inventory_availabilityEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'امسح باركوداً أو ابحث باسم لإضافة أول صنف.'**
  String get inventory_availabilityEmptyBody;

  /// No description provided for @inventory_availabilityCheck.
  ///
  /// In ar, this message translates to:
  /// **'افحص الإتاحة'**
  String get inventory_availabilityCheck;

  /// No description provided for @inventory_availabilityResult.
  ///
  /// In ar, this message translates to:
  /// **'النتيجة'**
  String get inventory_availabilityResult;

  /// No description provided for @inventory_availabilitySufficient.
  ///
  /// In ar, this message translates to:
  /// **'الكل متاح'**
  String get inventory_availabilitySufficient;

  /// No description provided for @inventory_availabilityShort.
  ///
  /// In ar, this message translates to:
  /// **'بعض الأصناف ناقصة'**
  String get inventory_availabilityShort;

  /// No description provided for @inventory_requested.
  ///
  /// In ar, this message translates to:
  /// **'المطلوب'**
  String get inventory_requested;

  /// No description provided for @inventory_shortage.
  ///
  /// In ar, this message translates to:
  /// **'النقص'**
  String get inventory_shortage;

  /// No description provided for @inventory_scanHint.
  ///
  /// In ar, this message translates to:
  /// **'امسح أو ابحث عن صنف'**
  String get inventory_scanHint;

  /// No description provided for @inventory_scanUnknown.
  ///
  /// In ar, this message translates to:
  /// **'لا شيء يطابق \"{term}\".'**
  String inventory_scanUnknown(String term);

  /// No description provided for @inventory_scanUnknownTitle.
  ///
  /// In ar, this message translates to:
  /// **'باركود غير معروف'**
  String get inventory_scanUnknownTitle;

  /// No description provided for @inventory_scanNoStock.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد سجل مخزون لهذا الصنف بعد.'**
  String get inventory_scanNoStock;

  /// No description provided for @inventory_stocktakeTitle.
  ///
  /// In ar, this message translates to:
  /// **'الجرد'**
  String get inventory_stocktakeTitle;

  /// No description provided for @inventory_stocktakeNew.
  ///
  /// In ar, this message translates to:
  /// **'جرد جديد'**
  String get inventory_stocktakeNew;

  /// No description provided for @inventory_stocktakeSaveDraft.
  ///
  /// In ar, this message translates to:
  /// **'حفظ المسودة'**
  String get inventory_stocktakeSaveDraft;

  /// No description provided for @inventory_stocktakeSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ المسودة {docNo}'**
  String inventory_stocktakeSaved(String docNo);

  /// No description provided for @inventory_stocktakeConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الجرد'**
  String get inventory_stocktakeConfirm;

  /// No description provided for @inventory_stocktakeConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'راجع الجرد'**
  String get inventory_stocktakeConfirmTitle;

  /// No description provided for @inventory_stocktakeConfirmBody.
  ///
  /// In ar, this message translates to:
  /// **'التأكيد يكتب الجرد في دفتر الحركة ولا يمكن التراجع عنه.'**
  String get inventory_stocktakeConfirmBody;

  /// No description provided for @inventory_stocktakeConfirmFinalTitle.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد تطبيق هذا الجرد؟'**
  String get inventory_stocktakeConfirmFinalTitle;

  /// No description provided for @inventory_stocktakeConfirmFinalBody.
  ///
  /// In ar, this message translates to:
  /// **'تتغير الكميات الآن. لا يمكن التراجع عن هذا.'**
  String get inventory_stocktakeConfirmFinalBody;

  /// No description provided for @inventory_stocktakeConfirmFinalBodyFor.
  ///
  /// In ar, this message translates to:
  /// **'{lines} سطراً تتغير، وبإجمالي {increase} إضافة. لا يمكن التراجع عن هذا.'**
  String inventory_stocktakeConfirmFinalBodyFor(int lines, String increase);

  /// No description provided for @inventory_stocktakeConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'تم تطبيق الجرد {docNo}'**
  String inventory_stocktakeConfirmed(String docNo);

  /// No description provided for @inventory_stocktakeCancelDraft.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء المسودة'**
  String get inventory_stocktakeCancelDraft;

  /// No description provided for @inventory_stocktakeCancelBody.
  ///
  /// In ar, this message translates to:
  /// **'تُلغى المسودة وتبقى في السجل. اكتب السبب.'**
  String get inventory_stocktakeCancelBody;

  /// No description provided for @inventory_stocktakeCancelled.
  ///
  /// In ar, this message translates to:
  /// **'أُلغي المستند {docNo}'**
  String inventory_stocktakeCancelled(String docNo);

  /// No description provided for @inventory_stocktakeDiscard.
  ///
  /// In ar, this message translates to:
  /// **'إسقاط العد المحلي'**
  String get inventory_stocktakeDiscard;

  /// No description provided for @inventory_stocktakeDiscardBody.
  ///
  /// In ar, this message translates to:
  /// **'يُحذف العد من هذا الجهاز. تبقى المسودة المحفوظة على الخادم.'**
  String get inventory_stocktakeDiscardBody;

  /// No description provided for @inventory_stocktakeResumed.
  ///
  /// In ar, this message translates to:
  /// **'تم استئناف جرد من هذا الجهاز.'**
  String get inventory_stocktakeResumed;

  /// No description provided for @inventory_stocktakeEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لم يُحسب شيء بعد'**
  String get inventory_stocktakeEmpty;

  /// No description provided for @inventory_stocktakeEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'امسح صنفاً لإضافة أول سطر.'**
  String get inventory_stocktakeEmptyBody;

  /// No description provided for @inventory_systemQty.
  ///
  /// In ar, this message translates to:
  /// **'كمية النظام'**
  String get inventory_systemQty;

  /// No description provided for @inventory_countedQty.
  ///
  /// In ar, this message translates to:
  /// **'المحسوب'**
  String get inventory_countedQty;

  /// No description provided for @inventory_difference.
  ///
  /// In ar, this message translates to:
  /// **'الفرق'**
  String get inventory_difference;

  /// No description provided for @inventory_notCounted.
  ///
  /// In ar, this message translates to:
  /// **'لم يُحسب'**
  String get inventory_notCounted;

  /// No description provided for @inventory_lineNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة السطر'**
  String get inventory_lineNote;

  /// No description provided for @inventory_reason.
  ///
  /// In ar, this message translates to:
  /// **'السبب'**
  String get inventory_reason;

  /// No description provided for @inventory_cancelReason.
  ///
  /// In ar, this message translates to:
  /// **'سبب الإلغاء'**
  String get inventory_cancelReason;

  /// No description provided for @inventory_increases.
  ///
  /// In ar, this message translates to:
  /// **'{count} زيادة'**
  String inventory_increases(int count);

  /// No description provided for @inventory_decreases.
  ///
  /// In ar, this message translates to:
  /// **'{count} نقص'**
  String inventory_decreases(int count);

  /// No description provided for @inventory_draftVersion.
  ///
  /// In ar, this message translates to:
  /// **'نسخة المسودة'**
  String get inventory_draftVersion;

  /// No description provided for @inventory_adjustmentsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسويات المخزون'**
  String get inventory_adjustmentsTitle;

  /// No description provided for @inventory_adjustmentsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تسويات'**
  String get inventory_adjustmentsEmpty;

  /// No description provided for @inventory_adjustmentsEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ جرداً لحساب الأصناف.'**
  String get inventory_adjustmentsEmptyBody;

  /// No description provided for @inventory_adjustmentTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسوية'**
  String get inventory_adjustmentTitle;

  /// No description provided for @inventory_adjustmentType.
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get inventory_adjustmentType;

  /// No description provided for @inventory_adjustmentTypeOpening.
  ///
  /// In ar, this message translates to:
  /// **'جرد افتتاحي'**
  String get inventory_adjustmentTypeOpening;

  /// No description provided for @inventory_adjustmentTypeStocktake.
  ///
  /// In ar, this message translates to:
  /// **'جرد'**
  String get inventory_adjustmentTypeStocktake;

  /// No description provided for @inventory_adjustmentTypeManual.
  ///
  /// In ar, this message translates to:
  /// **'يدوي'**
  String get inventory_adjustmentTypeManual;

  /// No description provided for @inventory_adjustmentStatusDraft.
  ///
  /// In ar, this message translates to:
  /// **'مسودة'**
  String get inventory_adjustmentStatusDraft;

  /// No description provided for @inventory_adjustmentStatusConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'مؤكد'**
  String get inventory_adjustmentStatusConfirmed;

  /// No description provided for @inventory_adjustmentStatusCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغى'**
  String get inventory_adjustmentStatusCancelled;

  /// No description provided for @inventory_adjustmentLines.
  ///
  /// In ar, this message translates to:
  /// **'الأسطر'**
  String get inventory_adjustmentLines;

  /// No description provided for @inventory_adjustmentLineCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} سطر'**
  String inventory_adjustmentLineCount(int count);

  /// No description provided for @procurement_title.
  ///
  /// In ar, this message translates to:
  /// **'المشتريات'**
  String get procurement_title;

  /// No description provided for @procurement_suppliers.
  ///
  /// In ar, this message translates to:
  /// **'الموردون'**
  String get procurement_suppliers;

  /// No description provided for @suppliers_title.
  ///
  /// In ar, this message translates to:
  /// **'المورد'**
  String get suppliers_title;

  /// No description provided for @suppliers_searchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن مورد'**
  String get suppliers_searchHint;

  /// No description provided for @suppliers_empty.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد موردون'**
  String get suppliers_empty;

  /// No description provided for @suppliers_emptyBody.
  ///
  /// In ar, this message translates to:
  /// **'أضف أول مورد لبدء المشتريات.'**
  String get suppliers_emptyBody;

  /// No description provided for @suppliers_new.
  ///
  /// In ar, this message translates to:
  /// **'مورد جديد'**
  String get suppliers_new;

  /// No description provided for @suppliers_edit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل المورد'**
  String get suppliers_edit;

  /// No description provided for @suppliers_code.
  ///
  /// In ar, this message translates to:
  /// **'الرمز'**
  String get suppliers_code;

  /// No description provided for @suppliers_name.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get suppliers_name;

  /// No description provided for @suppliers_contact.
  ///
  /// In ar, this message translates to:
  /// **'جهة الاتصال'**
  String get suppliers_contact;

  /// No description provided for @suppliers_phone.
  ///
  /// In ar, this message translates to:
  /// **'الهاتف'**
  String get suppliers_phone;

  /// No description provided for @suppliers_email.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get suppliers_email;

  /// No description provided for @suppliers_address.
  ///
  /// In ar, this message translates to:
  /// **'العنوان'**
  String get suppliers_address;

  /// No description provided for @suppliers_taxNumber.
  ///
  /// In ar, this message translates to:
  /// **'الرقم الضريبي'**
  String get suppliers_taxNumber;

  /// No description provided for @suppliers_defaultCurrency.
  ///
  /// In ar, this message translates to:
  /// **'العملة الافتراضية'**
  String get suppliers_defaultCurrency;

  /// No description provided for @suppliers_defaultCurrencyNone.
  ///
  /// In ar, this message translates to:
  /// **'بدون عملة افتراضية'**
  String get suppliers_defaultCurrencyNone;

  /// No description provided for @suppliers_paymentTerms.
  ///
  /// In ar, this message translates to:
  /// **'مهلة الدفع بالأيام'**
  String get suppliers_paymentTerms;

  /// No description provided for @suppliers_notes.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات'**
  String get suppliers_notes;

  /// No description provided for @suppliers_save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get suppliers_save;

  /// No description provided for @suppliers_cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get suppliers_cancel;

  /// No description provided for @suppliers_confirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get suppliers_confirm;

  /// No description provided for @suppliers_created.
  ///
  /// In ar, this message translates to:
  /// **'تم إنشاء المورد.'**
  String get suppliers_created;

  /// No description provided for @suppliers_updated.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث المورد.'**
  String get suppliers_updated;

  /// No description provided for @suppliers_fieldRequired.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحقل مطلوب.'**
  String get suppliers_fieldRequired;

  /// No description provided for @suppliers_fieldCode.
  ///
  /// In ar, this message translates to:
  /// **'استخدم من 1 إلى 20 حرفاً أو رقماً أو . _ -'**
  String get suppliers_fieldCode;

  /// No description provided for @suppliers_fieldPhone.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف غير صالح.'**
  String get suppliers_fieldPhone;

  /// No description provided for @suppliers_fieldEmail.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني غير صالح.'**
  String get suppliers_fieldEmail;

  /// No description provided for @suppliers_fieldTerms.
  ///
  /// In ar, this message translates to:
  /// **'استخدم من 0 إلى 365 يوماً.'**
  String get suppliers_fieldTerms;

  /// No description provided for @suppliers_fieldAmount.
  ///
  /// In ar, this message translates to:
  /// **'أدخل مبلغاً بمنزلتين عشريتين على الأكثر.'**
  String get suppliers_fieldAmount;

  /// No description provided for @suppliers_active.
  ///
  /// In ar, this message translates to:
  /// **'نشط'**
  String get suppliers_active;

  /// No description provided for @suppliers_inactive.
  ///
  /// In ar, this message translates to:
  /// **'موقوف'**
  String get suppliers_inactive;

  /// No description provided for @suppliers_deactivate.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف المورد'**
  String get suppliers_deactivate;

  /// No description provided for @suppliers_deactivateTitle.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف هذا المورد؟'**
  String get suppliers_deactivateTitle;

  /// No description provided for @suppliers_deactivateBody.
  ///
  /// In ar, this message translates to:
  /// **'يبقى السجل والفواتير، ولا يمكن إنشاء مستندات جديدة له.'**
  String get suppliers_deactivateBody;

  /// No description provided for @suppliers_deactivated.
  ///
  /// In ar, this message translates to:
  /// **'تم إيقاف المورد.'**
  String get suppliers_deactivated;

  /// No description provided for @suppliers_statement.
  ///
  /// In ar, this message translates to:
  /// **'كشف الحساب'**
  String get suppliers_statement;

  /// No description provided for @suppliers_statementTitle.
  ///
  /// In ar, this message translates to:
  /// **'كشف حساب المورد'**
  String get suppliers_statementTitle;

  /// No description provided for @suppliers_statementEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حركات في هذه العملة.'**
  String get suppliers_statementEmpty;

  /// No description provided for @suppliers_statementShareCsv.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة CSV'**
  String get suppliers_statementShareCsv;

  /// No description provided for @suppliers_statementCsvCopied.
  ///
  /// In ar, this message translates to:
  /// **'تم نسخ ملف CSV.'**
  String get suppliers_statementCsvCopied;

  /// No description provided for @suppliers_statementCsvFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر إنشاء ملف CSV.'**
  String get suppliers_statementCsvFailed;

  /// No description provided for @suppliers_openingBalance.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد الافتتاحي'**
  String get suppliers_openingBalance;

  /// No description provided for @suppliers_openingBalanceBody.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ موقّع. الموجب هو ما علينا للمورد.'**
  String get suppliers_openingBalanceBody;

  /// No description provided for @suppliers_openingBalanceSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل الرصيد الافتتاحي.'**
  String get suppliers_openingBalanceSaved;

  /// No description provided for @suppliers_openingBalanceExists.
  ///
  /// In ar, this message translates to:
  /// **'لهذا المورد حركات. أتسجيل الرصيد الافتتاحي رغم ذلك؟'**
  String get suppliers_openingBalanceExists;

  /// No description provided for @suppliers_openingBalanceAlready.
  ///
  /// In ar, this message translates to:
  /// **'سُجّل رصيد افتتاحي لهذه العملة من قبل.'**
  String get suppliers_openingBalanceAlready;

  /// No description provided for @suppliers_amount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get suppliers_amount;

  /// No description provided for @suppliers_date.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ'**
  String get suppliers_date;

  /// No description provided for @suppliers_note.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة'**
  String get suppliers_note;

  /// No description provided for @suppliers_currency.
  ///
  /// In ar, this message translates to:
  /// **'العملة'**
  String get suppliers_currency;

  /// No description provided for @suppliers_opening.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد قبل الحركات'**
  String get suppliers_opening;

  /// No description provided for @suppliers_closing.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد بعد الحركات'**
  String get suppliers_closing;

  /// No description provided for @suppliers_entries.
  ///
  /// In ar, this message translates to:
  /// **'الحركات'**
  String get suppliers_entries;

  /// No description provided for @suppliers_entryOpeningBalance.
  ///
  /// In ar, this message translates to:
  /// **'رصيد افتتاحي'**
  String get suppliers_entryOpeningBalance;

  /// No description provided for @suppliers_entryInvoice.
  ///
  /// In ar, this message translates to:
  /// **'فاتورة شراء'**
  String get suppliers_entryInvoice;

  /// No description provided for @suppliers_entryInvoiceCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء فاتورة شراء'**
  String get suppliers_entryInvoiceCancel;

  /// No description provided for @suppliers_entryPayment.
  ///
  /// In ar, this message translates to:
  /// **'دفعة للمورد'**
  String get suppliers_entryPayment;

  /// No description provided for @suppliers_entryPaymentVoid.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء دفعة'**
  String get suppliers_entryPaymentVoid;

  /// No description provided for @suppliers_entryAdjustment.
  ///
  /// In ar, this message translates to:
  /// **'تسوية'**
  String get suppliers_entryAdjustment;

  /// No description provided for @procurement_invoices.
  ///
  /// In ar, this message translates to:
  /// **'فواتير الشراء'**
  String get procurement_invoices;

  /// No description provided for @purchase_title.
  ///
  /// In ar, this message translates to:
  /// **'فاتورة شراء'**
  String get purchase_title;

  /// No description provided for @purchase_new.
  ///
  /// In ar, this message translates to:
  /// **'فاتورة شراء جديدة'**
  String get purchase_new;

  /// No description provided for @purchase_edit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الفاتورة'**
  String get purchase_edit;

  /// No description provided for @purchase_empty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد فواتير شراء'**
  String get purchase_empty;

  /// No description provided for @purchase_emptyBody.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ بفاتورة شراء لمورد نشط.'**
  String get purchase_emptyBody;

  /// No description provided for @purchase_statusDraft.
  ///
  /// In ar, this message translates to:
  /// **'مسودة'**
  String get purchase_statusDraft;

  /// No description provided for @purchase_statusConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'مؤكدة'**
  String get purchase_statusConfirmed;

  /// No description provided for @purchase_statusCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغاة'**
  String get purchase_statusCancelled;

  /// No description provided for @purchase_inventoryNotRequired.
  ///
  /// In ar, this message translates to:
  /// **'المخزون غير مطلوب'**
  String get purchase_inventoryNotRequired;

  /// No description provided for @purchase_inventoryPending.
  ///
  /// In ar, this message translates to:
  /// **'المخزون قيد التطبيق'**
  String get purchase_inventoryPending;

  /// No description provided for @purchase_inventoryApplied.
  ///
  /// In ar, this message translates to:
  /// **'طُبّق المخزون'**
  String get purchase_inventoryApplied;

  /// No description provided for @purchase_inventoryFailed.
  ///
  /// In ar, this message translates to:
  /// **'فشل تطبيق المخزون'**
  String get purchase_inventoryFailed;

  /// No description provided for @purchase_paymentUnpaid.
  ///
  /// In ar, this message translates to:
  /// **'غير مدفوعة'**
  String get purchase_paymentUnpaid;

  /// No description provided for @purchase_paymentPartial.
  ///
  /// In ar, this message translates to:
  /// **'مدفوعة جزئياً'**
  String get purchase_paymentPartial;

  /// No description provided for @purchase_paymentPaid.
  ///
  /// In ar, this message translates to:
  /// **'مدفوعة'**
  String get purchase_paymentPaid;

  /// No description provided for @purchase_supplier.
  ///
  /// In ar, this message translates to:
  /// **'المورد'**
  String get purchase_supplier;

  /// No description provided for @purchase_supplierInvoiceNo.
  ///
  /// In ar, this message translates to:
  /// **'رقم فاتورة المورد'**
  String get purchase_supplierInvoiceNo;

  /// No description provided for @purchase_date.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الفاتورة'**
  String get purchase_date;

  /// No description provided for @purchase_dueDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الاستحقاق'**
  String get purchase_dueDate;

  /// No description provided for @purchase_currency.
  ///
  /// In ar, this message translates to:
  /// **'العملة'**
  String get purchase_currency;

  /// No description provided for @purchase_fxRate.
  ///
  /// In ar, this message translates to:
  /// **'سعر الصرف'**
  String get purchase_fxRate;

  /// No description provided for @purchase_tax.
  ///
  /// In ar, this message translates to:
  /// **'الضريبة'**
  String get purchase_tax;

  /// No description provided for @purchase_note.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة'**
  String get purchase_note;

  /// No description provided for @purchase_lines.
  ///
  /// In ar, this message translates to:
  /// **'الأسطر'**
  String get purchase_lines;

  /// No description provided for @purchase_addLine.
  ///
  /// In ar, this message translates to:
  /// **'إضافة سطر'**
  String get purchase_addLine;

  /// No description provided for @purchase_removeLine.
  ///
  /// In ar, this message translates to:
  /// **'حذف السطر'**
  String get purchase_removeLine;

  /// No description provided for @purchase_item.
  ///
  /// In ar, this message translates to:
  /// **'الصنف'**
  String get purchase_item;

  /// No description provided for @purchase_quantity.
  ///
  /// In ar, this message translates to:
  /// **'الكمية'**
  String get purchase_quantity;

  /// No description provided for @purchase_unitCost.
  ///
  /// In ar, this message translates to:
  /// **'سعر الوحدة'**
  String get purchase_unitCost;

  /// No description provided for @purchase_lineTotal.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي السطر'**
  String get purchase_lineTotal;

  /// No description provided for @purchase_subtotal.
  ///
  /// In ar, this message translates to:
  /// **'المجموع الفرعي'**
  String get purchase_subtotal;

  /// No description provided for @purchase_total.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي'**
  String get purchase_total;

  /// No description provided for @purchase_totalBase.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي بالعملة الأساسية'**
  String get purchase_totalBase;

  /// No description provided for @purchase_paid.
  ///
  /// In ar, this message translates to:
  /// **'المدفوع'**
  String get purchase_paid;

  /// No description provided for @purchase_save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ المسودة'**
  String get purchase_save;

  /// No description provided for @purchase_saved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ المسودة.'**
  String get purchase_saved;

  /// No description provided for @purchase_confirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الفاتورة'**
  String get purchase_confirm;

  /// No description provided for @purchase_confirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد هذه الفاتورة؟'**
  String get purchase_confirmTitle;

  /// No description provided for @purchase_confirmBody.
  ///
  /// In ar, this message translates to:
  /// **'تُسجَّل الفاتورة في دفتر المورد، ويُطبَّق المخزون بعدها.'**
  String get purchase_confirmBody;

  /// No description provided for @purchase_confirmed.
  ///
  /// In ar, this message translates to:
  /// **'تم تأكيد الفاتورة.'**
  String get purchase_confirmed;

  /// No description provided for @purchase_cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الفاتورة'**
  String get purchase_cancel;

  /// No description provided for @purchase_cancelTitle.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء هذه الفاتورة؟'**
  String get purchase_cancelTitle;

  /// No description provided for @purchase_cancelBody.
  ///
  /// In ar, this message translates to:
  /// **'تُعكس الفاتورة في دفتر المورد.'**
  String get purchase_cancelBody;

  /// No description provided for @purchase_cancelled.
  ///
  /// In ar, this message translates to:
  /// **'تم إلغاء الفاتورة.'**
  String get purchase_cancelled;

  /// No description provided for @purchase_retry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة تطبيق المخزون'**
  String get purchase_retry;

  /// No description provided for @purchase_retried.
  ///
  /// In ar, this message translates to:
  /// **'أُعيد إرسال تطبيق المخزون.'**
  String get purchase_retried;

  /// No description provided for @purchase_stockError.
  ///
  /// In ar, this message translates to:
  /// **'سبب فشل المخزون'**
  String get purchase_stockError;

  /// No description provided for @purchase_needSupplier.
  ///
  /// In ar, this message translates to:
  /// **'اختر مورداً أولاً.'**
  String get purchase_needSupplier;

  /// No description provided for @purchase_needLines.
  ///
  /// In ar, this message translates to:
  /// **'أضف سطراً واحداً على الأقل بكمية وسعر صحيحين.'**
  String get purchase_needLines;

  /// No description provided for @purchase_fieldQuantity.
  ///
  /// In ar, this message translates to:
  /// **'أدخل كمية أكبر من صفر.'**
  String get purchase_fieldQuantity;

  /// No description provided for @purchase_fieldCost.
  ///
  /// In ar, this message translates to:
  /// **'أدخل مبلغاً صحيحاً.'**
  String get purchase_fieldCost;

  /// No description provided for @purchase_fieldFx.
  ///
  /// In ar, this message translates to:
  /// **'أدخل سعر صرف أكبر من صفر.'**
  String get purchase_fieldFx;

  /// No description provided for @purchase_pickItem.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن صنف'**
  String get purchase_pickItem;

  /// No description provided for @purchase_noItems.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أصناف مطابقة.'**
  String get purchase_noItems;

  /// No description provided for @procurement_payments.
  ///
  /// In ar, this message translates to:
  /// **'دفعات الموردين'**
  String get procurement_payments;

  /// No description provided for @supplierPayments_title.
  ///
  /// In ar, this message translates to:
  /// **'دفعة مورد'**
  String get supplierPayments_title;

  /// No description provided for @supplierPayments_new.
  ///
  /// In ar, this message translates to:
  /// **'دفعة جديدة'**
  String get supplierPayments_new;

  /// No description provided for @supplierPayments_empty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد دفعات'**
  String get supplierPayments_empty;

  /// No description provided for @supplierPayments_emptyBody.
  ///
  /// In ar, this message translates to:
  /// **'سجّل أول دفعة لمورد.'**
  String get supplierPayments_emptyBody;

  /// No description provided for @supplierPayments_statusConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'مؤكدة'**
  String get supplierPayments_statusConfirmed;

  /// No description provided for @supplierPayments_statusVoided.
  ///
  /// In ar, this message translates to:
  /// **'ملغاة'**
  String get supplierPayments_statusVoided;

  /// No description provided for @supplierPayments_methodCash.
  ///
  /// In ar, this message translates to:
  /// **'نقداً'**
  String get supplierPayments_methodCash;

  /// No description provided for @supplierPayments_methodBankTransfer.
  ///
  /// In ar, this message translates to:
  /// **'حوالة بنكية'**
  String get supplierPayments_methodBankTransfer;

  /// No description provided for @supplierPayments_methodOther.
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get supplierPayments_methodOther;

  /// No description provided for @supplierPayments_method.
  ///
  /// In ar, this message translates to:
  /// **'طريقة الدفع'**
  String get supplierPayments_method;

  /// No description provided for @supplierPayments_account.
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get supplierPayments_account;

  /// No description provided for @supplierPayments_noAccount.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد حساب للدفع.'**
  String get supplierPayments_noAccount;

  /// No description provided for @supplierPayments_tender.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ المسلَّم'**
  String get supplierPayments_tender;

  /// No description provided for @supplierPayments_settle.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ المسدَّد'**
  String get supplierPayments_settle;

  /// No description provided for @supplierPayments_reference.
  ///
  /// In ar, this message translates to:
  /// **'المرجع'**
  String get supplierPayments_reference;

  /// No description provided for @supplierPayments_unallocated.
  ///
  /// In ar, this message translates to:
  /// **'غير مخصّص'**
  String get supplierPayments_unallocated;

  /// No description provided for @supplierPayments_allocations.
  ///
  /// In ar, this message translates to:
  /// **'التخصيصات'**
  String get supplierPayments_allocations;

  /// No description provided for @supplierPayments_allocate.
  ///
  /// In ar, this message translates to:
  /// **'تخصيص لفواتير'**
  String get supplierPayments_allocate;

  /// No description provided for @supplierPayments_autoAllocate.
  ///
  /// In ar, this message translates to:
  /// **'يخصّص الخادم أقدم الفواتير أولاً، ويبقى الفائض رصيداً.'**
  String get supplierPayments_autoAllocate;

  /// No description provided for @supplierPayments_save.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدفعة'**
  String get supplierPayments_save;

  /// No description provided for @supplierPayments_saved.
  ///
  /// In ar, this message translates to:
  /// **'سُجّلت الدفعة.'**
  String get supplierPayments_saved;

  /// No description provided for @supplierPayments_void.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الدفعة'**
  String get supplierPayments_void;

  /// No description provided for @supplierPayments_voidTitle.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء هذه الدفعة؟'**
  String get supplierPayments_voidTitle;

  /// No description provided for @supplierPayments_voidBody.
  ///
  /// In ar, this message translates to:
  /// **'تُعكس الدفعة وتعود فواتيرها غير مسددة.'**
  String get supplierPayments_voidBody;

  /// No description provided for @supplierPayments_voided.
  ///
  /// In ar, this message translates to:
  /// **'أُلغيت الدفعة.'**
  String get supplierPayments_voided;

  /// No description provided for @supplierPayments_needAmount.
  ///
  /// In ar, this message translates to:
  /// **'أدخل مبلغاً أكبر من صفر.'**
  String get supplierPayments_needAmount;

  /// No description provided for @supplierPayments_needAccount.
  ///
  /// In ar, this message translates to:
  /// **'اختر حساباً أولاً.'**
  String get supplierPayments_needAccount;

  /// No description provided for @supplierPayments_needSupplier.
  ///
  /// In ar, this message translates to:
  /// **'اختر مورداً أولاً.'**
  String get supplierPayments_needSupplier;

  /// No description provided for @supplierPayments_date.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الدفعة'**
  String get supplierPayments_date;

  /// No description provided for @production_title.
  ///
  /// In ar, this message translates to:
  /// **'الإنتاج'**
  String get production_title;

  /// No description provided for @production_equipment.
  ///
  /// In ar, this message translates to:
  /// **'المعدات'**
  String get production_equipment;

  /// No description provided for @production_boms.
  ///
  /// In ar, this message translates to:
  /// **'الوصفات'**
  String get production_boms;

  /// No description provided for @production_runs.
  ///
  /// In ar, this message translates to:
  /// **'دورات الإنتاج'**
  String get production_runs;

  /// No description provided for @production_fuel.
  ///
  /// In ar, this message translates to:
  /// **'الوقود'**
  String get production_fuel;

  /// No description provided for @production_reports.
  ///
  /// In ar, this message translates to:
  /// **'تقارير الإنتاج'**
  String get production_reports;

  /// No description provided for @production_pickItem.
  ///
  /// In ar, this message translates to:
  /// **'اختر صنفاً'**
  String get production_pickItem;

  /// No description provided for @production_noItems.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد صنف مطابق.'**
  String get production_noItems;

  /// No description provided for @equipment_title.
  ///
  /// In ar, this message translates to:
  /// **'المعدات'**
  String get equipment_title;

  /// No description provided for @equipment_searchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث في المعدات'**
  String get equipment_searchHint;

  /// No description provided for @equipment_empty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد معدات بعد'**
  String get equipment_empty;

  /// No description provided for @equipment_emptyBody.
  ///
  /// In ar, this message translates to:
  /// **'أضف أول فرن أو آلة لتسميتها في دورات الإنتاج.'**
  String get equipment_emptyBody;

  /// No description provided for @equipment_new.
  ///
  /// In ar, this message translates to:
  /// **'معدة جديدة'**
  String get equipment_new;

  /// No description provided for @equipment_edit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل المعدة'**
  String get equipment_edit;

  /// No description provided for @equipment_code.
  ///
  /// In ar, this message translates to:
  /// **'الرمز'**
  String get equipment_code;

  /// No description provided for @equipment_name.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get equipment_name;

  /// No description provided for @equipment_type.
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get equipment_type;

  /// No description provided for @equipment_status.
  ///
  /// In ar, this message translates to:
  /// **'الحالة'**
  String get equipment_status;

  /// No description provided for @equipment_defaultFuel.
  ///
  /// In ar, this message translates to:
  /// **'صنف الوقود الافتراضي'**
  String get equipment_defaultFuel;

  /// No description provided for @equipment_noFuel.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد صنف وقود'**
  String get equipment_noFuel;

  /// No description provided for @equipment_fuelSet.
  ///
  /// In ar, this message translates to:
  /// **'تم تعيين صنف الوقود'**
  String get equipment_fuelSet;

  /// No description provided for @equipment_clearFuel.
  ///
  /// In ar, this message translates to:
  /// **'إزالة صنف الوقود'**
  String get equipment_clearFuel;

  /// No description provided for @equipment_notes.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات'**
  String get equipment_notes;

  /// No description provided for @equipment_save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get equipment_save;

  /// No description provided for @equipment_created.
  ///
  /// In ar, this message translates to:
  /// **'أُضيفت المعدة.'**
  String get equipment_created;

  /// No description provided for @equipment_updated.
  ///
  /// In ar, this message translates to:
  /// **'حُدّثت المعدة.'**
  String get equipment_updated;

  /// No description provided for @equipment_needCode.
  ///
  /// In ar, this message translates to:
  /// **'أدخل الرمز.'**
  String get equipment_needCode;

  /// No description provided for @equipment_needName.
  ///
  /// In ar, this message translates to:
  /// **'أدخل الاسم.'**
  String get equipment_needName;

  /// No description provided for @equipment_fieldCode.
  ///
  /// In ar, this message translates to:
  /// **'استخدم 1 إلى 20 حرفاً أو رقماً أو نقطة أو شرطة أو شرطة سفلية.'**
  String get equipment_fieldCode;

  /// No description provided for @equipment_showRetired.
  ///
  /// In ar, this message translates to:
  /// **'إظهار المتقاعدة'**
  String get equipment_showRetired;

  /// No description provided for @equipment_typeMachine.
  ///
  /// In ar, this message translates to:
  /// **'آلة'**
  String get equipment_typeMachine;

  /// No description provided for @equipment_typeGenerator.
  ///
  /// In ar, this message translates to:
  /// **'مولّد'**
  String get equipment_typeGenerator;

  /// No description provided for @equipment_typeMold.
  ///
  /// In ar, this message translates to:
  /// **'قالب'**
  String get equipment_typeMold;

  /// No description provided for @equipment_typeVehicle.
  ///
  /// In ar, this message translates to:
  /// **'مركبة'**
  String get equipment_typeVehicle;

  /// No description provided for @equipment_typeOther.
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get equipment_typeOther;

  /// No description provided for @equipment_statusActive.
  ///
  /// In ar, this message translates to:
  /// **'فعّالة'**
  String get equipment_statusActive;

  /// No description provided for @equipment_statusMaintenance.
  ///
  /// In ar, this message translates to:
  /// **'صيانة'**
  String get equipment_statusMaintenance;

  /// No description provided for @equipment_statusRetired.
  ///
  /// In ar, this message translates to:
  /// **'متقاعدة'**
  String get equipment_statusRetired;

  /// No description provided for @bom_title.
  ///
  /// In ar, this message translates to:
  /// **'الوصفة'**
  String get bom_title;

  /// No description provided for @bom_empty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد وصفات بعد'**
  String get bom_empty;

  /// No description provided for @bom_emptyBody.
  ///
  /// In ar, this message translates to:
  /// **'تسرد الوصفة المواد التي يحتاجها صنف نهائي واحد.'**
  String get bom_emptyBody;

  /// No description provided for @bom_new.
  ///
  /// In ar, this message translates to:
  /// **'وصفة جديدة'**
  String get bom_new;

  /// No description provided for @bom_edit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الوصفة'**
  String get bom_edit;

  /// No description provided for @bom_finishedItem.
  ///
  /// In ar, this message translates to:
  /// **'الصنف النهائي'**
  String get bom_finishedItem;

  /// No description provided for @bom_needItem.
  ///
  /// In ar, this message translates to:
  /// **'اختر الصنف النهائي.'**
  String get bom_needItem;

  /// No description provided for @bom_name.
  ///
  /// In ar, this message translates to:
  /// **'اسم الوصفة'**
  String get bom_name;

  /// No description provided for @bom_notes.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات'**
  String get bom_notes;

  /// No description provided for @bom_components.
  ///
  /// In ar, this message translates to:
  /// **'المكوّنات'**
  String get bom_components;

  /// No description provided for @bom_addComponent.
  ///
  /// In ar, this message translates to:
  /// **'إضافة مكوّن'**
  String get bom_addComponent;

  /// No description provided for @bom_quantityPerUnit.
  ///
  /// In ar, this message translates to:
  /// **'الكمية لكل وحدة'**
  String get bom_quantityPerUnit;

  /// No description provided for @bom_wastePercent.
  ///
  /// In ar, this message translates to:
  /// **'الهدر %'**
  String get bom_wastePercent;

  /// No description provided for @bom_removeComponent.
  ///
  /// In ar, this message translates to:
  /// **'إزالة المكوّن'**
  String get bom_removeComponent;

  /// No description provided for @bom_save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get bom_save;

  /// No description provided for @bom_created.
  ///
  /// In ar, this message translates to:
  /// **'أُنشئت الوصفة.'**
  String get bom_created;

  /// No description provided for @bom_updated.
  ///
  /// In ar, this message translates to:
  /// **'حُدّثت الوصفة.'**
  String get bom_updated;

  /// No description provided for @bom_activated.
  ///
  /// In ar, this message translates to:
  /// **'الوصفة فعّالة.'**
  String get bom_activated;

  /// No description provided for @bom_activate.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل الوصفة'**
  String get bom_activate;

  /// No description provided for @bom_activateTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل هذه الوصفة؟'**
  String get bom_activateTitle;

  /// No description provided for @bom_activateBody.
  ///
  /// In ar, this message translates to:
  /// **'تُؤرشف الوصفة الفعّالة لهذا الصنف. الدورات الجديدة تستخدم هذه الوصفة.'**
  String get bom_activateBody;

  /// No description provided for @bom_needComponents.
  ///
  /// In ar, this message translates to:
  /// **'أضف مكوّناً واحداً على الأقل بكمية أكبر من صفر.'**
  String get bom_needComponents;

  /// No description provided for @bom_duplicate.
  ///
  /// In ar, this message translates to:
  /// **'هذا المكوّن موجود في الوصفة.'**
  String get bom_duplicate;

  /// No description provided for @bom_version.
  ///
  /// In ar, this message translates to:
  /// **'الإصدار'**
  String get bom_version;

  /// No description provided for @bom_activatedAt.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ التفعيل'**
  String get bom_activatedAt;

  /// No description provided for @bom_cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get bom_cancel;

  /// No description provided for @bom_confirm.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل'**
  String get bom_confirm;

  /// No description provided for @bom_statusDraft.
  ///
  /// In ar, this message translates to:
  /// **'مسودة'**
  String get bom_statusDraft;

  /// No description provided for @bom_statusActive.
  ///
  /// In ar, this message translates to:
  /// **'فعّالة'**
  String get bom_statusActive;

  /// No description provided for @bom_statusArchived.
  ///
  /// In ar, this message translates to:
  /// **'مؤرشفة'**
  String get bom_statusArchived;

  /// No description provided for @run_title.
  ///
  /// In ar, this message translates to:
  /// **'دورة تشغيل'**
  String get run_title;

  /// No description provided for @run_new.
  ///
  /// In ar, this message translates to:
  /// **'تخطيط دورة'**
  String get run_new;

  /// No description provided for @run_empty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد دورات تشغيل'**
  String get run_empty;

  /// No description provided for @run_emptyBody.
  ///
  /// In ar, this message translates to:
  /// **'خطّط دورة لاستهلاك مكوّنات الوصفة.'**
  String get run_emptyBody;

  /// No description provided for @run_needsResend.
  ///
  /// In ar, this message translates to:
  /// **'بحاجة إلى إعادة إرسال'**
  String get run_needsResend;

  /// No description provided for @run_statusPlanned.
  ///
  /// In ar, this message translates to:
  /// **'مخطّطة'**
  String get run_statusPlanned;

  /// No description provided for @run_statusInProgress.
  ///
  /// In ar, this message translates to:
  /// **'قيد التنفيذ'**
  String get run_statusInProgress;

  /// No description provided for @run_statusCompleted.
  ///
  /// In ar, this message translates to:
  /// **'مكتملة'**
  String get run_statusCompleted;

  /// No description provided for @run_statusCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغاة'**
  String get run_statusCancelled;

  /// No description provided for @run_statusReversed.
  ///
  /// In ar, this message translates to:
  /// **'معكوسة'**
  String get run_statusReversed;

  /// No description provided for @run_inventory.
  ///
  /// In ar, this message translates to:
  /// **'ترحيل المخزون'**
  String get run_inventory;

  /// No description provided for @run_inventoryNotRequired.
  ///
  /// In ar, this message translates to:
  /// **'لا يتطلب مخزوناً'**
  String get run_inventoryNotRequired;

  /// No description provided for @run_inventoryPending.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ ترحيل المخزون'**
  String get run_inventoryPending;

  /// No description provided for @run_inventoryApplied.
  ///
  /// In ar, this message translates to:
  /// **'رُحّل المخزون'**
  String get run_inventoryApplied;

  /// No description provided for @run_inventoryFailed.
  ///
  /// In ar, this message translates to:
  /// **'فشل ترحيل المخزون'**
  String get run_inventoryFailed;

  /// No description provided for @run_inventoryFailedTitle.
  ///
  /// In ar, this message translates to:
  /// **'فشل ترحيل المخزون'**
  String get run_inventoryFailedTitle;

  /// No description provided for @run_bom.
  ///
  /// In ar, this message translates to:
  /// **'الوصفة'**
  String get run_bom;

  /// No description provided for @run_pickBom.
  ///
  /// In ar, this message translates to:
  /// **'اختر وصفة فعّالة'**
  String get run_pickBom;

  /// No description provided for @run_selectBom.
  ///
  /// In ar, this message translates to:
  /// **'اختر وصفة فعّالة'**
  String get run_selectBom;

  /// No description provided for @run_noBoms.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد وصفة فعّالة بعد. فعّل وصفة أولاً.'**
  String get run_noBoms;

  /// No description provided for @run_goodQty.
  ///
  /// In ar, this message translates to:
  /// **'الكمية السليمة'**
  String get run_goodQty;

  /// No description provided for @run_rejectQty.
  ///
  /// In ar, this message translates to:
  /// **'الكمية المرفوضة'**
  String get run_rejectQty;

  /// No description provided for @run_equipment.
  ///
  /// In ar, this message translates to:
  /// **'المعدّة'**
  String get run_equipment;

  /// No description provided for @run_pickEquipment.
  ///
  /// In ar, this message translates to:
  /// **'اختر المعدّة'**
  String get run_pickEquipment;

  /// No description provided for @run_shift.
  ///
  /// In ar, this message translates to:
  /// **'الوردية'**
  String get run_shift;

  /// No description provided for @run_plannedDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ التخطيط'**
  String get run_plannedDate;

  /// No description provided for @run_businessDate.
  ///
  /// In ar, this message translates to:
  /// **'يوم العمل'**
  String get run_businessDate;

  /// No description provided for @run_note.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة'**
  String get run_note;

  /// No description provided for @run_planSave.
  ///
  /// In ar, this message translates to:
  /// **'خطّط الدورة'**
  String get run_planSave;

  /// No description provided for @run_needOutput.
  ///
  /// In ar, this message translates to:
  /// **'اختر وصفة وأدخل كمية أكبر من صفر.'**
  String get run_needOutput;

  /// No description provided for @run_planned.
  ///
  /// In ar, this message translates to:
  /// **'تم تخطيط الدورة.'**
  String get run_planned;

  /// No description provided for @run_outputs.
  ///
  /// In ar, this message translates to:
  /// **'الناتج'**
  String get run_outputs;

  /// No description provided for @run_materials.
  ///
  /// In ar, this message translates to:
  /// **'المكوّنات'**
  String get run_materials;

  /// No description provided for @run_actual.
  ///
  /// In ar, this message translates to:
  /// **'الفعلي'**
  String get run_actual;

  /// No description provided for @run_variance.
  ///
  /// In ar, this message translates to:
  /// **'الفرق'**
  String get run_variance;

  /// No description provided for @run_costs.
  ///
  /// In ar, this message translates to:
  /// **'التكاليف'**
  String get run_costs;

  /// No description provided for @run_materialCost.
  ///
  /// In ar, this message translates to:
  /// **'تكلفة المواد'**
  String get run_materialCost;

  /// No description provided for @run_extraCost.
  ///
  /// In ar, this message translates to:
  /// **'تكلفة إضافية'**
  String get run_extraCost;

  /// No description provided for @run_totalCost.
  ///
  /// In ar, this message translates to:
  /// **'التكلفة الإجمالية'**
  String get run_totalCost;

  /// No description provided for @run_start.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ'**
  String get run_start;

  /// No description provided for @run_complete.
  ///
  /// In ar, this message translates to:
  /// **'أكمل'**
  String get run_complete;

  /// No description provided for @run_completeTitle.
  ///
  /// In ar, this message translates to:
  /// **'أكمل الدورة'**
  String get run_completeTitle;

  /// No description provided for @run_completeBody.
  ///
  /// In ar, this message translates to:
  /// **'أدخل ما قمت بعدّه. يبدأ ترحيل المخزون عند التأكيد.'**
  String get run_completeBody;

  /// No description provided for @run_needActual.
  ///
  /// In ar, this message translates to:
  /// **'أدخل كمية صحيحة في كل سطر.'**
  String get run_needActual;

  /// No description provided for @run_started.
  ///
  /// In ar, this message translates to:
  /// **'بدأت الدورة.'**
  String get run_started;

  /// No description provided for @run_completed.
  ///
  /// In ar, this message translates to:
  /// **'اكتملت الدورة.'**
  String get run_completed;

  /// No description provided for @run_cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الدورة'**
  String get run_cancel;

  /// No description provided for @run_cancelBody.
  ///
  /// In ar, this message translates to:
  /// **'تتوقف الدورة. لا يمكن متابعة دورة بدأت.'**
  String get run_cancelBody;

  /// No description provided for @run_cancelled.
  ///
  /// In ar, this message translates to:
  /// **'أُلغيت الدورة.'**
  String get run_cancelled;

  /// No description provided for @run_cancelReason.
  ///
  /// In ar, this message translates to:
  /// **'سبب الإلغاء'**
  String get run_cancelReason;

  /// No description provided for @run_resend.
  ///
  /// In ar, this message translates to:
  /// **'أعد إرسال ترحيل المخزون'**
  String get run_resend;

  /// No description provided for @run_resendTitle.
  ///
  /// In ar, this message translates to:
  /// **'إعادة إرسال ترحيل المخزون؟'**
  String get run_resendTitle;

  /// No description provided for @run_resendBody.
  ///
  /// In ar, this message translates to:
  /// **'يرحّل الخادم آثار المخزون للدورة مرة أخرى بنفس السجل.'**
  String get run_resendBody;

  /// No description provided for @run_resent.
  ///
  /// In ar, this message translates to:
  /// **'أُعيد إرسال ترحيل المخزون.'**
  String get run_resent;

  /// No description provided for @run_reverse.
  ///
  /// In ar, this message translates to:
  /// **'عكس الدورة'**
  String get run_reverse;

  /// No description provided for @run_reverseTitle.
  ///
  /// In ar, this message translates to:
  /// **'عكس هذه الدورة؟'**
  String get run_reverseTitle;

  /// No description provided for @run_reverseBody.
  ///
  /// In ar, this message translates to:
  /// **'تُلغى حركة المخزون وتُغلق الدورة. لا يمكن التراجع عن ذلك.'**
  String get run_reverseBody;

  /// No description provided for @run_reversed.
  ///
  /// In ar, this message translates to:
  /// **'عُكست الدورة.'**
  String get run_reversed;

  /// No description provided for @run_continue.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get run_continue;

  /// No description provided for @run_startedAt.
  ///
  /// In ar, this message translates to:
  /// **'بدأت'**
  String get run_startedAt;

  /// No description provided for @run_completedAt.
  ///
  /// In ar, this message translates to:
  /// **'اكتملت'**
  String get run_completedAt;

  /// No description provided for @fuel_title.
  ///
  /// In ar, this message translates to:
  /// **'الوقود'**
  String get fuel_title;

  /// No description provided for @fuel_new.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل وقود'**
  String get fuel_new;

  /// No description provided for @fuel_empty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد سجلات وقود'**
  String get fuel_empty;

  /// No description provided for @fuel_emptyBody.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الديزل أو البنزين على المعدّة لتبقى تكلفتها دقيقة.'**
  String get fuel_emptyBody;

  /// No description provided for @fuel_equipment.
  ///
  /// In ar, this message translates to:
  /// **'المعدّة'**
  String get fuel_equipment;

  /// No description provided for @fuel_item.
  ///
  /// In ar, this message translates to:
  /// **'صنف الوقود'**
  String get fuel_item;

  /// No description provided for @fuel_quantity.
  ///
  /// In ar, this message translates to:
  /// **'الكمية'**
  String get fuel_quantity;

  /// No description provided for @fuel_date.
  ///
  /// In ar, this message translates to:
  /// **'يوم العمل'**
  String get fuel_date;

  /// No description provided for @fuel_hours.
  ///
  /// In ar, this message translates to:
  /// **'ساعات التشغيل'**
  String get fuel_hours;

  /// No description provided for @fuel_note.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة'**
  String get fuel_note;

  /// No description provided for @fuel_save.
  ///
  /// In ar, this message translates to:
  /// **'سجّل'**
  String get fuel_save;

  /// No description provided for @fuel_recorded.
  ///
  /// In ar, this message translates to:
  /// **'حُفظ سجل الوقود.'**
  String get fuel_recorded;

  /// No description provided for @fuel_void.
  ///
  /// In ar, this message translates to:
  /// **'إبطال السجل'**
  String get fuel_void;

  /// No description provided for @fuel_voidBody.
  ///
  /// In ar, this message translates to:
  /// **'يُبطل السجل ويُلغى أثره على المخزون. اذكر السبب.'**
  String get fuel_voidBody;

  /// No description provided for @fuel_voided.
  ///
  /// In ar, this message translates to:
  /// **'أُبطل سجل الوقود.'**
  String get fuel_voided;

  /// No description provided for @fuel_voidReason.
  ///
  /// In ar, this message translates to:
  /// **'سبب الإبطال'**
  String get fuel_voidReason;

  /// No description provided for @fuel_reasonHint.
  ///
  /// In ar, this message translates to:
  /// **'لماذا يُبطل هذا السجل؟'**
  String get fuel_reasonHint;

  /// No description provided for @fuel_unitCost.
  ///
  /// In ar, this message translates to:
  /// **'تكلفة الوحدة'**
  String get fuel_unitCost;

  /// No description provided for @fuel_statusConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'مؤكد'**
  String get fuel_statusConfirmed;

  /// No description provided for @fuel_statusVoided.
  ///
  /// In ar, this message translates to:
  /// **'مبطل'**
  String get fuel_statusVoided;

  /// No description provided for @fuel_needEquipment.
  ///
  /// In ar, this message translates to:
  /// **'اختر المعدّة وصنف الوقود.'**
  String get fuel_needEquipment;

  /// No description provided for @fuel_needQuantity.
  ///
  /// In ar, this message translates to:
  /// **'أدخل كمية صحيحة.'**
  String get fuel_needQuantity;

  /// No description provided for @reports_title.
  ///
  /// In ar, this message translates to:
  /// **'تقارير الإنتاج'**
  String get reports_title;

  /// No description provided for @reports_waste.
  ///
  /// In ar, this message translates to:
  /// **'الهدر'**
  String get reports_waste;

  /// No description provided for @reports_output.
  ///
  /// In ar, this message translates to:
  /// **'الناتج'**
  String get reports_output;

  /// No description provided for @reports_fuel.
  ///
  /// In ar, this message translates to:
  /// **'الوقود'**
  String get reports_fuel;

  /// No description provided for @reports_thisWeek.
  ///
  /// In ar, this message translates to:
  /// **'هذا الأسبوع'**
  String get reports_thisWeek;

  /// No description provided for @reports_thisMonth.
  ///
  /// In ar, this message translates to:
  /// **'هذا الشهر'**
  String get reports_thisMonth;

  /// No description provided for @reports_lastMonth.
  ///
  /// In ar, this message translates to:
  /// **'الشهر الماضي'**
  String get reports_lastMonth;

  /// No description provided for @reports_chooseRange.
  ///
  /// In ar, this message translates to:
  /// **'اختر نطاقاً زمنياً'**
  String get reports_chooseRange;

  /// No description provided for @reports_planned.
  ///
  /// In ar, this message translates to:
  /// **'المخطّط'**
  String get reports_planned;

  /// No description provided for @reports_actual.
  ///
  /// In ar, this message translates to:
  /// **'الفعلي'**
  String get reports_actual;

  /// No description provided for @reports_wasteQty.
  ///
  /// In ar, this message translates to:
  /// **'الهدر'**
  String get reports_wasteQty;

  /// No description provided for @reports_wastePercent.
  ///
  /// In ar, this message translates to:
  /// **'الهدر %'**
  String get reports_wastePercent;

  /// No description provided for @reports_good.
  ///
  /// In ar, this message translates to:
  /// **'سليم'**
  String get reports_good;

  /// No description provided for @reports_reject.
  ///
  /// In ar, this message translates to:
  /// **'مرفوض'**
  String get reports_reject;

  /// No description provided for @reports_runs.
  ///
  /// In ar, this message translates to:
  /// **'الدورات'**
  String get reports_runs;

  /// No description provided for @reports_cost.
  ///
  /// In ar, this message translates to:
  /// **'التكلفة'**
  String get reports_cost;

  /// No description provided for @reports_quantity.
  ///
  /// In ar, this message translates to:
  /// **'الكمية'**
  String get reports_quantity;

  /// No description provided for @reports_logs.
  ///
  /// In ar, this message translates to:
  /// **'السجلات'**
  String get reports_logs;

  /// No description provided for @reports_equipment.
  ///
  /// In ar, this message translates to:
  /// **'المعدّة'**
  String get reports_equipment;

  /// No description provided for @reports_material.
  ///
  /// In ar, this message translates to:
  /// **'المادة'**
  String get reports_material;

  /// No description provided for @reports_item.
  ///
  /// In ar, this message translates to:
  /// **'الصنف'**
  String get reports_item;

  /// No description provided for @reports_run.
  ///
  /// In ar, this message translates to:
  /// **'الدورة'**
  String get reports_run;

  /// No description provided for @reports_rows.
  ///
  /// In ar, this message translates to:
  /// **'الأسطر'**
  String get reports_rows;

  /// No description provided for @reports_share.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة CSV'**
  String get reports_share;

  /// No description provided for @reports_chartWaste.
  ///
  /// In ar, this message translates to:
  /// **'الهدر حسب المادة: المخطّط والفعلي'**
  String get reports_chartWaste;

  /// No description provided for @reports_chartOutput.
  ///
  /// In ar, this message translates to:
  /// **'الناتج حسب الصنف: سليم ومرفوض'**
  String get reports_chartOutput;

  /// No description provided for @reports_chartFuel.
  ///
  /// In ar, this message translates to:
  /// **'الوقود حسب المعدّة'**
  String get reports_chartFuel;

  /// No description provided for @reports_emptyBody.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أسطر في هذه الفترة.'**
  String get reports_emptyBody;

  /// No description provided for @hr_title.
  ///
  /// In ar, this message translates to:
  /// **'الموارد البشرية'**
  String get hr_title;

  /// No description provided for @hr_workers.
  ///
  /// In ar, this message translates to:
  /// **'العاملون'**
  String get hr_workers;

  /// No description provided for @hr_attendance.
  ///
  /// In ar, this message translates to:
  /// **'الحضور'**
  String get hr_attendance;

  /// No description provided for @hr_adjustments.
  ///
  /// In ar, this message translates to:
  /// **'تسويات الأجور'**
  String get hr_adjustments;

  /// No description provided for @hr_payroll.
  ///
  /// In ar, this message translates to:
  /// **'الرواتب'**
  String get hr_payroll;

  /// No description provided for @workers_searchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن عامل'**
  String get workers_searchHint;

  /// No description provided for @workers_empty.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد عاملون بعد'**
  String get workers_empty;

  /// No description provided for @workers_emptyBody.
  ///
  /// In ar, this message translates to:
  /// **'أضف أول عامل لبدء الحضور اليومي.'**
  String get workers_emptyBody;

  /// No description provided for @workers_new.
  ///
  /// In ar, this message translates to:
  /// **'عامل جديد'**
  String get workers_new;

  /// No description provided for @workers_edit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل العامل'**
  String get workers_edit;

  /// No description provided for @workers_detail.
  ///
  /// In ar, this message translates to:
  /// **'العامل'**
  String get workers_detail;

  /// No description provided for @workers_save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ العامل'**
  String get workers_save;

  /// No description provided for @workers_created.
  ///
  /// In ar, this message translates to:
  /// **'أُضيف العامل.'**
  String get workers_created;

  /// No description provided for @workers_updated.
  ///
  /// In ar, this message translates to:
  /// **'حُفظ العامل.'**
  String get workers_updated;

  /// No description provided for @workers_code.
  ///
  /// In ar, this message translates to:
  /// **'الرمز'**
  String get workers_code;

  /// No description provided for @workers_fullName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الكامل'**
  String get workers_fullName;

  /// No description provided for @workers_phone.
  ///
  /// In ar, this message translates to:
  /// **'الهاتف'**
  String get workers_phone;

  /// No description provided for @workers_jobTitle.
  ///
  /// In ar, this message translates to:
  /// **'المسمى الوظيفي'**
  String get workers_jobTitle;

  /// No description provided for @workers_hireDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ التعيين'**
  String get workers_hireDate;

  /// No description provided for @workers_terminationDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ إنهاء الخدمة'**
  String get workers_terminationDate;

  /// No description provided for @workers_status.
  ///
  /// In ar, this message translates to:
  /// **'الحالة'**
  String get workers_status;

  /// No description provided for @workers_payType.
  ///
  /// In ar, this message translates to:
  /// **'نوع الأجر'**
  String get workers_payType;

  /// No description provided for @workers_payTypeDaily.
  ///
  /// In ar, this message translates to:
  /// **'يومي'**
  String get workers_payTypeDaily;

  /// No description provided for @workers_payTypeMonthly.
  ///
  /// In ar, this message translates to:
  /// **'شهري'**
  String get workers_payTypeMonthly;

  /// No description provided for @workers_payCurrency.
  ///
  /// In ar, this message translates to:
  /// **'عملة الأجر'**
  String get workers_payCurrency;

  /// No description provided for @workers_notes.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات'**
  String get workers_notes;

  /// No description provided for @workers_statusActive.
  ///
  /// In ar, this message translates to:
  /// **'نشط'**
  String get workers_statusActive;

  /// No description provided for @workers_statusInactive.
  ///
  /// In ar, this message translates to:
  /// **'غير نشط'**
  String get workers_statusInactive;

  /// No description provided for @workers_statusTerminated.
  ///
  /// In ar, this message translates to:
  /// **'منتهي الخدمة'**
  String get workers_statusTerminated;

  /// No description provided for @workers_rates.
  ///
  /// In ar, this message translates to:
  /// **'سجل الأجور'**
  String get workers_rates;

  /// No description provided for @workers_ratesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد أجر مسجّل'**
  String get workers_ratesEmpty;

  /// No description provided for @workers_ratesEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'أضف أول أجر حتى تستطيع الرواتب دفع هذا العامل.'**
  String get workers_ratesEmptyBody;

  /// No description provided for @workers_addRate.
  ///
  /// In ar, this message translates to:
  /// **'إضافة أجر'**
  String get workers_addRate;

  /// No description provided for @workers_rate.
  ///
  /// In ar, this message translates to:
  /// **'الأجر'**
  String get workers_rate;

  /// No description provided for @workers_rateCurrency.
  ///
  /// In ar, this message translates to:
  /// **'العملة'**
  String get workers_rateCurrency;

  /// No description provided for @workers_effectiveFrom.
  ///
  /// In ar, this message translates to:
  /// **'من'**
  String get workers_effectiveFrom;

  /// No description provided for @workers_effectiveTo.
  ///
  /// In ar, this message translates to:
  /// **'إلى'**
  String get workers_effectiveTo;

  /// No description provided for @workers_rateOpenEnded.
  ///
  /// In ar, this message translates to:
  /// **'ساري حتى الآن'**
  String get workers_rateOpenEnded;

  /// No description provided for @workers_rateSaved.
  ///
  /// In ar, this message translates to:
  /// **'أُضيف الأجر.'**
  String get workers_rateSaved;

  /// No description provided for @workers_rateOverlap.
  ///
  /// In ar, this message translates to:
  /// **'هذه الفترة تتداخل مع فترة أجر موجودة.'**
  String get workers_rateOverlap;

  /// No description provided for @workers_rateInvalidPeriod.
  ///
  /// In ar, this message translates to:
  /// **'يجب ألا يسبق تاريخ النهاية تاريخ البداية.'**
  String get workers_rateInvalidPeriod;

  /// No description provided for @workers_fieldRequired.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحقل مطلوب.'**
  String get workers_fieldRequired;

  /// No description provided for @workers_fieldCode.
  ///
  /// In ar, this message translates to:
  /// **'استخدم 1 إلى 20 حرفاً أو رقماً أو نقطة أو شرطة أو شرطة سفلية.'**
  String get workers_fieldCode;

  /// No description provided for @workers_fieldName.
  ///
  /// In ar, this message translates to:
  /// **'أدخل اسم العامل.'**
  String get workers_fieldName;

  /// No description provided for @workers_fieldJobTitle.
  ///
  /// In ar, this message translates to:
  /// **'أدخل مسمى وظيفي لا يتجاوز 80 حرفاً.'**
  String get workers_fieldJobTitle;

  /// No description provided for @workers_fieldPhone.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقم هاتف لا يتجاوز 20 خانة.'**
  String get workers_fieldPhone;

  /// No description provided for @workers_fieldDate.
  ///
  /// In ar, this message translates to:
  /// **'أدخل تاريخاً صحيحاً.'**
  String get workers_fieldDate;

  /// No description provided for @workers_pickDate.
  ///
  /// In ar, this message translates to:
  /// **'اختر التاريخ'**
  String get workers_pickDate;

  /// No description provided for @workers_clearDate.
  ///
  /// In ar, this message translates to:
  /// **'مسح التاريخ'**
  String get workers_clearDate;

  /// No description provided for @workers_rateInvalid.
  ///
  /// In ar, this message translates to:
  /// **'أدخل مبلغاً أكبر من صفر وبمنزلتين عشريتين كحد أقصى.'**
  String get workers_rateInvalid;

  /// No description provided for @workers_noDate.
  ///
  /// In ar, this message translates to:
  /// **'بلا تاريخ'**
  String get workers_noDate;

  /// No description provided for @attendance_title.
  ///
  /// In ar, this message translates to:
  /// **'الحضور'**
  String get attendance_title;

  /// No description provided for @attendance_previousDay.
  ///
  /// In ar, this message translates to:
  /// **'اليوم السابق'**
  String get attendance_previousDay;

  /// No description provided for @attendance_nextDay.
  ///
  /// In ar, this message translates to:
  /// **'اليوم التالي'**
  String get attendance_nextDay;

  /// No description provided for @attendance_pickDate.
  ///
  /// In ar, this message translates to:
  /// **'اختر يوماً'**
  String get attendance_pickDate;

  /// No description provided for @attendance_present.
  ///
  /// In ar, this message translates to:
  /// **'حاضر'**
  String get attendance_present;

  /// No description provided for @attendance_absent.
  ///
  /// In ar, this message translates to:
  /// **'غائب'**
  String get attendance_absent;

  /// No description provided for @attendance_halfDay.
  ///
  /// In ar, this message translates to:
  /// **'نصف يوم'**
  String get attendance_halfDay;

  /// No description provided for @attendance_paidLeave.
  ///
  /// In ar, this message translates to:
  /// **'إجازة مدفوعة'**
  String get attendance_paidLeave;

  /// No description provided for @attendance_unpaidLeave.
  ///
  /// In ar, this message translates to:
  /// **'إجازة غير مدفوعة'**
  String get attendance_unpaidLeave;

  /// No description provided for @attendance_holiday.
  ///
  /// In ar, this message translates to:
  /// **'عطلة'**
  String get attendance_holiday;

  /// No description provided for @attendance_summaryPresent.
  ///
  /// In ar, this message translates to:
  /// **'حاضر'**
  String get attendance_summaryPresent;

  /// No description provided for @attendance_summaryAbsent.
  ///
  /// In ar, this message translates to:
  /// **'غائب'**
  String get attendance_summaryAbsent;

  /// No description provided for @attendance_summaryOther.
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get attendance_summaryOther;

  /// No description provided for @attendance_summaryUnmarked.
  ///
  /// In ar, this message translates to:
  /// **'غير محدد'**
  String get attendance_summaryUnmarked;

  /// No description provided for @attendance_recorded.
  ///
  /// In ar, this message translates to:
  /// **'مسجّل'**
  String get attendance_recorded;

  /// No description provided for @attendance_saveOne.
  ///
  /// In ar, this message translates to:
  /// **'حفظ هذا العامل'**
  String get attendance_saveOne;

  /// No description provided for @attendance_details.
  ///
  /// In ar, this message translates to:
  /// **'الوقت الإضافي والملاحظة'**
  String get attendance_details;

  /// No description provided for @attendance_correct.
  ///
  /// In ar, this message translates to:
  /// **'تصحيح السجل'**
  String get attendance_correct;

  /// No description provided for @attendance_overtime.
  ///
  /// In ar, this message translates to:
  /// **'ساعات العمل الإضافي'**
  String get attendance_overtime;

  /// No description provided for @attendance_overtimeInvalid.
  ///
  /// In ar, this message translates to:
  /// **'أدخل ساعات حتى 999 وبمنزلتين عشريتين كحد أقصى.'**
  String get attendance_overtimeInvalid;

  /// No description provided for @attendance_note.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة'**
  String get attendance_note;

  /// No description provided for @attendance_submit.
  ///
  /// In ar, this message translates to:
  /// **'حفظ اليوم'**
  String get attendance_submit;

  /// No description provided for @attendance_confirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'حفظ سجل الحضور؟'**
  String get attendance_confirmTitle;

  /// No description provided for @attendance_confirmBody.
  ///
  /// In ar, this message translates to:
  /// **'ستُحفظ {count} سجلات.'**
  String attendance_confirmBody(int count);

  /// No description provided for @attendance_saved.
  ///
  /// In ar, this message translates to:
  /// **'حُفظت {count} سجلات.'**
  String attendance_saved(int count);

  /// No description provided for @attendance_savedOne.
  ///
  /// In ar, this message translates to:
  /// **'حُفظ السجل.'**
  String get attendance_savedOne;

  /// No description provided for @attendance_empty.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد عاملون نشطون'**
  String get attendance_empty;

  /// No description provided for @attendance_emptyBody.
  ///
  /// In ar, this message translates to:
  /// **'أضف عاملاً نشطاً أو أعد تفعيله قبل الحضور.'**
  String get attendance_emptyBody;

  /// No description provided for @attendance_needStatus.
  ///
  /// In ar, this message translates to:
  /// **'حدّد حالة عامل واحد على الأقل أولاً.'**
  String get attendance_needStatus;

  /// No description provided for @attendance_duplicate.
  ///
  /// In ar, this message translates to:
  /// **'يوجد سجل لهذا العامل في هذا اليوم بالفعل.'**
  String get attendance_duplicate;

  /// No description provided for @attendance_correctBody.
  ///
  /// In ar, this message translates to:
  /// **'يرفض الخادم تسجيل سجل ثانٍ للعامل نفسه في اليوم نفسه.'**
  String get attendance_correctBody;

  /// No description provided for @attendance_draftRestored.
  ///
  /// In ar, this message translates to:
  /// **'استُرجع مسودة غير مكتملة لهذا اليوم.'**
  String get attendance_draftRestored;

  /// No description provided for @attendance_overtimeShort.
  ///
  /// In ar, this message translates to:
  /// **'إضافي {hours} س'**
  String attendance_overtimeShort(String hours);

  /// No description provided for @attendance_readOnly.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك عرض الحضور دون تسجيله.'**
  String get attendance_readOnly;

  /// No description provided for @attendance_sheetTitle.
  ///
  /// In ar, this message translates to:
  /// **'التفاصيل'**
  String get attendance_sheetTitle;

  /// No description provided for @attendance_worker.
  ///
  /// In ar, this message translates to:
  /// **'العامل'**
  String get attendance_worker;

  /// No description provided for @attendance_status.
  ///
  /// In ar, this message translates to:
  /// **'الحالة'**
  String get attendance_status;

  /// No description provided for @adjustments_title.
  ///
  /// In ar, this message translates to:
  /// **'تسويات الأجور'**
  String get adjustments_title;

  /// No description provided for @adjustments_empty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تسويات بعد'**
  String get adjustments_empty;

  /// No description provided for @adjustments_emptyBody.
  ///
  /// In ar, this message translates to:
  /// **'سجّل سلفة أو خصماً أو مكافأة.'**
  String get adjustments_emptyBody;

  /// No description provided for @adjustments_new.
  ///
  /// In ar, this message translates to:
  /// **'تسوية جديدة'**
  String get adjustments_new;

  /// No description provided for @adjustments_kind.
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get adjustments_kind;

  /// No description provided for @adjustments_kindAdvance.
  ///
  /// In ar, this message translates to:
  /// **'سلفة'**
  String get adjustments_kindAdvance;

  /// No description provided for @adjustments_kindDeduction.
  ///
  /// In ar, this message translates to:
  /// **'خصم'**
  String get adjustments_kindDeduction;

  /// No description provided for @adjustments_kindBonus.
  ///
  /// In ar, this message translates to:
  /// **'مكافأة'**
  String get adjustments_kindBonus;

  /// No description provided for @adjustments_kindOvertimePay.
  ///
  /// In ar, this message translates to:
  /// **'أجر إضافي'**
  String get adjustments_kindOvertimePay;

  /// No description provided for @adjustments_statusActive.
  ///
  /// In ar, this message translates to:
  /// **'نشطة'**
  String get adjustments_statusActive;

  /// No description provided for @adjustments_statusApplied.
  ///
  /// In ar, this message translates to:
  /// **'مطبّقة'**
  String get adjustments_statusApplied;

  /// No description provided for @adjustments_statusVoided.
  ///
  /// In ar, this message translates to:
  /// **'ملغاة'**
  String get adjustments_statusVoided;

  /// No description provided for @adjustments_amount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get adjustments_amount;

  /// No description provided for @adjustments_currency.
  ///
  /// In ar, this message translates to:
  /// **'العملة'**
  String get adjustments_currency;

  /// No description provided for @adjustments_fxRate.
  ///
  /// In ar, this message translates to:
  /// **'سعر الصرف'**
  String get adjustments_fxRate;

  /// No description provided for @adjustments_fxRateHint.
  ///
  /// In ar, this message translates to:
  /// **'وحدات العملة الأساسية لكل وحدة من العملة المختارة.'**
  String get adjustments_fxRateHint;

  /// No description provided for @adjustments_businessDate.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ'**
  String get adjustments_businessDate;

  /// No description provided for @adjustments_method.
  ///
  /// In ar, this message translates to:
  /// **'طريقة الدفع'**
  String get adjustments_method;

  /// No description provided for @adjustments_methodCash.
  ///
  /// In ar, this message translates to:
  /// **'نقداً'**
  String get adjustments_methodCash;

  /// No description provided for @adjustments_methodBankTransfer.
  ///
  /// In ar, this message translates to:
  /// **'حوالة بنكية'**
  String get adjustments_methodBankTransfer;

  /// No description provided for @adjustments_methodOther.
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get adjustments_methodOther;

  /// No description provided for @adjustments_account.
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get adjustments_account;

  /// No description provided for @adjustments_noAccount.
  ///
  /// In ar, this message translates to:
  /// **'بلا حساب'**
  String get adjustments_noAccount;

  /// No description provided for @adjustments_noAccounts.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد حساب متاح.'**
  String get adjustments_noAccounts;

  /// No description provided for @adjustments_reason.
  ///
  /// In ar, this message translates to:
  /// **'السبب'**
  String get adjustments_reason;

  /// No description provided for @adjustments_advanceOnly.
  ///
  /// In ar, this message translates to:
  /// **'طريقة الدفع والحساب للسلف فقط.'**
  String get adjustments_advanceOnly;

  /// No description provided for @adjustments_save.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل التسوية'**
  String get adjustments_save;

  /// No description provided for @adjustments_saved.
  ///
  /// In ar, this message translates to:
  /// **'سُجّلت التسوية.'**
  String get adjustments_saved;

  /// No description provided for @adjustments_void.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء التسوية'**
  String get adjustments_void;

  /// No description provided for @adjustments_voidTitle.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء هذه التسوية؟'**
  String get adjustments_voidTitle;

  /// No description provided for @adjustments_voidBody.
  ///
  /// In ar, this message translates to:
  /// **'تُعكس التسوية ولن تُطبّق على الرواتب.'**
  String get adjustments_voidBody;

  /// No description provided for @adjustments_voided.
  ///
  /// In ar, this message translates to:
  /// **'أُلغيت التسوية.'**
  String get adjustments_voided;

  /// No description provided for @adjustments_voidReason.
  ///
  /// In ar, this message translates to:
  /// **'سبب الإلغاء'**
  String get adjustments_voidReason;

  /// No description provided for @adjustments_worker.
  ///
  /// In ar, this message translates to:
  /// **'العامل'**
  String get adjustments_worker;

  /// No description provided for @adjustments_allWorkers.
  ///
  /// In ar, this message translates to:
  /// **'كل العاملين'**
  String get adjustments_allWorkers;

  /// No description provided for @adjustments_anyDate.
  ///
  /// In ar, this message translates to:
  /// **'أي تاريخ'**
  String get adjustments_anyDate;

  /// No description provided for @adjustments_period.
  ///
  /// In ar, this message translates to:
  /// **'الفترة'**
  String get adjustments_period;

  /// No description provided for @adjustments_from.
  ///
  /// In ar, this message translates to:
  /// **'من'**
  String get adjustments_from;

  /// No description provided for @adjustments_to.
  ///
  /// In ar, this message translates to:
  /// **'إلى'**
  String get adjustments_to;

  /// No description provided for @adjustments_clearFilters.
  ///
  /// In ar, this message translates to:
  /// **'مسح المرشحات'**
  String get adjustments_clearFilters;

  /// No description provided for @adjustments_needWorker.
  ///
  /// In ar, this message translates to:
  /// **'اختر عاملاً أولاً.'**
  String get adjustments_needWorker;

  /// No description provided for @adjustments_needAmount.
  ///
  /// In ar, this message translates to:
  /// **'أدخل مبلغاً أكبر من صفر.'**
  String get adjustments_needAmount;

  /// No description provided for @adjustments_needFx.
  ///
  /// In ar, this message translates to:
  /// **'أدخل سعر صرف أكبر من صفر.'**
  String get adjustments_needFx;

  /// No description provided for @adjustments_appliedHint.
  ///
  /// In ar, this message translates to:
  /// **'طُبّقت في الرواتب ولا يمكن إلغاؤها.'**
  String get adjustments_appliedHint;

  /// No description provided for @adjustments_voidedHint.
  ///
  /// In ar, this message translates to:
  /// **'هذه التسوية ملغاة.'**
  String get adjustments_voidedHint;

  /// No description provided for @adjustments_fxInvalid.
  ///
  /// In ar, this message translates to:
  /// **'أدخل سعر صرف بست منازل عشرية كحد أقصى.'**
  String get adjustments_fxInvalid;

  /// No description provided for @adjustments_pickWorker.
  ///
  /// In ar, this message translates to:
  /// **'اختر عاملاً'**
  String get adjustments_pickWorker;

  /// No description provided for @adjustments_reasonTooLong.
  ///
  /// In ar, this message translates to:
  /// **'السبب طويل جداً.'**
  String get adjustments_reasonTooLong;

  /// No description provided for @adjustments_detail.
  ///
  /// In ar, this message translates to:
  /// **'التسوية'**
  String get adjustments_detail;

  /// No description provided for @adjustments_searchWorker.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن عامل'**
  String get adjustments_searchWorker;

  /// No description provided for @adjustments_noWorker.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد عامل مطابق.'**
  String get adjustments_noWorker;

  /// No description provided for @payroll_title.
  ///
  /// In ar, this message translates to:
  /// **'الرواتب'**
  String get payroll_title;

  /// No description provided for @payroll_empty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد فترات رواتب بعد'**
  String get payroll_empty;

  /// No description provided for @payroll_emptyBody.
  ///
  /// In ar, this message translates to:
  /// **'افتح فترة لحساب الأجور.'**
  String get payroll_emptyBody;

  /// No description provided for @payroll_new.
  ///
  /// In ar, this message translates to:
  /// **'فترة جديدة'**
  String get payroll_new;

  /// No description provided for @payroll_create.
  ///
  /// In ar, this message translates to:
  /// **'فتح الفترة'**
  String get payroll_create;

  /// No description provided for @payroll_created.
  ///
  /// In ar, this message translates to:
  /// **'فُتحت الفترة.'**
  String get payroll_created;

  /// No description provided for @payroll_name.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get payroll_name;

  /// No description provided for @payroll_startDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ البداية'**
  String get payroll_startDate;

  /// No description provided for @payroll_endDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ النهاية'**
  String get payroll_endDate;

  /// No description provided for @payroll_statusDraft.
  ///
  /// In ar, this message translates to:
  /// **'مسودة'**
  String get payroll_statusDraft;

  /// No description provided for @payroll_statusCalculated.
  ///
  /// In ar, this message translates to:
  /// **'محسوبة'**
  String get payroll_statusCalculated;

  /// No description provided for @payroll_statusApproved.
  ///
  /// In ar, this message translates to:
  /// **'معتمدة'**
  String get payroll_statusApproved;

  /// No description provided for @payroll_statusPaid.
  ///
  /// In ar, this message translates to:
  /// **'مدفوعة'**
  String get payroll_statusPaid;

  /// No description provided for @payroll_statusCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغاة'**
  String get payroll_statusCancelled;

  /// No description provided for @payroll_allStatuses.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get payroll_allStatuses;

  /// No description provided for @payroll_calculate.
  ///
  /// In ar, this message translates to:
  /// **'حساب'**
  String get payroll_calculate;

  /// No description provided for @payroll_calculateTitle.
  ///
  /// In ar, this message translates to:
  /// **'حساب هذه الفترة؟'**
  String get payroll_calculateTitle;

  /// No description provided for @payroll_calculateBody.
  ///
  /// In ar, this message translates to:
  /// **'تُبنى لقطة البنود مرة واحدة من العاملين النشطين وأجورهم وسجلات الحضور.'**
  String get payroll_calculateBody;

  /// No description provided for @payroll_calculated.
  ///
  /// In ar, this message translates to:
  /// **'حُسبت الفترة.'**
  String get payroll_calculated;

  /// No description provided for @payroll_fxTitle.
  ///
  /// In ar, this message translates to:
  /// **'أسعار الصرف'**
  String get payroll_fxTitle;

  /// No description provided for @payroll_fxBody.
  ///
  /// In ar, this message translates to:
  /// **'أدخل سعر العملة الأساسية لكل عملة يُدفع بها عامل.'**
  String get payroll_fxBody;

  /// No description provided for @payroll_fxRate.
  ///
  /// In ar, this message translates to:
  /// **'سعر {currency}'**
  String payroll_fxRate(String currency);

  /// No description provided for @payroll_fxRateInvalid.
  ///
  /// In ar, this message translates to:
  /// **'أدخل سعراً أكبر من صفر بست منازل عشرية كحد أقصى.'**
  String get payroll_fxRateInvalid;

  /// No description provided for @payroll_fxBaseNote.
  ///
  /// In ar, this message translates to:
  /// **'العملة الأساسية: {currency} (السعر 1).'**
  String payroll_fxBaseNote(String currency);

  /// No description provided for @payroll_noFx.
  ///
  /// In ar, this message translates to:
  /// **'كل العاملين النشطين يُدفعون بالعملة الأساسية.'**
  String get payroll_noFx;

  /// No description provided for @payroll_approve.
  ///
  /// In ar, this message translates to:
  /// **'اعتماد'**
  String get payroll_approve;

  /// No description provided for @payroll_approveTitle.
  ///
  /// In ar, this message translates to:
  /// **'اعتماد هذه الفترة؟'**
  String get payroll_approveTitle;

  /// No description provided for @payroll_approveBody.
  ///
  /// In ar, this message translates to:
  /// **'يعتمد الاعتماد بنود الفترة المحسوبة ولا يمكن إعادة حسابها بعده.'**
  String get payroll_approveBody;

  /// No description provided for @payroll_approved.
  ///
  /// In ar, this message translates to:
  /// **'اعتمدت الفترة.'**
  String get payroll_approved;

  /// No description provided for @payroll_cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الفترة'**
  String get payroll_cancel;

  /// No description provided for @payroll_cancelTitle.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء هذه الفترة؟'**
  String get payroll_cancelTitle;

  /// No description provided for @payroll_cancelBody.
  ///
  /// In ar, this message translates to:
  /// **'تُغلق الفترة ولا يمكن دفعها.'**
  String get payroll_cancelBody;

  /// No description provided for @payroll_cancelled.
  ///
  /// In ar, this message translates to:
  /// **'أُلغيت الفترة.'**
  String get payroll_cancelled;

  /// No description provided for @payroll_confirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get payroll_confirm;

  /// No description provided for @payroll_cancelReason.
  ///
  /// In ar, this message translates to:
  /// **'سبب الإلغاء'**
  String get payroll_cancelReason;

  /// No description provided for @payroll_items.
  ///
  /// In ar, this message translates to:
  /// **'البنود'**
  String get payroll_items;

  /// No description provided for @payroll_itemsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد بنود بعد'**
  String get payroll_itemsEmpty;

  /// No description provided for @payroll_itemsEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'احسب الفترة لبناء البنود.'**
  String get payroll_itemsEmptyBody;

  /// No description provided for @payroll_worker.
  ///
  /// In ar, this message translates to:
  /// **'العامل'**
  String get payroll_worker;

  /// No description provided for @payroll_payType.
  ///
  /// In ar, this message translates to:
  /// **'نوع الأجر'**
  String get payroll_payType;

  /// No description provided for @payroll_rate.
  ///
  /// In ar, this message translates to:
  /// **'الأجر'**
  String get payroll_rate;

  /// No description provided for @payroll_fxUsed.
  ///
  /// In ar, this message translates to:
  /// **'سعر الصرف المستخدم'**
  String get payroll_fxUsed;

  /// No description provided for @payroll_daysWorked.
  ///
  /// In ar, this message translates to:
  /// **'أيام العمل'**
  String get payroll_daysWorked;

  /// No description provided for @payroll_gross.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي'**
  String get payroll_gross;

  /// No description provided for @payroll_overtime.
  ///
  /// In ar, this message translates to:
  /// **'الإضافي'**
  String get payroll_overtime;

  /// No description provided for @payroll_bonus.
  ///
  /// In ar, this message translates to:
  /// **'المكافأة'**
  String get payroll_bonus;

  /// No description provided for @payroll_deduction.
  ///
  /// In ar, this message translates to:
  /// **'الخصم'**
  String get payroll_deduction;

  /// No description provided for @payroll_advance.
  ///
  /// In ar, this message translates to:
  /// **'السلفة المستردة'**
  String get payroll_advance;

  /// No description provided for @payroll_net.
  ///
  /// In ar, this message translates to:
  /// **'الصافي'**
  String get payroll_net;

  /// No description provided for @payroll_netBase.
  ///
  /// In ar, this message translates to:
  /// **'الصافي بالعملة الأساسية'**
  String get payroll_netBase;

  /// No description provided for @payroll_totals.
  ///
  /// In ar, this message translates to:
  /// **'الإجماليات'**
  String get payroll_totals;

  /// No description provided for @payroll_totalNetBase.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي الصافي بالعملة الأساسية'**
  String get payroll_totalNetBase;

  /// No description provided for @payroll_totalCurrency.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي الصافي ({currency})'**
  String payroll_totalCurrency(String currency);

  /// No description provided for @payroll_itemPending.
  ///
  /// In ar, this message translates to:
  /// **'قيد الانتظار'**
  String get payroll_itemPending;

  /// No description provided for @payroll_itemPaid.
  ///
  /// In ar, this message translates to:
  /// **'مدفوع'**
  String get payroll_itemPaid;

  /// No description provided for @payroll_needName.
  ///
  /// In ar, this message translates to:
  /// **'أدخل اسم الفترة.'**
  String get payroll_needName;

  /// No description provided for @payroll_invalidRange.
  ///
  /// In ar, this message translates to:
  /// **'يجب ألا يسبق تاريخ النهاية تاريخ البداية.'**
  String get payroll_invalidRange;

  /// No description provided for @payroll_period.
  ///
  /// In ar, this message translates to:
  /// **'الفترة'**
  String get payroll_period;

  /// No description provided for @payroll_version.
  ///
  /// In ar, this message translates to:
  /// **'الإصدار'**
  String get payroll_version;

  /// No description provided for @payroll_confirmedAt.
  ///
  /// In ar, this message translates to:
  /// **'وقت الاعتماد'**
  String get payroll_confirmedAt;

  /// No description provided for @payroll_paidAt.
  ///
  /// In ar, this message translates to:
  /// **'وقت الدفع'**
  String get payroll_paidAt;

  /// No description provided for @payroll_waitingApproval.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار الاعتماد'**
  String get payroll_waitingApproval;

  /// No description provided for @finance_accountsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الحسابات'**
  String get finance_accountsTitle;

  /// No description provided for @finance_accountsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حسابات بعد'**
  String get finance_accountsEmpty;

  /// No description provided for @finance_accountsEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'افتح أول صندوق نقدي أو حساب مصرفي.'**
  String get finance_accountsEmptyBody;

  /// No description provided for @finance_newAccount.
  ///
  /// In ar, this message translates to:
  /// **'حساب جديد'**
  String get finance_newAccount;

  /// No description provided for @finance_createTitle.
  ///
  /// In ar, this message translates to:
  /// **'فتح حساب'**
  String get finance_createTitle;

  /// No description provided for @finance_balancesTitle.
  ///
  /// In ar, this message translates to:
  /// **'الأرصدة حسب العملة'**
  String get finance_balancesTitle;

  /// No description provided for @finance_totalCurrency.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي ({currency})'**
  String finance_totalCurrency(String currency);

  /// No description provided for @finance_accountType.
  ///
  /// In ar, this message translates to:
  /// **'نوع الحساب'**
  String get finance_accountType;

  /// No description provided for @finance_typeCash.
  ///
  /// In ar, this message translates to:
  /// **'صندوق نقدي'**
  String get finance_typeCash;

  /// No description provided for @finance_typeBank.
  ///
  /// In ar, this message translates to:
  /// **'حساب مصرفي'**
  String get finance_typeBank;

  /// No description provided for @finance_balance.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد'**
  String get finance_balance;

  /// No description provided for @finance_code.
  ///
  /// In ar, this message translates to:
  /// **'الرمز'**
  String get finance_code;

  /// No description provided for @finance_name.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get finance_name;

  /// No description provided for @finance_currency.
  ///
  /// In ar, this message translates to:
  /// **'العملة'**
  String get finance_currency;

  /// No description provided for @finance_openingBalance.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد الافتتاحي'**
  String get finance_openingBalance;

  /// No description provided for @finance_openingDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الافتتاح'**
  String get finance_openingDate;

  /// No description provided for @finance_isDefault.
  ///
  /// In ar, this message translates to:
  /// **'الحساب الافتراضي'**
  String get finance_isDefault;

  /// No description provided for @finance_isDefaultHint.
  ///
  /// In ar, this message translates to:
  /// **'استخدم هذا الحساب كافتراضي لعملته.'**
  String get finance_isDefaultHint;

  /// No description provided for @finance_default.
  ///
  /// In ar, this message translates to:
  /// **'افتراضي'**
  String get finance_default;

  /// No description provided for @finance_inactive.
  ///
  /// In ar, this message translates to:
  /// **'غير مفعّل'**
  String get finance_inactive;

  /// No description provided for @finance_save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ الحساب'**
  String get finance_save;

  /// No description provided for @finance_created.
  ///
  /// In ar, this message translates to:
  /// **'تم فتح الحساب.'**
  String get finance_created;

  /// No description provided for @finance_fieldRequired.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحقل مطلوب.'**
  String get finance_fieldRequired;

  /// No description provided for @finance_fieldCode.
  ///
  /// In ar, this message translates to:
  /// **'استخدم من 1 إلى 20 حرفًا أو رقمًا أو نقطة أو شرطة أو شرطة سفلية.'**
  String get finance_fieldCode;

  /// No description provided for @finance_fieldName.
  ///
  /// In ar, this message translates to:
  /// **'استخدم 80 حرفًا كحد أقصى.'**
  String get finance_fieldName;

  /// No description provided for @finance_fieldAmount.
  ///
  /// In ar, this message translates to:
  /// **'أدخل مبلغًا بمنزلتين عشريتين كحد أقصى.'**
  String get finance_fieldAmount;

  /// No description provided for @finance_expensesTitle.
  ///
  /// In ar, this message translates to:
  /// **'المصروفات'**
  String get finance_expensesTitle;

  /// No description provided for @finance_expensesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مصروفات بعد'**
  String get finance_expensesEmpty;

  /// No description provided for @finance_expensesEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'سجّل أول مصروف ليظهر هنا.'**
  String get finance_expensesEmptyBody;

  /// No description provided for @finance_newExpense.
  ///
  /// In ar, this message translates to:
  /// **'مصروف جديد'**
  String get finance_newExpense;

  /// No description provided for @finance_expenseCreateTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل مصروف'**
  String get finance_expenseCreateTitle;

  /// No description provided for @finance_expenseDetailTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل المصروف'**
  String get finance_expenseDetailTitle;

  /// No description provided for @finance_expenseCategory.
  ///
  /// In ar, this message translates to:
  /// **'الفئة'**
  String get finance_expenseCategory;

  /// No description provided for @finance_expenseChooseCategory.
  ///
  /// In ar, this message translates to:
  /// **'اختر الفئة'**
  String get finance_expenseChooseCategory;

  /// No description provided for @finance_expenseNoCategories.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد فئات مصروفات متاحة.'**
  String get finance_expenseNoCategories;

  /// No description provided for @finance_expenseAccount.
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get finance_expenseAccount;

  /// No description provided for @finance_expenseChooseAccount.
  ///
  /// In ar, this message translates to:
  /// **'اختر الحساب'**
  String get finance_expenseChooseAccount;

  /// No description provided for @finance_expenseNoAccounts.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد حساب مفعّل بهذه العملة.'**
  String get finance_expenseNoAccounts;

  /// No description provided for @finance_expenseAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get finance_expenseAmount;

  /// No description provided for @finance_expenseDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ المصروف'**
  String get finance_expenseDate;

  /// No description provided for @finance_expenseNote.
  ///
  /// In ar, this message translates to:
  /// **'الملاحظة'**
  String get finance_expenseNote;

  /// No description provided for @finance_expenseSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ المصروف'**
  String get finance_expenseSave;

  /// No description provided for @finance_expenseCreated.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل المصروف.'**
  String get finance_expenseCreated;

  /// No description provided for @finance_expenseNoteTooLong.
  ///
  /// In ar, this message translates to:
  /// **'استخدم 2000 حرف كحد أقصى.'**
  String get finance_expenseNoteTooLong;

  /// No description provided for @finance_expenseAllCategories.
  ///
  /// In ar, this message translates to:
  /// **'كل الفئات'**
  String get finance_expenseAllCategories;

  /// No description provided for @finance_expenseAllAccounts.
  ///
  /// In ar, this message translates to:
  /// **'كل الحسابات'**
  String get finance_expenseAllAccounts;

  /// No description provided for @finance_expenseAllStatuses.
  ///
  /// In ar, this message translates to:
  /// **'كل الحالات'**
  String get finance_expenseAllStatuses;

  /// No description provided for @finance_expenseAnyDate.
  ///
  /// In ar, this message translates to:
  /// **'أي تاريخ'**
  String get finance_expenseAnyDate;

  /// No description provided for @finance_expenseClearFilters.
  ///
  /// In ar, this message translates to:
  /// **'مسح الفلاتر'**
  String get finance_expenseClearFilters;

  /// No description provided for @finance_expensePayee.
  ///
  /// In ar, this message translates to:
  /// **'المستفيد'**
  String get finance_expensePayee;

  /// No description provided for @finance_expenseReference.
  ///
  /// In ar, this message translates to:
  /// **'المرجع'**
  String get finance_expenseReference;

  /// No description provided for @finance_expenseEquipment.
  ///
  /// In ar, this message translates to:
  /// **'المعدة'**
  String get finance_expenseEquipment;

  /// No description provided for @finance_expenseAmountBase.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ بالعملة الأساسية'**
  String get finance_expenseAmountBase;

  /// No description provided for @finance_expenseFxRate.
  ///
  /// In ar, this message translates to:
  /// **'سعر الصرف'**
  String get finance_expenseFxRate;

  /// No description provided for @finance_expenseVoidedAt.
  ///
  /// In ar, this message translates to:
  /// **'وقت الإلغاء'**
  String get finance_expenseVoidedAt;

  /// No description provided for @finance_statusConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'مؤكد'**
  String get finance_statusConfirmed;

  /// No description provided for @finance_statusVoided.
  ///
  /// In ar, this message translates to:
  /// **'ملغى'**
  String get finance_statusVoided;

  /// No description provided for @finance_transfersTitle.
  ///
  /// In ar, this message translates to:
  /// **'التحويلات'**
  String get finance_transfersTitle;

  /// No description provided for @finance_transfersEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تحويلات بعد'**
  String get finance_transfersEmpty;

  /// No description provided for @finance_transfersEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'سجّل أول تحويل ليظهر هنا.'**
  String get finance_transfersEmptyBody;

  /// No description provided for @finance_newTransfer.
  ///
  /// In ar, this message translates to:
  /// **'تحويل جديد'**
  String get finance_newTransfer;

  /// No description provided for @finance_transferCreateTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل تحويل'**
  String get finance_transferCreateTitle;

  /// No description provided for @finance_transferDetailTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل التحويل'**
  String get finance_transferDetailTitle;

  /// No description provided for @finance_transferFromAccount.
  ///
  /// In ar, this message translates to:
  /// **'من الحساب'**
  String get finance_transferFromAccount;

  /// No description provided for @finance_transferToAccount.
  ///
  /// In ar, this message translates to:
  /// **'إلى الحساب'**
  String get finance_transferToAccount;

  /// No description provided for @finance_transferChooseAccount.
  ///
  /// In ar, this message translates to:
  /// **'اختر الحساب'**
  String get finance_transferChooseAccount;

  /// No description provided for @finance_transferNoAccounts.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد حساب مفعّل متاح.'**
  String get finance_transferNoAccounts;

  /// No description provided for @finance_transferAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get finance_transferAmount;

  /// No description provided for @finance_transferFromAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ المُرسل'**
  String get finance_transferFromAmount;

  /// No description provided for @finance_transferToAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ المستلم'**
  String get finance_transferToAmount;

  /// No description provided for @finance_transferRate.
  ///
  /// In ar, this message translates to:
  /// **'سعر الصرف'**
  String get finance_transferRate;

  /// No description provided for @finance_transferRateRequired.
  ///
  /// In ar, this message translates to:
  /// **'أدخل سعر الصرف لهذا التحويل.'**
  String get finance_transferRateRequired;

  /// No description provided for @finance_transferRateInvalid.
  ///
  /// In ar, this message translates to:
  /// **'أدخل سعر صرف موجبًا بست منازل عشرية كحد أقصى.'**
  String get finance_transferRateInvalid;

  /// No description provided for @finance_transferOfficialRate.
  ///
  /// In ar, this message translates to:
  /// **'السعر الرسمي: {rate}'**
  String finance_transferOfficialRate(String rate);

  /// No description provided for @finance_transferNoOfficialRate.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد سعر رسمي متاح؛ أدخله.'**
  String get finance_transferNoOfficialRate;

  /// No description provided for @finance_transferRateValue.
  ///
  /// In ar, this message translates to:
  /// **'1 {foreign} = {rate} {base}'**
  String finance_transferRateValue(String foreign, String rate, String base);

  /// No description provided for @finance_transferImpliedRate.
  ///
  /// In ar, this message translates to:
  /// **'السعر الضمني'**
  String get finance_transferImpliedRate;

  /// No description provided for @finance_transferImpliedRateValue.
  ///
  /// In ar, this message translates to:
  /// **'1 {from} = {rate} {to}'**
  String finance_transferImpliedRateValue(String from, String rate, String to);

  /// No description provided for @finance_transferNote.
  ///
  /// In ar, this message translates to:
  /// **'الملاحظة'**
  String get finance_transferNote;

  /// No description provided for @finance_transferNoteTooLong.
  ///
  /// In ar, this message translates to:
  /// **'استخدم 2000 حرف كحد أقصى.'**
  String get finance_transferNoteTooLong;

  /// No description provided for @finance_transferDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ التحويل'**
  String get finance_transferDate;

  /// No description provided for @finance_transferSave.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل التحويل'**
  String get finance_transferSave;

  /// No description provided for @finance_transferCreated.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل التحويل.'**
  String get finance_transferCreated;

  /// No description provided for @finance_transferConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل هذا التحويل؟'**
  String get finance_transferConfirmTitle;

  /// No description provided for @finance_transferConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get finance_transferConfirm;

  /// No description provided for @finance_transferSameAccount.
  ///
  /// In ar, this message translates to:
  /// **'حساب المصدر والوجهة نفسه'**
  String get finance_transferSameAccount;

  /// No description provided for @finance_transferUnsupportedCurrency.
  ///
  /// In ar, this message translates to:
  /// **'يجب أن يكون أحد طرفي التحويل بالعملة الأساسية.'**
  String get finance_transferUnsupportedCurrency;

  /// No description provided for @finance_transferAllAccounts.
  ///
  /// In ar, this message translates to:
  /// **'كل الحسابات'**
  String get finance_transferAllAccounts;

  /// No description provided for @finance_transferAllStatuses.
  ///
  /// In ar, this message translates to:
  /// **'كل الحالات'**
  String get finance_transferAllStatuses;

  /// No description provided for @finance_transferAnyDate.
  ///
  /// In ar, this message translates to:
  /// **'أي تاريخ'**
  String get finance_transferAnyDate;

  /// No description provided for @finance_transferClearFilters.
  ///
  /// In ar, this message translates to:
  /// **'مسح الفلاتر'**
  String get finance_transferClearFilters;

  /// No description provided for @finance_transferVoidedAt.
  ///
  /// In ar, this message translates to:
  /// **'وقت الإلغاء'**
  String get finance_transferVoidedAt;

  /// No description provided for @finance_ratesTitle.
  ///
  /// In ar, this message translates to:
  /// **'أسعار الصرف'**
  String get finance_ratesTitle;

  /// No description provided for @finance_newRate.
  ///
  /// In ar, this message translates to:
  /// **'سعر جديد'**
  String get finance_newRate;

  /// No description provided for @finance_rateCreateTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل سعر الصرف'**
  String get finance_rateCreateTitle;

  /// No description provided for @finance_currentRatesTitle.
  ///
  /// In ar, this message translates to:
  /// **'الأسعار الحالية'**
  String get finance_currentRatesTitle;

  /// No description provided for @finance_rateHistoryTitle.
  ///
  /// In ar, this message translates to:
  /// **'سجل الأسعار'**
  String get finance_rateHistoryTitle;

  /// No description provided for @finance_baseCurrency.
  ///
  /// In ar, this message translates to:
  /// **'العملة الأساسية'**
  String get finance_baseCurrency;

  /// No description provided for @finance_rateValue.
  ///
  /// In ar, this message translates to:
  /// **'1 {currency} = {rate} {base}'**
  String finance_rateValue(String currency, String rate, String base);

  /// No description provided for @finance_rateMissing.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد سعر مسجل'**
  String get finance_rateMissing;

  /// No description provided for @finance_rateEffectiveAt.
  ///
  /// In ar, this message translates to:
  /// **'ساري من {at}'**
  String finance_rateEffectiveAt(String at);

  /// No description provided for @finance_rateScheduled.
  ///
  /// In ar, this message translates to:
  /// **'مجدول'**
  String get finance_rateScheduled;

  /// No description provided for @finance_rateHistoryEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أسعار مسجلة بعد.'**
  String get finance_rateHistoryEmpty;

  /// No description provided for @finance_rateLoadMore.
  ///
  /// In ar, this message translates to:
  /// **'تحميل المزيد'**
  String get finance_rateLoadMore;

  /// No description provided for @finance_rateLoadMoreError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل المزيد من الأسعار.'**
  String get finance_rateLoadMoreError;

  /// No description provided for @finance_rateCurrency.
  ///
  /// In ar, this message translates to:
  /// **'العملة'**
  String get finance_rateCurrency;

  /// No description provided for @finance_rateLabel.
  ///
  /// In ar, this message translates to:
  /// **'السعر'**
  String get finance_rateLabel;

  /// No description provided for @finance_rateCurrentHint.
  ///
  /// In ar, this message translates to:
  /// **'السعر الرسمي الحالي: {rate}'**
  String finance_rateCurrentHint(String rate);

  /// No description provided for @finance_rateNoCurrentHint.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد سعر رسمي حالي؛ أدخل سعراً.'**
  String get finance_rateNoCurrentHint;

  /// No description provided for @finance_rateRequired.
  ///
  /// In ar, this message translates to:
  /// **'أدخل السعر.'**
  String get finance_rateRequired;

  /// No description provided for @finance_rateInvalid.
  ///
  /// In ar, this message translates to:
  /// **'أدخل سعراً موجباً بست منازل عشرية كحد أقصى.'**
  String get finance_rateInvalid;

  /// No description provided for @finance_rateEffectiveDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ السريان'**
  String get finance_rateEffectiveDate;

  /// No description provided for @finance_rateConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل سعر الصرف هذا؟'**
  String get finance_rateConfirmTitle;

  /// No description provided for @finance_rateConfirmBody.
  ///
  /// In ar, this message translates to:
  /// **'سيُستخدم هذا السعر للمستندات الجديدة من تاريخ سريانه.'**
  String get finance_rateConfirmBody;

  /// No description provided for @finance_rateConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get finance_rateConfirm;

  /// No description provided for @finance_rateSave.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل السعر'**
  String get finance_rateSave;

  /// No description provided for @finance_rateCreated.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل سعر الصرف.'**
  String get finance_rateCreated;

  /// No description provided for @finance_rateNoCurrencies.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد عملات غير أساسية مهيأة.'**
  String get finance_rateNoCurrencies;

  /// No description provided for @payroll_pay.
  ///
  /// In ar, this message translates to:
  /// **'دفع'**
  String get payroll_pay;

  /// No description provided for @payroll_payTitle.
  ///
  /// In ar, this message translates to:
  /// **'دفع هذا البند؟'**
  String get payroll_payTitle;

  /// No description provided for @payroll_payBody.
  ///
  /// In ar, this message translates to:
  /// **'سيُسجّل الدفع ولا يمكن التراجع عنه هنا.'**
  String get payroll_payBody;

  /// No description provided for @payroll_payMethod.
  ///
  /// In ar, this message translates to:
  /// **'طريقة الدفع'**
  String get payroll_payMethod;

  /// No description provided for @payroll_payAccount.
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get payroll_payAccount;

  /// No description provided for @payroll_payNoAccount.
  ///
  /// In ar, this message translates to:
  /// **'بلا حساب'**
  String get payroll_payNoAccount;

  /// No description provided for @payroll_payReference.
  ///
  /// In ar, this message translates to:
  /// **'المرجع'**
  String get payroll_payReference;

  /// No description provided for @payroll_payDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الدفع'**
  String get payroll_payDate;

  /// No description provided for @payroll_payNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة'**
  String get payroll_payNote;

  /// No description provided for @payroll_payConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الدفع'**
  String get payroll_payConfirm;

  /// No description provided for @payroll_paidItem.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل الدفع.'**
  String get payroll_paidItem;

  /// No description provided for @payroll_receiptTitle.
  ///
  /// In ar, this message translates to:
  /// **'إيصال دفع الأجر'**
  String get payroll_receiptTitle;

  /// No description provided for @payroll_receiptOpen.
  ///
  /// In ar, this message translates to:
  /// **'الإيصال'**
  String get payroll_receiptOpen;

  /// No description provided for @payroll_receiptShare.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة الإيصال'**
  String get payroll_receiptShare;

  /// No description provided for @payroll_receiptPeriod.
  ///
  /// In ar, this message translates to:
  /// **'فترة الرواتب'**
  String get payroll_receiptPeriod;

  /// No description provided for @payroll_receiptMethod.
  ///
  /// In ar, this message translates to:
  /// **'طريقة الدفع'**
  String get payroll_receiptMethod;

  /// No description provided for @payroll_receiptAccount.
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get payroll_receiptAccount;

  /// No description provided for @payroll_receiptReference.
  ///
  /// In ar, this message translates to:
  /// **'المرجع'**
  String get payroll_receiptReference;

  /// No description provided for @payroll_receiptDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الدفع'**
  String get payroll_receiptDate;

  /// No description provided for @payroll_receiptNet.
  ///
  /// In ar, this message translates to:
  /// **'صافي الأجر'**
  String get payroll_receiptNet;

  /// No description provided for @payroll_receiptNetBase.
  ///
  /// In ar, this message translates to:
  /// **'صافي الأجر بالعملة الأساسية'**
  String get payroll_receiptNetBase;

  /// No description provided for @payroll_receiptNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة'**
  String get payroll_receiptNote;

  /// No description provided for @finance_reportsTitle.
  ///
  /// In ar, this message translates to:
  /// **'التقارير المالية'**
  String get finance_reportsTitle;

  /// No description provided for @finance_reportProfitLoss.
  ///
  /// In ar, this message translates to:
  /// **'الأرباح والخسائر'**
  String get finance_reportProfitLoss;

  /// No description provided for @finance_reportCashFlow.
  ///
  /// In ar, this message translates to:
  /// **'التدفق النقدي'**
  String get finance_reportCashFlow;

  /// No description provided for @finance_reportExpenses.
  ///
  /// In ar, this message translates to:
  /// **'المصروفات حسب الفئة'**
  String get finance_reportExpenses;

  /// No description provided for @finance_reportTankCost.
  ///
  /// In ar, this message translates to:
  /// **'تكلفة الخزان'**
  String get finance_reportTankCost;

  /// No description provided for @finance_reportThisMonth.
  ///
  /// In ar, this message translates to:
  /// **'هذا الشهر'**
  String get finance_reportThisMonth;

  /// No description provided for @finance_reportLastMonth.
  ///
  /// In ar, this message translates to:
  /// **'الشهر الماضي'**
  String get finance_reportLastMonth;

  /// No description provided for @finance_reportThisYear.
  ///
  /// In ar, this message translates to:
  /// **'هذه السنة'**
  String get finance_reportThisYear;

  /// No description provided for @finance_reportChooseRange.
  ///
  /// In ar, this message translates to:
  /// **'اختر نطاقاً زمنياً'**
  String get finance_reportChooseRange;

  /// No description provided for @finance_reportPeriod.
  ///
  /// In ar, this message translates to:
  /// **'الفترة'**
  String get finance_reportPeriod;

  /// No description provided for @finance_reportPeriodRange.
  ///
  /// In ar, this message translates to:
  /// **'من {from} إلى {to}'**
  String finance_reportPeriodRange(String from, String to);

  /// No description provided for @finance_reportCurrency.
  ///
  /// In ar, this message translates to:
  /// **'العملة'**
  String get finance_reportCurrency;

  /// No description provided for @finance_reportCurrencyAll.
  ///
  /// In ar, this message translates to:
  /// **'كل العملات'**
  String get finance_reportCurrencyAll;

  /// No description provided for @finance_reportAsOf.
  ///
  /// In ar, this message translates to:
  /// **'حتى {at}'**
  String finance_reportAsOf(String at);

  /// No description provided for @finance_reportBaseOnly.
  ///
  /// In ar, this message translates to:
  /// **'هذا التقرير متاح بالعملة الأساسية ({currency}) فقط؛ تُعرض المبالغ بعملة {currency}.'**
  String finance_reportBaseOnly(String currency);

  /// No description provided for @finance_reportNoRows.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أسطر في هذه الفترة.'**
  String get finance_reportNoRows;

  /// No description provided for @finance_reportShareCsv.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة CSV'**
  String get finance_reportShareCsv;

  /// No description provided for @finance_reportSharePdf.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة PDF'**
  String get finance_reportSharePdf;

  /// No description provided for @finance_reportShared.
  ///
  /// In ar, this message translates to:
  /// **'تمت مشاركة التقرير.'**
  String get finance_reportShared;

  /// No description provided for @finance_reportShareFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّرت مشاركة التقرير.'**
  String get finance_reportShareFailed;

  /// No description provided for @finance_reportCsvMetric.
  ///
  /// In ar, this message translates to:
  /// **'البند'**
  String get finance_reportCsvMetric;

  /// No description provided for @finance_reportCsvAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get finance_reportCsvAmount;

  /// No description provided for @finance_plRevenue.
  ///
  /// In ar, this message translates to:
  /// **'الإيرادات'**
  String get finance_plRevenue;

  /// No description provided for @finance_plReturns.
  ///
  /// In ar, this message translates to:
  /// **'المرتجعات'**
  String get finance_plReturns;

  /// No description provided for @finance_plCostOfGoods.
  ///
  /// In ar, this message translates to:
  /// **'تكلفة البضاعة المباعة'**
  String get finance_plCostOfGoods;

  /// No description provided for @finance_plGrossProfit.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي الربح'**
  String get finance_plGrossProfit;

  /// No description provided for @finance_plExpenses.
  ///
  /// In ar, this message translates to:
  /// **'المصروفات'**
  String get finance_plExpenses;

  /// No description provided for @finance_plWages.
  ///
  /// In ar, this message translates to:
  /// **'الأجور'**
  String get finance_plWages;

  /// No description provided for @finance_plNetProfit.
  ///
  /// In ar, this message translates to:
  /// **'صافي الربح'**
  String get finance_plNetProfit;

  /// No description provided for @finance_cashOpening.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد الافتتاحي'**
  String get finance_cashOpening;

  /// No description provided for @finance_cashInflow.
  ///
  /// In ar, this message translates to:
  /// **'الداخل'**
  String get finance_cashInflow;

  /// No description provided for @finance_cashOutflow.
  ///
  /// In ar, this message translates to:
  /// **'الخارج'**
  String get finance_cashOutflow;

  /// No description provided for @finance_cashNet.
  ///
  /// In ar, this message translates to:
  /// **'الصافي'**
  String get finance_cashNet;

  /// No description provided for @finance_cashNetBase.
  ///
  /// In ar, this message translates to:
  /// **'الصافي بالعملة الأساسية'**
  String get finance_cashNetBase;

  /// No description provided for @finance_cashClosing.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد الختامي'**
  String get finance_cashClosing;

  /// No description provided for @finance_cashNetBaseTotal.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي الصافي بالعملة الأساسية'**
  String get finance_cashNetBaseTotal;

  /// No description provided for @finance_cashByCurrency.
  ///
  /// In ar, this message translates to:
  /// **'حسب العملة'**
  String get finance_cashByCurrency;

  /// No description provided for @finance_cashAccounts.
  ///
  /// In ar, this message translates to:
  /// **'الحسابات'**
  String get finance_cashAccounts;

  /// No description provided for @finance_expenseReportTotal.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي المصروفات'**
  String get finance_expenseReportTotal;

  /// No description provided for @finance_tankGoodUnits.
  ///
  /// In ar, this message translates to:
  /// **'الوحدات السليمة'**
  String get finance_tankGoodUnits;

  /// No description provided for @finance_tankMaterials.
  ///
  /// In ar, this message translates to:
  /// **'تكلفة المواد'**
  String get finance_tankMaterials;

  /// No description provided for @finance_tankFuel.
  ///
  /// In ar, this message translates to:
  /// **'تكلفة الوقود'**
  String get finance_tankFuel;

  /// No description provided for @finance_tankWages.
  ///
  /// In ar, this message translates to:
  /// **'تكلفة الأجور'**
  String get finance_tankWages;

  /// No description provided for @finance_tankTotal.
  ///
  /// In ar, this message translates to:
  /// **'التكلفة الإجمالية'**
  String get finance_tankTotal;

  /// No description provided for @finance_tankTotals.
  ///
  /// In ar, this message translates to:
  /// **'إجماليات التكلفة'**
  String get finance_tankTotals;

  /// No description provided for @finance_tankUnitCost.
  ///
  /// In ar, this message translates to:
  /// **'تكلفة الوحدة'**
  String get finance_tankUnitCost;

  /// No description provided for @finance_tankItem.
  ///
  /// In ar, this message translates to:
  /// **'الصنف المنتَج'**
  String get finance_tankItem;

  /// No description provided for @finance_chartProfitLoss.
  ///
  /// In ar, this message translates to:
  /// **'الأرباح والخسائر'**
  String get finance_chartProfitLoss;

  /// No description provided for @finance_chartCashFlow.
  ///
  /// In ar, this message translates to:
  /// **'التدفق النقدي حسب الحساب'**
  String get finance_chartCashFlow;

  /// No description provided for @finance_chartExpenses.
  ///
  /// In ar, this message translates to:
  /// **'المصروفات حسب الفئة'**
  String get finance_chartExpenses;

  /// No description provided for @finance_chartTankCost.
  ///
  /// In ar, this message translates to:
  /// **'تكلفة الخزان حسب الصنف'**
  String get finance_chartTankCost;

  /// No description provided for @admin_title.
  ///
  /// In ar, this message translates to:
  /// **'المستخدمون'**
  String get admin_title;

  /// No description provided for @admin_newUser.
  ///
  /// In ar, this message translates to:
  /// **'مستخدم جديد'**
  String get admin_newUser;

  /// No description provided for @admin_emptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد مستخدمون'**
  String get admin_emptyTitle;

  /// No description provided for @admin_emptyBody.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد مستخدم يطابق هذه المرشحات.'**
  String get admin_emptyBody;

  /// No description provided for @admin_filterPending.
  ///
  /// In ar, this message translates to:
  /// **'قيد الانتظار'**
  String get admin_filterPending;

  /// No description provided for @admin_filterActive.
  ///
  /// In ar, this message translates to:
  /// **'نشط'**
  String get admin_filterActive;

  /// No description provided for @admin_filterSuspended.
  ///
  /// In ar, this message translates to:
  /// **'موقوف'**
  String get admin_filterSuspended;

  /// No description provided for @admin_filterAdmin.
  ///
  /// In ar, this message translates to:
  /// **'المديرون'**
  String get admin_filterAdmin;

  /// No description provided for @admin_filterStaff.
  ///
  /// In ar, this message translates to:
  /// **'الموظفون'**
  String get admin_filterStaff;

  /// No description provided for @admin_filterCustomer.
  ///
  /// In ar, this message translates to:
  /// **'العملاء'**
  String get admin_filterCustomer;

  /// No description provided for @admin_lastLogin.
  ///
  /// In ar, this message translates to:
  /// **'آخر دخول: {at}'**
  String admin_lastLogin(String at);

  /// No description provided for @admin_editPermissions.
  ///
  /// In ar, this message translates to:
  /// **'الصلاحيات'**
  String get admin_editPermissions;

  /// No description provided for @admin_ownAccount.
  ///
  /// In ar, this message translates to:
  /// **'هذا حسابك'**
  String get admin_ownAccount;

  /// No description provided for @admin_statusPending.
  ///
  /// In ar, this message translates to:
  /// **'قيد الانتظار'**
  String get admin_statusPending;

  /// No description provided for @admin_statusActive.
  ///
  /// In ar, this message translates to:
  /// **'نشط'**
  String get admin_statusActive;

  /// No description provided for @admin_statusSuspended.
  ///
  /// In ar, this message translates to:
  /// **'موقوف'**
  String get admin_statusSuspended;

  /// No description provided for @admin_suspend.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف'**
  String get admin_suspend;

  /// No description provided for @admin_activate.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل'**
  String get admin_activate;

  /// No description provided for @admin_suspendTitle.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف {name}؟'**
  String admin_suspendTitle(String name);

  /// No description provided for @admin_suspendBody.
  ///
  /// In ar, this message translates to:
  /// **'يفقد الحساب الوصول فوراً وتنتهي جميع جلساته.'**
  String get admin_suspendBody;

  /// No description provided for @admin_suspendConfirm.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف'**
  String get admin_suspendConfirm;

  /// No description provided for @admin_activateTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل {name}؟'**
  String admin_activateTitle(String name);

  /// No description provided for @admin_activateBody.
  ///
  /// In ar, this message translates to:
  /// **'يمكن للحساب تسجيل الدخول مرة أخرى.'**
  String get admin_activateBody;

  /// No description provided for @admin_activateConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل'**
  String get admin_activateConfirm;

  /// No description provided for @admin_suspended.
  ///
  /// In ar, this message translates to:
  /// **'تم إيقاف المستخدم.'**
  String get admin_suspended;

  /// No description provided for @admin_activated.
  ///
  /// In ar, this message translates to:
  /// **'تم تفعيل المستخدم.'**
  String get admin_activated;

  /// No description provided for @admin_selfProtected.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكنك إيقاف حسابك أو تغيير صلاحياته.'**
  String get admin_selfProtected;

  /// No description provided for @admin_createTitle.
  ///
  /// In ar, this message translates to:
  /// **'مستخدم جديد'**
  String get admin_createTitle;

  /// No description provided for @admin_fullName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الكامل'**
  String get admin_fullName;

  /// No description provided for @admin_email.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get admin_email;

  /// No description provided for @admin_phone.
  ///
  /// In ar, this message translates to:
  /// **'الهاتف (بالصيغة الدولية، مثال +963...)'**
  String get admin_phone;

  /// No description provided for @admin_role.
  ///
  /// In ar, this message translates to:
  /// **'الدور'**
  String get admin_role;

  /// No description provided for @admin_locale.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get admin_locale;

  /// No description provided for @admin_localeAr.
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get admin_localeAr;

  /// No description provided for @admin_localeEn.
  ///
  /// In ar, this message translates to:
  /// **'الإنجليزية'**
  String get admin_localeEn;

  /// No description provided for @admin_permissionsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الصلاحيات'**
  String get admin_permissionsTitle;

  /// No description provided for @admin_permissionsHint.
  ///
  /// In ar, this message translates to:
  /// **'اختر قالباً ثم عدّله كما تريد.'**
  String get admin_permissionsHint;

  /// No description provided for @admin_permissionsAdminNote.
  ///
  /// In ar, this message translates to:
  /// **'المدير يملك جميع الصلاحيات تلقائياً.'**
  String get admin_permissionsAdminNote;

  /// No description provided for @admin_selectedCount.
  ///
  /// In ar, this message translates to:
  /// **'المحدد: {count}'**
  String admin_selectedCount(int count);

  /// No description provided for @admin_save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ الصلاحيات'**
  String get admin_save;

  /// No description provided for @admin_created.
  ///
  /// In ar, this message translates to:
  /// **'تم إنشاء المستخدم. ستصله دعوة لتسجيل الدخول.'**
  String get admin_created;

  /// No description provided for @admin_permissionsSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ الصلاحيات.'**
  String get admin_permissionsSaved;

  /// No description provided for @admin_fieldRequired.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحقل مطلوب.'**
  String get admin_fieldRequired;

  /// No description provided for @admin_fieldName.
  ///
  /// In ar, this message translates to:
  /// **'أدخل اسماً لا يزيد عن 120 حرفاً.'**
  String get admin_fieldName;

  /// No description provided for @admin_fieldEmail.
  ///
  /// In ar, this message translates to:
  /// **'أدخل بريداً إلكترونياً صالحاً.'**
  String get admin_fieldEmail;

  /// No description provided for @admin_fieldPhone.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقم هاتف بالصيغة الدولية، مثال +963...'**
  String get admin_fieldPhone;

  /// No description provided for @admin_noPermissionEdit.
  ///
  /// In ar, this message translates to:
  /// **'افتح موظفاً من قائمة المستخدمين لتغيير صلاحياته.'**
  String get admin_noPermissionEdit;

  /// No description provided for @admin_errorSelf.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكنك تنفيذ هذا الإجراء على حسابك.'**
  String get admin_errorSelf;

  /// No description provided for @admin_moduleUsers.
  ///
  /// In ar, this message translates to:
  /// **'المستخدمون'**
  String get admin_moduleUsers;

  /// No description provided for @admin_moduleInventory.
  ///
  /// In ar, this message translates to:
  /// **'المخزون'**
  String get admin_moduleInventory;

  /// No description provided for @admin_moduleProcurement.
  ///
  /// In ar, this message translates to:
  /// **'المشتريات'**
  String get admin_moduleProcurement;

  /// No description provided for @admin_moduleProduction.
  ///
  /// In ar, this message translates to:
  /// **'الإنتاج'**
  String get admin_moduleProduction;

  /// No description provided for @admin_moduleSales.
  ///
  /// In ar, this message translates to:
  /// **'المبيعات'**
  String get admin_moduleSales;

  /// No description provided for @admin_moduleHr.
  ///
  /// In ar, this message translates to:
  /// **'الموارد البشرية'**
  String get admin_moduleHr;

  /// No description provided for @admin_moduleFinance.
  ///
  /// In ar, this message translates to:
  /// **'المالية'**
  String get admin_moduleFinance;

  /// No description provided for @admin_moduleReports.
  ///
  /// In ar, this message translates to:
  /// **'التقارير'**
  String get admin_moduleReports;

  /// No description provided for @admin_permUsersManage.
  ///
  /// In ar, this message translates to:
  /// **'إدارة المستخدمين'**
  String get admin_permUsersManage;

  /// No description provided for @admin_permInventoryRead.
  ///
  /// In ar, this message translates to:
  /// **'عرض المخزون'**
  String get admin_permInventoryRead;

  /// No description provided for @admin_permInventoryWrite.
  ///
  /// In ar, this message translates to:
  /// **'إدارة الأصناف والفئات'**
  String get admin_permInventoryWrite;

  /// No description provided for @admin_permInventoryAdjust.
  ///
  /// In ar, this message translates to:
  /// **'الجرد والتسويات'**
  String get admin_permInventoryAdjust;

  /// No description provided for @admin_permProcurementRead.
  ///
  /// In ar, this message translates to:
  /// **'عرض المشتريات'**
  String get admin_permProcurementRead;

  /// No description provided for @admin_permProcurementWrite.
  ///
  /// In ar, this message translates to:
  /// **'إدارة الموردين وفواتير الشراء'**
  String get admin_permProcurementWrite;

  /// No description provided for @admin_permProcurementPay.
  ///
  /// In ar, this message translates to:
  /// **'دفع الموردين'**
  String get admin_permProcurementPay;

  /// No description provided for @admin_permProductionRead.
  ///
  /// In ar, this message translates to:
  /// **'عرض الإنتاج'**
  String get admin_permProductionRead;

  /// No description provided for @admin_permProductionWrite.
  ///
  /// In ar, this message translates to:
  /// **'إدارة المعدات والوصفات والتشغيل والوقود'**
  String get admin_permProductionWrite;

  /// No description provided for @admin_permSalesRead.
  ///
  /// In ar, this message translates to:
  /// **'عرض المبيعات'**
  String get admin_permSalesRead;

  /// No description provided for @admin_permSalesWrite.
  ///
  /// In ar, this message translates to:
  /// **'إدارة العملاء والطلبات'**
  String get admin_permSalesWrite;

  /// No description provided for @admin_permSalesConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الطلبات والفواتير'**
  String get admin_permSalesConfirm;

  /// No description provided for @admin_permSalesPay.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل المدفوعات'**
  String get admin_permSalesPay;

  /// No description provided for @admin_permSalesVoid.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الفواتير والمرتجعات'**
  String get admin_permSalesVoid;

  /// No description provided for @admin_permSalesOverrideCredit.
  ///
  /// In ar, this message translates to:
  /// **'تجاوز حد الائتمان'**
  String get admin_permSalesOverrideCredit;

  /// No description provided for @admin_permSalesOverridePrice.
  ///
  /// In ar, this message translates to:
  /// **'تجاوز السعر'**
  String get admin_permSalesOverridePrice;

  /// No description provided for @admin_permHrRead.
  ///
  /// In ar, this message translates to:
  /// **'عرض الموارد البشرية'**
  String get admin_permHrRead;

  /// No description provided for @admin_permHrWrite.
  ///
  /// In ar, this message translates to:
  /// **'إدارة العمال والحضور والتسويات'**
  String get admin_permHrWrite;

  /// No description provided for @admin_permPayrollApprove.
  ///
  /// In ar, this message translates to:
  /// **'اعتماد الرواتب'**
  String get admin_permPayrollApprove;

  /// No description provided for @admin_permPayrollPay.
  ///
  /// In ar, this message translates to:
  /// **'دفع الرواتب'**
  String get admin_permPayrollPay;

  /// No description provided for @admin_permFinanceRead.
  ///
  /// In ar, this message translates to:
  /// **'عرض الحسابات'**
  String get admin_permFinanceRead;

  /// No description provided for @admin_permFinanceWrite.
  ///
  /// In ar, this message translates to:
  /// **'إدارة الحسابات والمصروفات والتحويلات'**
  String get admin_permFinanceWrite;

  /// No description provided for @admin_permRatesWrite.
  ///
  /// In ar, this message translates to:
  /// **'تحديد أسعار الصرف'**
  String get admin_permRatesWrite;

  /// No description provided for @admin_permReportsRead.
  ///
  /// In ar, this message translates to:
  /// **'عرض التقارير'**
  String get admin_permReportsRead;

  /// No description provided for @admin_permCostsRead.
  ///
  /// In ar, this message translates to:
  /// **'عرض التكاليف'**
  String get admin_permCostsRead;

  /// No description provided for @admin_permAuditRead.
  ///
  /// In ar, this message translates to:
  /// **'عرض سجل التدقيق'**
  String get admin_permAuditRead;

  /// No description provided for @admin_presetSalesClerk.
  ///
  /// In ar, this message translates to:
  /// **'موظف مبيعات'**
  String get admin_presetSalesClerk;

  /// No description provided for @admin_presetWarehouse.
  ///
  /// In ar, this message translates to:
  /// **'أمين مستودع'**
  String get admin_presetWarehouse;

  /// No description provided for @admin_presetProduction.
  ///
  /// In ar, this message translates to:
  /// **'مشرف إنتاج'**
  String get admin_presetProduction;

  /// No description provided for @admin_presetHr.
  ///
  /// In ar, this message translates to:
  /// **'موظف موارد بشرية'**
  String get admin_presetHr;

  /// No description provided for @admin_presetAccountant.
  ///
  /// In ar, this message translates to:
  /// **'محاسب'**
  String get admin_presetAccountant;

  /// No description provided for @admin_presetReadOnly.
  ///
  /// In ar, this message translates to:
  /// **'اطلاع فقط'**
  String get admin_presetReadOnly;

  /// No description provided for @settings_sessions.
  ///
  /// In ar, this message translates to:
  /// **'الجلسة وتسجيل الخروج'**
  String get settings_sessions;

  /// No description provided for @settings_sessions_helper.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج ينهي هذه الجلسة على هذا الجهاز. الجلسة الملغاة من مكان آخر تنتهي عند الطلب التالي.'**
  String get settings_sessions_helper;

  /// No description provided for @settings_signed_in_as.
  ///
  /// In ar, this message translates to:
  /// **'مسجّل الدخول باسم {role}'**
  String settings_signed_in_as(String role);

  /// No description provided for @settings_diagnostics.
  ///
  /// In ar, this message translates to:
  /// **'التشخيص'**
  String get settings_diagnostics;

  /// No description provided for @settings_diagnostics_helper.
  ///
  /// In ar, this message translates to:
  /// **'شارك التطبيق والإصدار وأرقام الدعم مع فريق الدعم. التقرير لا يحتوي بيانات شخصية.'**
  String get settings_diagnostics_helper;

  /// No description provided for @settings_about.
  ///
  /// In ar, this message translates to:
  /// **'حول التطبيق'**
  String get settings_about;

  /// No description provided for @settings_version.
  ///
  /// In ar, this message translates to:
  /// **'الإصدار'**
  String get settings_version;

  /// No description provided for @settings_contract.
  ///
  /// In ar, this message translates to:
  /// **'إصدار العقد'**
  String get settings_contract;

  /// No description provided for @settings_updates.
  ///
  /// In ar, this message translates to:
  /// **'التحديثات'**
  String get settings_updates;

  /// No description provided for @settings_update_available.
  ///
  /// In ar, this message translates to:
  /// **'الإصدار {latest} متوفر. لديك {current}.'**
  String settings_update_available(String latest, String current);

  /// No description provided for @update_soft_title.
  ///
  /// In ar, this message translates to:
  /// **'يتوفر تحديث'**
  String get update_soft_title;

  /// No description provided for @update_soft_body.
  ///
  /// In ar, this message translates to:
  /// **'الإصدار {latest} متوفر. لديك {current}. ثبّت الإصدار الجديد عندما تستطيع.'**
  String update_soft_body(String latest, String current);

  /// No description provided for @update_soft_later.
  ///
  /// In ar, this message translates to:
  /// **'لاحقاً'**
  String get update_soft_later;

  /// No description provided for @device_root_warning_title.
  ///
  /// In ar, this message translates to:
  /// **'يبدو أن هذا الهاتف مُتجذَّر (root)'**
  String get device_root_warning_title;

  /// No description provided for @device_root_warning_body.
  ///
  /// In ar, this message translates to:
  /// **'هذا تنبيه فقط. يستمر التطبيق في العمل، ويواصل الخادم التحقق من كل عملية. لأعمال الرواتب والمدفوعات، استخدم هاتفاً غير مُتجذَّر.'**
  String get device_root_warning_body;

  /// No description provided for @diagnostics_timings.
  ///
  /// In ar, this message translates to:
  /// **'أزمنة استجابة الخادم'**
  String get diagnostics_timings;

  /// No description provided for @diagnostics_noTimings.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طلبات بعد'**
  String get diagnostics_noTimings;

  /// No description provided for @notifications_permission_title.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل الإشعارات؟'**
  String get notifications_permission_title;

  /// No description provided for @notifications_permission_body.
  ///
  /// In ar, this message translates to:
  /// **'احصل على تنبيه عند تحديث الطلبات أو حسابك. يمكنك التخطي والتطبيق يعمل كما هو.'**
  String get notifications_permission_body;

  /// No description provided for @notifications_permission_allow.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل'**
  String get notifications_permission_allow;

  /// No description provided for @notifications_permission_not_now.
  ///
  /// In ar, this message translates to:
  /// **'ليس الآن'**
  String get notifications_permission_not_now;

  /// No description provided for @settings_notifications.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get settings_notifications;

  /// No description provided for @notifications_status_on.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات مفعّلة على هذا الجهاز.'**
  String get notifications_status_on;

  /// No description provided for @notifications_status_off.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات متوقفة. فعّلها لتصلك تحديثات الطلبات والحساب.'**
  String get notifications_status_off;

  /// No description provided for @notifications_status_blocked.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات محظورة. اسمح بها من إعدادات الهاتف.'**
  String get notifications_status_blocked;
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
