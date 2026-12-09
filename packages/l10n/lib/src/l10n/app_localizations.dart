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

  /// Placeholder body on the orders tab until C2.
  ///
  /// In ar, this message translates to:
  /// **'ستظهر طلباتك هنا.'**
  String get orders_placeholder;

  /// Placeholder body on the statement tab until C4.
  ///
  /// In ar, this message translates to:
  /// **'سيظهر كشف حسابك هنا.'**
  String get statement_placeholder;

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
