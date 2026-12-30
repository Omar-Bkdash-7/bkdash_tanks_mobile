// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get app_title => 'بكداش';

  @override
  String get common_actionRetry => 'إعادة المحاولة';

  @override
  String get common_actionCancel => 'إلغاء';

  @override
  String get common_exitTitle => 'الخروج من التطبيق؟';

  @override
  String get common_exitBody => 'هل تريد إغلاق التطبيق؟';

  @override
  String get common_exitConfirm => 'خروج';

  @override
  String get common_loading => 'جارٍ التحميل…';

  @override
  String get common_empty => 'لا توجد بيانات بعد';

  @override
  String get common_offline => 'لا يوجد اتصال بالإنترنت';

  @override
  String get offline_banner => 'بلا اتصال — تُعرض البيانات المحفوظة';

  @override
  String get offline_actionDisabled => 'يحتاج هذا الإجراء إلى اتصال بالإنترنت';

  @override
  String get common_forbidden => 'لا تملك صلاحية لهذا الإجراء';

  @override
  String get common_actionClear => 'مسح';

  @override
  String get common_searchHint => 'بحث';

  @override
  String get common_reasonHint => 'اكتب السبب';

  @override
  String common_reasonRequired(int min) {
    return 'اكتب سببًا من $min أحرف على الأقل';
  }

  @override
  String get common_loadMore => 'تحميل المزيد';

  @override
  String get common_noMore => 'لا مزيد من العناصر';

  @override
  String get common_askAdmin => 'اطلب من المسؤول منحك الصلاحية';

  @override
  String get error_unexpected => 'حدث خطأ غير متوقع';

  @override
  String get error_unknownCode => 'تعذر عرض هذه الرسالة، راجع الدعم';

  @override
  String error_supportCode(String code) {
    return 'رمز المتابعة: $code';
  }

  @override
  String get error_network => 'تعذر الاتصال بالخادم';

  @override
  String get error_timeout => 'انتهت مهلة الاتصال، أعد المحاولة';

  @override
  String get error_unauthorized => 'انتهت الجلسة، سجّل الدخول من جديد';

  @override
  String get error_rateLimited => 'محاولات كثيرة، انتظر قليلاً';

  @override
  String get time_justNow => 'الآن';

  @override
  String time_minutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبل $count دقيقة',
      many: 'قبل $count دقيقة',
      few: 'قبل $count دقائق',
      two: 'قبل دقيقتين',
      one: 'قبل دقيقة',
      zero: 'الآن',
    );
    return '$_temp0';
  }

  @override
  String time_hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبل $count ساعة',
      many: 'قبل $count ساعة',
      few: 'قبل $count ساعات',
      two: 'قبل ساعتين',
      one: 'قبل ساعة',
      zero: 'الآن',
    );
    return '$_temp0';
  }

  @override
  String get time_yesterday => 'أمس';

  @override
  String get diagnostics_title => 'تشخيص التطبيق';

  @override
  String get diagnostics_app => 'التطبيق';

  @override
  String get diagnostics_environment => 'البيئة';

  @override
  String get diagnostics_api => 'الخادم';

  @override
  String get diagnostics_config => 'نسخة العقد';

  @override
  String get diagnostics_connectivity => 'الاتصال';

  @override
  String get diagnostics_supportCodes => 'رموز الدعم';

  @override
  String get diagnostics_noCodes => 'لا توجد رموز بعد';

  @override
  String get diagnostics_share => 'مشاركة مع الدعم';

  @override
  String get diagnostics_generated => 'وقت التوليد';

  @override
  String get diagnostics_action => 'تشخيص التطبيق';

  @override
  String get diagnostics_copied => 'تم نسخ التقرير';

  @override
  String get nav_catalogue => 'الكتالوج';

  @override
  String get nav_orders => 'الطلبات';

  @override
  String get nav_statement => 'كشف الحساب';

  @override
  String get nav_account => 'حسابي';

  @override
  String get welcome_headline => 'اطلب من المصنع مباشرة';

  @override
  String get welcome_body => 'أسعارك، طلباتك، وكشف حسابك في مكان واحد.';

  @override
  String get welcome_sign_in => 'تسجيل الدخول';

  @override
  String get welcome_create_account => 'إنشاء حساب';

  @override
  String get language_name_ar => 'العربية';

  @override
  String get language_name_en => 'English';

  @override
  String onboarding_page_of(int current, int total) {
    return 'الصفحة $current من $total';
  }

  @override
  String get onboarding_skip => 'تخطي';

  @override
  String get onboarding_next => 'التالي';

  @override
  String get onboarding_start => 'ابدأ الآن';

  @override
  String get onboarding_catalogue_title => 'أسعار المصنع في متناول يدك';

  @override
  String get onboarding_catalogue_body =>
      'اطّلع على الأصناف والأسعار المخصّصة لحسابك، مع توافر يحدّثه المصنع.';

  @override
  String get onboarding_orders_title => 'اطلب بلمسات قليلة';

  @override
  String get onboarding_orders_body =>
      'جهّز طلبك، اختر الاستلام أو التوصيل، وتابع كل تغيير من الطلب حتى الفاتورة.';

  @override
  String get onboarding_statement_title => 'كل طلب ودفعة بوضوح';

  @override
  String get onboarding_statement_body =>
      'رصيدك الجاري وفواتيرك ودفعاتك في كشف واحد يمكنك مشاركته عند الحاجة.';

  @override
  String get splash_tagline => 'جملة من المصنع مباشرة، على هاتفك.';

  @override
  String get legal_terms_link => 'شروط الاستخدام';

  @override
  String get legal_privacy_link => 'سياسة الخصوصية';

  @override
  String get legal_open_failed => 'تعذّر فتح الرابط';

  @override
  String get support_call_factory => 'اتصل بالمصنع';

  @override
  String get support_email_factory => 'راسل المصنع بالبريد';

  @override
  String get support_open_failed => 'تعذّر فتح تطبيق التواصل';

  @override
  String get startup_loading => 'جارٍ التهيئة…';

  @override
  String get startup_failed_title => 'تعذر تشغيل التطبيق';

  @override
  String get startup_failed_body =>
      'لم نتمكن من قراءة إعدادات الخدمة. تحقق من اتصالك ثم أعد المحاولة.';

  @override
  String get startup_devServer_title => 'عنوان الخادم';

  @override
  String get startup_devServer_body =>
      'هذا إصدار تطويري. إن لم يستطع الهاتف الوصول إلى عنوان الخدمة المضبوط في البناء، فأدخل عنوان جهاز التطوير على نفس شبكة Wi-Fi ثم أعد المحاولة.';

  @override
  String get startup_devServer_label => 'رابط خدمة API';

  @override
  String get startup_devServer_action => 'استخدام هذا الخادم';

  @override
  String get startup_devServer_invalid => 'أدخل عنواناً صالحاً مثل http://192.168.1.10:8081';

  @override
  String get startup_devServer_reset => 'العودة إلى عنوان البناء';

  @override
  String get update_required_title => 'التحديث مطلوب';

  @override
  String update_required_body(String latest) {
    return 'هذه النسخة لم تعد مدعومة. ثبّت النسخة $latest للمتابعة.';
  }

  @override
  String update_current_version(String current) {
    return 'نسختك الحالية: $current';
  }

  @override
  String get auth_login_title => 'تسجيل الدخول';

  @override
  String get auth_register_title => 'إنشاء حساب';

  @override
  String get auth_login_intro => 'أدخل بريدك الإلكتروني وسنرسل لك رمز الدخول.';

  @override
  String get auth_login_submit => 'إرسال الرمز';

  @override
  String get auth_login_no_account => 'ليس لديك حساب؟';

  @override
  String get auth_register_intro => 'أنشئ حسابك لدى المصنع. سنرسل رمز تأكيد إلى بريدك الإلكتروني.';

  @override
  String get auth_register_email => 'البريد الإلكتروني';

  @override
  String get auth_register_email_hint => 'you@example.com';

  @override
  String get auth_register_email_required => 'أدخل بريدك الإلكتروني';

  @override
  String get auth_register_email_invalid => 'أدخل بريداً إلكترونياً صالحاً';

  @override
  String auth_register_email_tooLong(int max) {
    return 'استخدم بريداً إلكترونياً لا يتجاوز $max حرفاً';
  }

  @override
  String get auth_register_full_name => 'الاسم الكامل';

  @override
  String get auth_register_full_name_hint => 'كما يظهر في طلباتك';

  @override
  String get auth_register_full_name_required => 'أدخل اسمك الكامل';

  @override
  String get auth_register_full_name_invalid => 'تحقق من الاسم ثم أعد المحاولة';

  @override
  String auth_register_full_name_tooLong(int max) {
    return 'استخدم اسماً لا يتجاوز $max حرفاً';
  }

  @override
  String get auth_register_phone => 'رقم الهاتف';

  @override
  String get auth_register_phone_hint => '999 123 456';

  @override
  String get auth_register_phone_required => 'أدخل رقم هاتفك';

  @override
  String get auth_register_phone_invalid => 'أدخل رقم هاتف دولياً صالحاً';

  @override
  String get auth_register_country => 'رمز الدولة';

  @override
  String get auth_register_country_search => 'ابحث بالاسم أو الرمز';

  @override
  String get phone_countryCode => 'رمز الدولة';

  @override
  String get phone_number => 'رقم الهاتف';

  @override
  String get phone_required => 'أدخل رقم الهاتف';

  @override
  String get phone_invalid => 'أدخل رقم هاتف صالحاً للدولة المختارة';

  @override
  String get phone_countrySearch => 'ابحث بالاسم أو الرمز';

  @override
  String get auth_register_locale => 'لغة الرسائل';

  @override
  String get auth_register_locale_helper => 'سنرسل رسائل حسابك بهذه اللغة.';

  @override
  String get auth_register_submit => 'إنشاء الحساب';

  @override
  String get auth_register_existing => 'هذا الحساب موجود بالفعل.';

  @override
  String get auth_register_have_account => 'لديك حساب بالفعل؟';

  @override
  String get auth_register_sign_in => 'تسجيل الدخول';

  @override
  String get auth_otp_title => 'أدخل الرمز';

  @override
  String auth_otp_for_email(String email) {
    return 'رمز الدخول إلى $email';
  }

  @override
  String get auth_otp_intro => 'أدخل الرمز الذي أرسلناه إلى بريدك الإلكتروني.';

  @override
  String get auth_otp_code_label => 'الرمز';

  @override
  String get auth_otp_code_helper => 'يمكنك لصق الرمز من رسالة البريد الإلكتروني.';

  @override
  String get auth_otp_code_required => 'أدخل الرمز من البريد الإلكتروني';

  @override
  String get auth_otp_code_invalid => 'أدخل الرمز المكوّن من 4 إلى 10 أرقام من البريد الإلكتروني';

  @override
  String get auth_otp_submit => 'تحقق';

  @override
  String get auth_otp_resend => 'إعادة إرسال الرمز';

  @override
  String auth_otp_resend_in(int seconds) {
    return 'إعادة الإرسال بعد $seconds ثانية';
  }

  @override
  String auth_otp_attempts_left(int count) {
    return 'الرمز غير صحيح. المحاولات المتبقية: $count';
  }

  @override
  String auth_otp_locked(int seconds) {
    return 'محاولات غير صحيحة كثيرة. حاول مجدداً بعد $seconds ثانية.';
  }

  @override
  String auth_otp_rate_limited(int seconds) {
    return 'طلبات كثيرة جداً. حاول مجدداً بعد $seconds ثانية.';
  }

  @override
  String get auth_otp_change_email => 'استخدام بريد إلكتروني آخر';

  @override
  String get auth_otp_missing_email =>
      'لا يحتوي هذا الرابط على بريد إلكتروني. ابدأ من صفحة تسجيل الدخول.';

  @override
  String get auth_session_revoked => 'انتهت جلستك أو أُلغيت. سجّل الدخول مجدداً للمتابعة.';

  @override
  String get auth_session_refused =>
      'تعذّر الاحتفاظ بجلستك على هذا الجهاز. سجّل الدخول مجدداً للمتابعة.';

  @override
  String get gate_preparing_title => 'نجهّز حسابك';

  @override
  String get gate_preparing_body => 'يستغرق هذا عادةً أقل من دقيقة. سننقلك تلقائياً عند الانتهاء.';

  @override
  String get gate_preparing_timeout_body =>
      'يستغرق هذا وقتاً أطول من المعتاد. أعد المحاولة بعد قليل.';

  @override
  String get gate_pending_title => 'حسابك قيد الموافقة';

  @override
  String get gate_pending_body => 'راجع فريق المبيعات طلبك. سنفتح الطلبات بعد الموافقة.';

  @override
  String get gate_blocked_title => 'الحساب موقوف';

  @override
  String get gate_blocked_body => 'تواصل مع فريق المبيعات لمعرفة سبب الإيقاف.';

  @override
  String get catalogue_placeholder => 'ستظهر المنتجات وأسعارك هنا.';

  @override
  String get catalogue_searchHint => 'ابحث بالاسم أو رمز الصنف';

  @override
  String get catalogue_emptyTitle => 'لا توجد أصناف بعد';

  @override
  String get catalogue_emptyBody => 'قائمة أسعارك فارغة حالياً. اسحب للتحديث.';

  @override
  String get catalogue_noResultsTitle => 'لا نتائج';

  @override
  String catalogue_noResultsBody(String query) {
    return 'لا يوجد صنف يطابق «$query».';
  }

  @override
  String catalogue_available(String quantity) {
    return 'المتاح: $quantity';
  }

  @override
  String get catalogue_outOfStock => 'غير متوفر';

  @override
  String get catalogue_availabilityUnknown => 'التوفر غير معروف';

  @override
  String catalogue_fromPrice(String price) {
    return 'يبدأ من $price';
  }

  @override
  String catalogue_updatedAt(String time) {
    return 'آخر تحديث $time';
  }

  @override
  String get catalogue_refreshFailed => 'تعذّر التحديث. تُعرض الأسعار المحفوظة.';

  @override
  String get catalogue_tierTitle => 'أسعار الكمية';

  @override
  String catalogue_tierFrom(String quantity) {
    return 'من $quantity';
  }

  @override
  String get catalogue_quantity => 'الكمية';

  @override
  String get catalogue_quantityInvalid => 'أدخل كمية بحد أقصى 3 منازل عشرية.';

  @override
  String get catalogue_decreaseQuantity => 'إنقاص الكمية';

  @override
  String get catalogue_increaseQuantity => 'زيادة الكمية';

  @override
  String get catalogue_estimate => 'الإجمالي التقديري';

  @override
  String get catalogue_estimateNote => 'يُثبّت المعمل السعر النهائي عند تنفيذ الطلب.';

  @override
  String get catalogue_addToCart => 'أضف إلى السلة';

  @override
  String get catalogue_addedToCart => 'أُضيف إلى السلة';

  @override
  String get catalogue_cartFull => 'السلة ممتلئة.';

  @override
  String get catalogue_cannotAddOutOfStock => 'هذا الصنف غير متوفر ولا يمكن إضافته إلى السلة.';

  @override
  String catalogue_exceedsStock(String quantity) {
    return 'المتاح فقط $quantity.';
  }

  @override
  String get catalogue_unitPrice => 'سعر الوحدة';

  @override
  String get catalogue_itemUnavailable => 'هذا الصنف لم يعد في قائمة أسعارك.';

  @override
  String get catalogue_sku => 'رمز الصنف';

  @override
  String catalogue_priceList(String code) {
    return 'قائمة الأسعار: $code';
  }

  @override
  String get orders_placeholder => 'ستظهر طلباتك هنا.';

  @override
  String get statement_title => 'كشف الحساب';

  @override
  String get statement_loadFailed => 'تعذّر تحميل كشف الحساب';

  @override
  String get statement_opening => 'الرصيد الافتتاحي';

  @override
  String get statement_closing => 'الرصيد الختامي';

  @override
  String get statement_entries => 'الحركات';

  @override
  String statement_entryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حركة',
      many: '$count حركة',
      few: '$count حركات',
      two: 'حركتان',
      one: 'حركة واحدة',
      zero: 'لا توجد حركات',
    );
    return '$_temp0';
  }

  @override
  String get statement_emptyTitle => 'لا توجد حركات في هذه الفترة';

  @override
  String get statement_emptyBody => 'جرّب فترة أخرى أو عملة أخرى، أو تحقق لاحقًا.';

  @override
  String get statement_period => 'الفترة';

  @override
  String get statement_thisMonth => 'هذا الشهر';

  @override
  String get statement_lastThirtyDays => 'آخر 30 يومًا';

  @override
  String get statement_lastNinetyDays => 'آخر 90 يومًا';

  @override
  String get statement_customRange => 'فترة مخصصة';

  @override
  String get statement_periodAll => 'كل الحركات';

  @override
  String get statement_untilToday => 'حتى اليوم';

  @override
  String statement_periodFrom(String start) {
    return 'من $start';
  }

  @override
  String statement_periodRange(String start, String end) {
    return 'من $start إلى $end';
  }

  @override
  String get statement_runningBalance => 'الرصيد التراكمي';

  @override
  String get statement_entryOther => 'حركة أخرى';

  @override
  String get statement_shareCsv => 'مشاركة CSV';

  @override
  String statement_shareSubject(String currency) {
    return 'كشف الحساب ($currency)';
  }

  @override
  String get statement_shareFailed => 'تعذّرت مشاركة كشف الحساب. حاول مرة أخرى.';

  @override
  String get account_user_id => 'معرّف الحساب';

  @override
  String get account_role => 'الدور';

  @override
  String get account_diagnostics => 'تشخيص التطبيق';

  @override
  String get account_sign_out => 'تسجيل الخروج';

  @override
  String get account_sign_out_confirm_title => 'تسجيل الخروج من هذا الحساب؟';

  @override
  String get account_sign_out_confirm_body =>
      'ستنتهي الجلسة وتُحذف البيانات المحفوظة لهذا الحساب على هذا الجهاز.';

  @override
  String get account_delete => 'حذف الحساب';

  @override
  String get account_delete_title => 'حذف حسابك';

  @override
  String get account_delete_intro => 'قبل المتابعة، هذا ما يعنيه حذف الحساب:';

  @override
  String get account_delete_profile => 'يُحذف اسمك وهاتفك وبريدك الإلكتروني وعنوانك من ملف العميل.';

  @override
  String get account_delete_history => 'تبقى الطلبات والفواتير والمدفوعات محفوظة كسجل مالي للمصنع.';

  @override
  String get account_delete_sessions => 'تنتهي كل الجلسات، بما فيها هذا الهاتف.';

  @override
  String get account_delete_conditions =>
      'يمكنك حذف الحساب عندما لا يكون عليك أو لك رصيد، وعندما لا يكون هناك طلب قيد التنفيذ.';

  @override
  String get account_delete_confirm_title => 'حذف هذا الحساب نهائياً؟';

  @override
  String get account_delete_confirm_body =>
      'لا يمكن التراجع عن هذا الإجراء. يُخفى ملفك الشخصي وتُسجَّل خروجك من هذا الجهاز.';

  @override
  String get account_delete_confirm_action => 'حذف الحساب';

  @override
  String get account_delete_send_code => 'إرسال رمز التأكيد';

  @override
  String account_delete_code_for(String email) {
    return 'رمز تأكيد الحذف إلى $email';
  }

  @override
  String get account_delete_code_intro =>
      'أدخل الرمز الذي وصل إلى بريدك الإلكتروني لتأكيد أنك صاحب الحساب.';

  @override
  String get account_delete_email_helper => 'استخدم البريد الإلكتروني الذي تسجل الدخول به.';

  @override
  String get account_delete_submit => 'حذف حسابي';

  @override
  String get account_delete_retry => 'إعادة المحاولة';

  @override
  String get account_delete_balance_title => 'الرصيد غير مسدد';

  @override
  String get account_delete_balance_body =>
      'لا يزال على الحساب رصيد بعملة واحدة على الأقل. سدده مع المصنع ثم أعد المحاولة.';

  @override
  String get account_delete_orders_title => 'هناك طلبات قيد التنفيذ';

  @override
  String get account_delete_orders_body =>
      'لا يزال أحد الطلبات قيد التنفيذ. انتظر انتهاءه أو ألغِه ثم أعد المحاولة.';

  @override
  String get account_delete_staff_title => 'لا يمكن حذف هذا الحساب من هنا';

  @override
  String get account_delete_staff_body => 'حسابات الموظفين والمشرفين يوقفها مسؤول المصنع.';

  @override
  String get account_delete_other_account =>
      'هذا الرمز يخص حساباً آخر. استخدم بريد الحساب الذي سجلت الدخول به.';

  @override
  String get account_delete_error_title => 'لم يكتمل حذف الحساب';

  @override
  String get account_delete_error_body =>
      'لم يكتمل الطلب. أعد المحاولة، وإذا استمرت المشكلة تواصل مع الدعم.';

  @override
  String get route_not_found_title => 'الصفحة غير موجودة';

  @override
  String get route_not_found_body => 'الرابط الذي فتحته لا ينتمي إلى هذا التطبيق.';

  @override
  String get gate_check_again => 'إعادة الفحص';

  @override
  String get account_load_failed_title => 'تعذّر تحميل حسابك';

  @override
  String get account_load_failed_body =>
      'تحقق من اتصالك ثم أعد المحاولة. إذا استمرت المشكلة تواصل مع الدعم.';

  @override
  String get account_settings => 'اللغة والمظهر';

  @override
  String get account_customer_code => 'رمز العميل';

  @override
  String get account_contact_name => 'جهة الاتصال';

  @override
  String get account_phone => 'الهاتف';

  @override
  String get account_email => 'البريد الإلكتروني';

  @override
  String get account_address => 'العنوان';

  @override
  String get account_city => 'المدينة';

  @override
  String get account_help => 'المساعدة والشروط';

  @override
  String get settings_title => 'اللغة والمظهر';

  @override
  String get settings_language => 'اللغة';

  @override
  String get settings_language_helper => 'يبدأ التطبيق بلغة جهازك، ويمكنك اختيار لغة أخرى من هنا.';

  @override
  String get settings_appearance => 'المظهر';

  @override
  String get settings_appearance_helper => 'خيار «النظام» يتبع إعداد الفاتح أو الداكن في جهازك.';

  @override
  String get settings_theme_system => 'النظام';

  @override
  String get settings_theme_light => 'فاتح';

  @override
  String get settings_theme_dark => 'داكن';

  @override
  String get settings_numbers_note => 'تُعرض الأرقام دائمًا بالأرقام اللاتينية (0-9) في كل اللغات.';

  @override
  String get settings_text_size => 'حجم النص';

  @override
  String get settings_text_size_helper =>
      'يتبع حجم النص إعداد حجم النص في هاتفك. غيّره من إعدادات الهاتف.';

  @override
  String get settings_text_size_preview => 'معاينة: الطلبات والأسعار وكشف الحساب بهذا الحجم.';

  @override
  String get settings_app_lock => 'قفل التطبيق';

  @override
  String get settings_app_lock_helper => 'اطلب بصمة إصبعك أو وجهك أو قفل شاشة هاتفك عند العودة.';

  @override
  String get settings_app_lock_enabled => 'قفل التطبيق';

  @override
  String get settings_app_lock_enabled_helper => 'مفعّل افتراضيًا. يستخدم القفل قفل شاشة هاتفك.';

  @override
  String get settings_app_lock_background => 'بعد مغادرة التطبيق';

  @override
  String get settings_app_lock_background_helper => 'يُقفل التطبيق عند عودتك بعد هذه المدة.';

  @override
  String get settings_app_lock_inactivity => 'بعد عدم النشاط';

  @override
  String get settings_app_lock_inactivity_helper =>
      'يُقفل التطبيق عندما لا تُلمس الشاشة لهذه المدة.';

  @override
  String get settings_app_lock_immediately => 'فورًا';

  @override
  String settings_app_lock_minutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دقيقة',
      many: '$count دقيقة',
      few: '$count دقائق',
      two: 'دقيقتان',
      one: 'دقيقة واحدة',
      zero: '0 دقيقة',
    );
    return '$_temp0';
  }

  @override
  String get settings_app_lock_device_note => 'اضبط قفل شاشة على هاتفك لاستخدام قفل التطبيق.';

  @override
  String get staff_lock_title => 'التطبيق مقفل';

  @override
  String get staff_lock_body => 'افتح القفل بقفل شاشة هاتفك للمتابعة.';

  @override
  String get staff_lock_unlock => 'فتح القفل';

  @override
  String get staff_lock_prompt_reason => 'فتح قفل تطبيق بكداش';

  @override
  String get staff_lock_failed => 'لم ينجح ذلك. حاول مرة أخرى.';

  @override
  String get staff_lock_sign_out => 'تسجيل الخروج';

  @override
  String get staff_app_title => 'بكداش للموظفين';

  @override
  String get staff_splash_tagline => 'أدر المصنع من هاتفك.';

  @override
  String get staff_home_heading => 'مساحة عمل الموظفين';

  @override
  String get staff_home_subtitle => 'لوحة المتابعة والمبيعات والمخزون في مكان واحد.';

  @override
  String get staff_home_environment => 'البيئة';

  @override
  String get staff_home_origin => 'الخادم';

  @override
  String get customers_title => 'العملاء';

  @override
  String get customers_searchHint => 'ابحث بالاسم أو الرمز أو الهاتف';

  @override
  String get customers_empty => 'لا يوجد عملاء';

  @override
  String get customers_emptyBody => 'غيّر البحث أو الفلاتر، أو أضف عميلاً جديداً.';

  @override
  String get customers_detailTitle => 'بطاقة العميل';

  @override
  String get customers_code => 'الرمز';

  @override
  String get customers_type => 'النوع';

  @override
  String get customers_contact => 'جهة الاتصال';

  @override
  String get customers_phone => 'الهاتف';

  @override
  String get customers_email => 'البريد';

  @override
  String get customers_city => 'المدينة';

  @override
  String get customers_creditLimit => 'سقف الدين';

  @override
  String get customers_paymentTerms => 'مهلة السداد';

  @override
  String customers_paymentTermsDays(int days) {
    return '$days يوم';
  }

  @override
  String get customers_taxNumber => 'الرقم الضريبي';

  @override
  String get customers_notes => 'ملاحظات';

  @override
  String get customers_quickLinks => 'روابط سريعة';

  @override
  String get customers_openOrders => 'الطلبات';

  @override
  String get customers_openInvoices => 'الفواتير';

  @override
  String get customers_openStatement => 'كشف الحساب';

  @override
  String get customers_mergedNote => 'هذا الحساب مدموج في حساب آخر.';

  @override
  String get customers_typeWholesale => 'جملة';

  @override
  String get customers_typeRetail => 'مفرق';

  @override
  String get customers_typeWalkIn => 'زائر';

  @override
  String get customers_statusPending => 'بانتظار الموافقة';

  @override
  String get customers_statusActive => 'نشط';

  @override
  String get customers_statusBlocked => 'موقوف';

  @override
  String get customers_statementTitle => 'كشف الحساب';

  @override
  String get customers_statementCurrency => 'العملة';

  @override
  String get customers_statementThisMonth => 'هذا الشهر';

  @override
  String get customers_statementLastMonth => 'الشهر الماضي';

  @override
  String get customers_statementLastThirtyDays => '30 يوماً';

  @override
  String get customers_statementThisYear => 'هذه السنة';

  @override
  String get customers_statementAllTime => 'الكل';

  @override
  String get customers_statementCustom => 'مخصص';

  @override
  String get customers_statementOpening => 'الرصيد الافتتاحي';

  @override
  String get customers_statementClosing => 'الرصيد الختامي';

  @override
  String get customers_statementEntries => 'الحركات';

  @override
  String get customers_statementEmpty => 'لا حركات في هذه الفترة.';

  @override
  String get customers_statementShareCsv => 'مشاركة CSV';

  @override
  String get customers_statementCsvCopied => 'تم نسخ CSV إلى الحافظة.';

  @override
  String get customers_statementCsvFailed => 'لم يُحمّل CSV. حاول مرة أخرى.';

  @override
  String get customers_entryOpening => 'رصيد افتتاحي';

  @override
  String get customers_entryInvoice => 'فاتورة';

  @override
  String get customers_entryInvoiceCancel => 'فاتورة ملغاة';

  @override
  String get customers_entryPayment => 'دفعة';

  @override
  String get customers_entryPaymentVoid => 'دفعة ملغاة';

  @override
  String get customers_entryReturnCredit => 'رصيد مرتجع';

  @override
  String get customers_entryAdjustment => 'تسوية';

  @override
  String get customers_entryWriteOff => 'شطب';

  @override
  String get customers_statusMerged => 'مدموج';

  @override
  String get customers_name => 'الاسم';

  @override
  String get customers_address => 'العنوان';

  @override
  String get customers_new => 'عميل جديد';

  @override
  String get customers_edit => 'تعديل العميل';

  @override
  String get customers_save => 'حفظ';

  @override
  String get customers_created => 'تم إنشاء العميل';

  @override
  String get customers_updated => 'تم حفظ العميل';

  @override
  String get customers_fieldRequired => 'مطلوب';

  @override
  String get customers_fieldCode => 'من 1 إلى 20 حرفاً أو رقماً أو نقطة أو شرطة';

  @override
  String get customers_fieldPhone => 'يحتاج الهاتف 6 أرقام على الأقل';

  @override
  String get customers_fieldEmail => 'أدخل بريداً إلكترونياً صالحاً';

  @override
  String get customers_fieldAmount => 'حتى 16 رقماً ومنزلتين عشريتين';

  @override
  String get customers_fieldTerms => 'أدخل من 0 إلى 365 يوماً';

  @override
  String get customers_approve => 'موافقة';

  @override
  String get customers_approveTitle => 'الموافقة على العميل';

  @override
  String get customers_approveBody => 'الموافقة تفتح حساب العميل في تطبيق العملاء.';

  @override
  String get customers_approveLocale => 'لغة الحساب';

  @override
  String get customers_localeArabic => 'العربية';

  @override
  String get customers_localeEnglish => 'الإنجليزية';

  @override
  String get customers_approved => 'تمت الموافقة على العميل';

  @override
  String get customers_merge => 'دمج';

  @override
  String get customers_mergeTitle => 'دمج هذا العميل';

  @override
  String get customers_mergeBody =>
      'تنتقل المستندات والرصيد إلى العميل الباقي. لا يمكن التراجع عن ذلك.';

  @override
  String get customers_mergeSearch => 'العميل الباقي';

  @override
  String get customers_mergeSearchHint => 'الاسم أو الرمز أو الهاتف';

  @override
  String get customers_mergeNoMatch => 'لا يوجد عميل للدمج فيه. ابحث مرة أخرى.';

  @override
  String customers_mergeConfirm(String code) {
    return 'اكتب الرمز $code للتأكيد';
  }

  @override
  String get customers_mergeCodeMismatch => 'الرمز غير مطابق';

  @override
  String get customers_mergeAction => 'دمج الحسابين';

  @override
  String get customers_merged => 'تم دمج العميلين';

  @override
  String get customers_openingBalance => 'الرصيد الافتتاحي';

  @override
  String get customers_openingBalanceTitle => 'الرصيد الافتتاحي';

  @override
  String get customers_openingBalanceBody =>
      'قيد افتتاحي واحد لكل عملة. المبلغ موقّع: الرقم الموجب هو ما على العميل.';

  @override
  String get customers_openingAmount => 'المبلغ';

  @override
  String get customers_openingCurrency => 'العملة';

  @override
  String get customers_openingDate => 'تاريخ العمل';

  @override
  String get customers_openingNote => 'السبب';

  @override
  String get customers_openingAllowNonEmpty => 'الدفتر تحرك؛ أضف القيد مع ذلك';

  @override
  String get customers_openingAction => 'تسجيل الرصيد الافتتاحي';

  @override
  String get customers_openingPosted => 'تم تسجيل الرصيد الافتتاحي';

  @override
  String get invoices_title => 'الفواتير';

  @override
  String get invoices_searchHint => 'ابحث بالرقم أو العميل';

  @override
  String get invoices_empty => 'لا توجد فواتير';

  @override
  String get invoices_emptyBody => 'غيّر البحث أو الفلاتر، أو أضف فاتورة.';

  @override
  String get invoices_new => 'فاتورة جديدة';

  @override
  String get invoices_create => 'إنشاء الفاتورة';

  @override
  String get invoices_created => 'تم إنشاء الفاتورة كمسودة';

  @override
  String get invoices_fromOrder => 'من الطلب';

  @override
  String get invoices_customer => 'العميل';

  @override
  String get invoices_currency => 'العملة';

  @override
  String get invoices_rate => 'سعر الصرف';

  @override
  String get invoices_rateHint => 'وحدات العملة الأساسية لوحدة واحدة من هذه العملة';

  @override
  String invoices_officialRate(String rate) {
    return 'السعر الرسمي: $rate';
  }

  @override
  String get invoices_deliveryMethod => 'التسليم';

  @override
  String get invoices_lines => 'البنود';

  @override
  String get invoices_manualPrice => 'سعر يدوي';

  @override
  String get invoices_manualPriceHint => 'اتركه فارغاً لاستخدام قائمة أسعار العميل';

  @override
  String get invoices_manualPriceReason => 'سبب السعر اليدوي';

  @override
  String get invoices_manualPriceReasonRequired => 'اكتب سبب السعر اليدوي';

  @override
  String get invoices_totals => 'الإجماليات';

  @override
  String get invoices_subtotal => 'المجموع';

  @override
  String get invoices_discount => 'الخصم';

  @override
  String get invoices_tax => 'الضريبة';

  @override
  String get invoices_deliveryFee => 'أجرة التوصيل';

  @override
  String get invoices_total => 'الإجمالي';

  @override
  String get invoices_totalBase => 'الإجمالي بالعملة الأساسية';

  @override
  String get invoices_paid => 'المدفوع';

  @override
  String get invoices_note => 'ملاحظة';

  @override
  String get invoices_dueDate => 'تاريخ الاستحقاق';

  @override
  String get invoices_order => 'الطلب';

  @override
  String get invoices_openOrder => 'فتح الطلب';

  @override
  String get invoices_statusDraft => 'مسودة';

  @override
  String get invoices_statusConfirming => 'قيد التأكيد';

  @override
  String get invoices_statusConfirmed => 'مؤكدة';

  @override
  String get invoices_statusRejected => 'مرفوضة';

  @override
  String get invoices_statusCancelled => 'ملغاة';

  @override
  String get invoices_paymentUnpaid => 'غير مدفوعة';

  @override
  String get invoices_paymentPartial => 'مدفوعة جزئياً';

  @override
  String get invoices_paymentPaid => 'مدفوعة';

  @override
  String get invoices_deliveryNotRequired => 'بلا توصيل';

  @override
  String get invoices_deliveryPending => 'التوصيل معلّق';

  @override
  String get invoices_deliveryDelivered => 'تم التسليم';

  @override
  String get invoices_draftNote => 'المسودة ليست ديناً بعد. التأكيد هو الخطوة التالية.';

  @override
  String get invoices_confirm => 'تأكيد الفاتورة';

  @override
  String get invoices_confirming => 'جارٍ التأكيد. فحص المخزون يعمل.';

  @override
  String get invoices_cancel => 'إلغاء الفاتورة';

  @override
  String get invoices_cancelBody => 'الإلغاء يعكس الدين ويعيد المخزون، ويُحفظ السبب.';

  @override
  String get invoices_cancelled => 'تم إلغاء الفاتورة';

  @override
  String get invoices_creditOverride => 'تجاوز حد الائتمان';

  @override
  String get invoices_creditOverrideHint => 'فقط عندما يوافق مدير على البيع.';

  @override
  String get invoices_rejectedHint => 'رفض فحص المخزون هذه الفاتورة.';

  @override
  String get invoices_rejectedFix => 'افحص المخزون أو سجّل دفعة أولاً، ثم أكّد مرة أخرى.';

  @override
  String get orders_title => 'الطلبات';

  @override
  String get orders_searchHint => 'ابحث بالرقم أو العميل';

  @override
  String get orders_empty => 'لا توجد طلبات';

  @override
  String get orders_emptyBody => 'غيّر البحث أو الفلاتر، أو أضف طلباً.';

  @override
  String get orders_new => 'طلب جديد';

  @override
  String get orders_customer => 'العميل';

  @override
  String get orders_statusDraft => 'مسودة';

  @override
  String get orders_statusRequested => 'مطلوب';

  @override
  String get orders_statusConfirmed => 'مؤكد';

  @override
  String get orders_statusPartiallyInvoiced => 'مفوتر جزئياً';

  @override
  String get orders_statusInvoiced => 'مفوتر';

  @override
  String get orders_statusCancelled => 'ملغى';

  @override
  String get orders_statusRejected => 'مرفوض';

  @override
  String get orders_sourceStaff => 'الموظفون';

  @override
  String get orders_sourceCustomerApp => 'تطبيق العملاء';

  @override
  String get orders_customerAppFlag => 'من تطبيق العملاء';

  @override
  String get orders_reservation => 'المخزون';

  @override
  String get orders_reservationNotRequired => 'لا حاجة لفحص المخزون';

  @override
  String get orders_reservationPending => 'جارٍ فحص المخزون';

  @override
  String get orders_reservationApplied => 'تم حجز المخزون';

  @override
  String get orders_reservationFailed => 'فشل فحص المخزون';

  @override
  String get orders_reservationFailedHint => 'تواصل مع العميل وأعد المحاولة لاحقاً.';

  @override
  String get orders_lines => 'البنود';

  @override
  String orders_lineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count بند',
      many: '$count بنداً',
      few: '$count بنود',
      two: 'بندان',
      one: 'بند واحد',
      zero: 'لا بنود',
    );
    return '$_temp0';
  }

  @override
  String get orders_item => 'المادة';

  @override
  String get orders_quantity => 'الكمية';

  @override
  String get orders_addLine => 'إضافة بند';

  @override
  String get orders_currency => 'العملة';

  @override
  String get orders_deliveryMethod => 'التسليم';

  @override
  String get orders_pickup => 'استلام';

  @override
  String get orders_deliver => 'توصيل';

  @override
  String get orders_requestedFor => 'تاريخ التسليم المطلوب';

  @override
  String get orders_orderDate => 'تاريخ الطلب';

  @override
  String get orders_subtotal => 'المجموع';

  @override
  String get orders_discount => 'الخصم';

  @override
  String get orders_tax => 'الضريبة';

  @override
  String get orders_deliveryFee => 'أجرة التوصيل';

  @override
  String get orders_total => 'الإجمالي';

  @override
  String get orders_totalBase => 'الإجمالي بالعملة الأساسية';

  @override
  String get orders_notes => 'ملاحظة العميل';

  @override
  String get orders_internalNote => 'ملاحظة داخلية';

  @override
  String get orders_confirm => 'تأكيد';

  @override
  String get orders_reject => 'رفض';

  @override
  String get orders_cancel => 'إلغاء الطلب';

  @override
  String get orders_rejectBody => 'يرى العميل هذا السبب ويبقى على الطلب.';

  @override
  String get orders_cancelBody => 'الإلغاء يحرر حجز المخزون ويُحفظ السبب.';

  @override
  String get orders_confirmed => 'تم تأكيد الطلب';

  @override
  String get orders_rejected => 'تم رفض الطلب';

  @override
  String get orders_cancelled => 'تم إلغاء الطلب';

  @override
  String get orders_create => 'إنشاء الطلب';

  @override
  String get orders_created => 'تم إنشاء الطلب كمسودة';

  @override
  String get orders_customerHint => 'الاسم أو الرمز أو الهاتف';

  @override
  String get orders_noCustomer => 'اختر عميلاً';

  @override
  String get orders_noLines => 'أضف بنداً واحداً على الأقل';

  @override
  String get orders_fieldQty => 'أدخل كمية حتى 15 رقماً و3 منازل عشرية';

  @override
  String get priceLists_title => 'قوائم الأسعار';

  @override
  String get priceLists_searchHint => 'ابحث بالرمز أو الاسم';

  @override
  String get priceLists_empty => 'لا توجد قوائم أسعار';

  @override
  String get priceLists_emptyBody => 'غيّر البحث، أو أضف قائمة أسعار.';

  @override
  String get priceLists_new => 'قائمة أسعار جديدة';

  @override
  String get priceLists_editList => 'تعديل قائمة الأسعار';

  @override
  String get priceLists_code => 'الرمز';

  @override
  String get priceLists_name => 'الاسم';

  @override
  String get priceLists_default => 'افتراضية';

  @override
  String get priceLists_active => 'نشطة';

  @override
  String get priceLists_inactive => 'غير نشطة';

  @override
  String get priceLists_yes => 'نعم';

  @override
  String get priceLists_no => 'لا';

  @override
  String get priceLists_save => 'حفظ';

  @override
  String get priceLists_saved => 'تم حفظ قائمة الأسعار';

  @override
  String get priceLists_tiers => 'الشرائح';

  @override
  String get priceLists_noTiers => 'لا توجد شرائح بعد';

  @override
  String get priceLists_noTiersBody => 'أضف شريحة لتحديد سعر لمادة.';

  @override
  String get priceLists_addTier => 'إضافة شريحة';

  @override
  String get priceLists_item => 'المادة';

  @override
  String get priceLists_itemHint => 'الرمز أو الاسم';

  @override
  String get priceLists_noItem => 'لا توجد مادة';

  @override
  String get priceLists_minQty => 'من الكمية';

  @override
  String get priceLists_unitPrice => 'سعر الوحدة';

  @override
  String get priceLists_removeTier => 'حذف هذه الشريحة؟';

  @override
  String get priceLists_remove => 'حذف';

  @override
  String get priceLists_tierSaved => 'تم حفظ الشريحة';

  @override
  String get priceLists_tierRemoved => 'تم حذف الشريحة';

  @override
  String get priceLists_catalogueForbidden =>
      'لا يمكنك قراءة دليل المواد، فالبحث عن المواد غير متاح.';

  @override
  String get priceLists_fieldRequired => 'مطلوب';

  @override
  String get priceLists_fieldCode => 'من 1 إلى 20 حرفاً أو رقماً أو نقطة أو شرطة';

  @override
  String get priceLists_fieldQty => 'حتى 15 رقماً و3 منازل عشرية';

  @override
  String get priceLists_fieldPrice => 'حتى 12 رقماً و6 منازل عشرية';

  @override
  String get dashboard_title => 'لوحة المتابعة';

  @override
  String dashboard_asOf(String time) {
    return 'حتى $time';
  }

  @override
  String get dashboard_partUnavailable => 'هذا القسم غير متاح مؤقتاً. أعد المحاولة بعد قليل.';

  @override
  String get dashboard_receivables => 'ذمم العملاء';

  @override
  String get dashboard_payables => 'ذمم الموردين';

  @override
  String get dashboard_stockValue => 'قيمة المخزون';

  @override
  String get dashboard_cash => 'النقد';

  @override
  String get dashboard_todaySales => 'مبيعات اليوم';

  @override
  String dashboard_customerCount(int count) {
    return 'العملاء: $count';
  }

  @override
  String dashboard_overLimit(int count) {
    return 'تجاوز الحد: $count';
  }

  @override
  String dashboard_itemCount(int count) {
    return 'الأصناف: $count';
  }

  @override
  String dashboard_lowStock(int count) {
    return 'تحت الحد: $count';
  }

  @override
  String get dashboard_forbidden => 'لوحة المتابعة تحتاج صلاحية قراءة التقارير.';

  @override
  String get home_queue_title => 'قائمة العمل';

  @override
  String home_queue_orders(int count) {
    return 'طلبات بانتظار التأكيد: $count';
  }

  @override
  String home_queue_customers(int count) {
    return 'عملاء بانتظار الموافقة: $count';
  }

  @override
  String home_queue_drafts(int count) {
    return 'مسودات: $count';
  }

  @override
  String get home_queue_allClear => 'لا شيء ينتظرك الآن.';

  @override
  String get home_queue_unavailable => 'تعذر قراءة قائمة المهام.';

  @override
  String get home_quick_title => 'إجراءات سريعة';

  @override
  String get home_quick_newInvoice => 'فاتورة جديدة';

  @override
  String get home_quick_recordPayment => 'تسجيل دفعة';

  @override
  String get home_quick_cashSale => 'بيع نقدي';

  @override
  String get home_quick_stockCheck => 'فحص المخزون';

  @override
  String get home_quick_attendance => 'الحضور';

  @override
  String get staff_onboarding_dashboard_title => 'المصنع كله في لمحة';

  @override
  String get staff_onboarding_dashboard_body =>
      'تابع مبيعات اليوم والطلبات وتقدّم الإنتاج فور تسجيل الدخول.';

  @override
  String get staff_onboarding_sales_title => 'أنشئ الطلبات وسجّل الدفعات';

  @override
  String get staff_onboarding_sales_body =>
      'أنشئ طلب العميل وأصدر الفاتورة وسجّل الدفعة في مسار واحد.';

  @override
  String get staff_onboarding_inventory_title => 'مخزون يطابق الرفوف';

  @override
  String get staff_onboarding_inventory_body =>
      'تحقق من المتاح وسجّل الحركات وحضّر أوامر الإنتاج من القائمة نفسها.';

  @override
  String get staff_action_go_home => 'الذهاب إلى الرئيسية';

  @override
  String get staff_module_home => 'الرئيسية';

  @override
  String get staff_module_sales => 'المبيعات';

  @override
  String get staff_module_inventory => 'المخزون';

  @override
  String get staff_module_production => 'الإنتاج';

  @override
  String get staff_module_procurement => 'المشتريات';

  @override
  String get staff_module_hr => 'الموارد البشرية';

  @override
  String get staff_module_finance => 'المالية';

  @override
  String get staff_module_admin => 'الإدارة';

  @override
  String get staff_module_more => 'المزيد';

  @override
  String get staff_modules_title => 'وحداتك';

  @override
  String get staff_modules_empty =>
      'لا توجد وحدات مفعّلة لهذا الحساب بعد. اطلب من المسؤول منحك الوصول.';

  @override
  String staff_module_placeholder_body(String module) {
    return 'وحدة $module مرتبطة بسجل الصلاحيات، وتصل شاشاتها في مهمة لاحقة.';
  }

  @override
  String get staff_more_title => 'المزيد';

  @override
  String get staff_more_settings => 'الإعدادات';

  @override
  String get staff_more_account => 'الحساب';

  @override
  String get staff_sign_out => 'تسجيل الخروج';

  @override
  String get staff_sign_out_confirm_title => 'تسجيل الخروج؟';

  @override
  String get staff_sign_out_confirm_body => 'ستحتاج إلى رمز بريد جديد لتسجيل الدخول مرة أخرى.';

  @override
  String get staff_not_allowed_title => 'الوصول مطلوب';

  @override
  String staff_not_allowed_body(String module) {
    return 'لا يملك حسابك صلاحية فتح $module. اطلب من المسؤول منحك الوصول.';
  }

  @override
  String get staff_not_allowed_retry => 'تحقق مرة أخرى';

  @override
  String get staff_only_title => 'يلزم حساب موظف';

  @override
  String get staff_only_body =>
      'هذا حساب عميل. استخدم تطبيق بكداش للعملاء، أو سجّل الدخول بحساب موظف.';

  @override
  String get staff_login_title => 'دخول الموظفين';

  @override
  String get staff_login_intro => 'استخدم بريد العمل، وسنرسل لك رمز تسجيل الدخول.';

  @override
  String get staff_home_open_module => 'افتح وحدة';

  @override
  String staff_more_role(String role) {
    return 'مسجّل الدخول بصفتك $role';
  }

  @override
  String get staff_role_admin => 'مسؤول';

  @override
  String get staff_role_staff => 'موظف';

  @override
  String get staff_role_customer => 'عميل';

  @override
  String staff_permission_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صلاحيات',
      one: 'صلاحية واحدة',
      zero: 'لا صلاحيات',
    );
    return '$_temp0';
  }

  @override
  String get document_processing => 'المستند قيد المعالجة…';

  @override
  String get document_processingCapped => 'لا يزال قيد المعالجة؛ يستمر فحص الحالة في الخلفية.';

  @override
  String get document_processingFailed => 'تعذّر فحص حالة المستند.';

  @override
  String get document_actionCheckNow => 'تحقّق الآن';

  @override
  String get document_actionsDisabled => 'الإجراءات غير متاحة أثناء معالجة المستند.';

  @override
  String get document_lines => 'البنود';

  @override
  String get document_addLine => 'إضافة بند';

  @override
  String get document_noLines => 'لا توجد بنود بعد';

  @override
  String get document_totals => 'الإجماليات';

  @override
  String get document_timelineDone => 'مكتمل';

  @override
  String get document_timelineCurrent => 'الحالية';

  @override
  String get document_timelinePending => 'قيد الانتظار';

  @override
  String get document_conflictTitle => 'تغيّر المستند';

  @override
  String get document_conflictBody =>
      'حفظ شخص آخر هذا المستند قبل حفظك. أعد تحميل نسخة الخادم ثم أعد تطبيق التعديلات التي ما زالت تنطبق.';

  @override
  String get document_conflictChangedBy => 'غيّره';

  @override
  String get document_conflictVersion => 'إصدار الخادم';

  @override
  String get document_conflictReapply => 'إعادة التحميل مع إبقاء تعديلاتي';

  @override
  String get document_conflictReload => 'إعادة التحميل';

  @override
  String get document_conflictKeepEditing => 'متابعة التحرير';

  @override
  String get document_conflictLocalEdits => 'تعديلات يمكن إعادة تطبيقها';

  @override
  String get document_conflictDroppedEdits => 'تعديلات لم تعد تنطبق';

  @override
  String get document_moneySection => 'العملة وسعر الصرف';

  @override
  String get document_rate => 'سعر الصرف';

  @override
  String get document_rateLocked => 'سعر الصرف محدّد من الخادم.';

  @override
  String get document_baseEquivalent => 'المكافئ بالعملة الأساسية';

  @override
  String get document_deviationWarning =>
      'السعر يختلف عن السعر الرسمي. تحقّق من المبلغ قبل التأكيد.';

  @override
  String get document_pendingTitle => 'الإرسالات المعلّقة';

  @override
  String get document_pendingEmpty => 'لا توجد إرسالات معلّقة.';

  @override
  String get document_pendingCheck => 'فحص الحالة';

  @override
  String get document_pendingRetry => 'إعادة المحاولة بالمفتاح نفسه';

  @override
  String get document_pendingDiscard => 'تجاهل';

  @override
  String get document_pendingDiscardBlocked => 'افحص الحالة قبل التجاهل.';

  @override
  String get document_pendingCreated => 'حُفظ';

  @override
  String get document_pendingKey => 'المفتاح';

  @override
  String get document_pendingVerified => 'تم التحقق';

  @override
  String get document_pendingUnverified => 'بانتظار التحقق';

  @override
  String get document_pendingChecking => 'جارٍ فحص الحالة…';

  @override
  String get document_lineItem => 'الصنف';

  @override
  String get document_lineChoose => 'اختر صنفاً';

  @override
  String get document_lineSearch => 'ابحث في الأصناف';

  @override
  String get document_lineNoResults => 'لا توجد أصناف مطابقة.';

  @override
  String get document_lineQuantity => 'الكمية';

  @override
  String get document_linePrice => 'سعر الوحدة';

  @override
  String get document_lineTotal => 'إجمالي البند';

  @override
  String get document_lineRemove => 'إزالة البند';

  @override
  String get document_lineQuantityInvalid => 'الكمية تسمح بثلاث خانات عشرية كحد أقصى.';

  @override
  String get document_linePriceInvalid => 'أدخل سعراً صالحاً.';

  @override
  String get document_lineRequired => 'اختر صنفاً وأدخل الكمية والسعر.';

  @override
  String get document_currency => 'العملة';

  @override
  String get document_clearFilters => 'مسح الفلاتر';

  @override
  String get document_pendingCheckFailed => 'تعذّر فحص الحالة. حاول مرة أخرى.';

  @override
  String get document_pendingRetryFailed => 'تعذّرت إعادة إرسال الطلب. مفتاحه ما زال محفوظاً.';

  @override
  String get document_pendingDiscarded => 'تم تجاهل الإرسال.';

  @override
  String get staff_more_pendingSubtitle => 'إرسالات مالية غير محسومة';

  @override
  String get staff_more_documentKit => 'مجموعة المستندات';

  @override
  String get document_kit_title => 'مجموعة المستندات';

  @override
  String get document_kit_tabDocument => 'مستند';

  @override
  String get document_kit_tabLists => 'القوائم';

  @override
  String get document_kit_intro => 'شاشة تجريبية تجمع مكوّنات المستند.';

  @override
  String get document_kit_statusDraft => 'مسودة';

  @override
  String get document_kit_statusConfirmed => 'مؤكد';

  @override
  String get document_kit_finish => 'إنهاء المعالجة';

  @override
  String get document_kit_customer => 'العميل';

  @override
  String get document_kit_customerName => 'النور للتجارة';

  @override
  String get document_kit_itemCement => 'إسمنت ٥٠ كغ';

  @override
  String get document_kit_itemSteel => 'حديد تسليح ١٠ مم';

  @override
  String get document_kit_confirm => 'تأكيد المستند';

  @override
  String get document_kit_confirmed => 'تم التأكيد';

  @override
  String get document_kit_timeout => 'لم يستجب الخادم. المفتاح محفوظ، لذا إعادة المحاولة آمنة.';

  @override
  String get document_kit_showConflict => 'عرض تعارض الإصدار';

  @override
  String get document_kit_void => 'إلغاء المسودة';

  @override
  String get document_kit_voidReason => 'لماذا تُلغى هذه المسودة؟';

  @override
  String get document_kit_voided => 'أُلغيت المسودة.';

  @override
  String get document_kit_recent => 'المستندات الأخيرة';

  @override
  String get document_kit_search => 'ابحث في المستندات';

  @override
  String get document_kit_pendingSample => 'تأكيد INV-2026-000123';

  @override
  String get document_kit_pendingSubtitle => 'تأكيد انتهت مهلته';

  @override
  String get document_kit_total => 'الإجمالي';

  @override
  String get payments_title => 'الإيصالات';

  @override
  String get payments_empty => 'لا توجد إيصالات';

  @override
  String get payments_emptyBody => 'تظهر الدفعات المسجلة هنا.';

  @override
  String get payments_new => 'تسجيل دفعة';

  @override
  String get payments_customer => 'العميل';

  @override
  String get payments_customerHint => 'ابحث بالاسم أو الرمز';

  @override
  String get payments_noCustomer => 'لا يوجد عميل مطابق';

  @override
  String get payments_method => 'طريقة الدفع';

  @override
  String get payments_methodCash => 'نقدًا';

  @override
  String get payments_methodBankTransfer => 'حوالة مصرفية';

  @override
  String get payments_methodOther => 'أخرى';

  @override
  String get payments_tenderTitle => 'المبلغ المستلم';

  @override
  String get payments_tenderCurrency => 'عملة المبلغ المستلم';

  @override
  String get payments_tenderAmount => 'المبلغ المستلم';

  @override
  String get payments_settleCurrency => 'عملة التسوية';

  @override
  String get payments_settleAmount => 'مبلغ التسوية';

  @override
  String get payments_settleAmountHint => 'اتركه فارغًا لتسوية مبلغ الاستلام';

  @override
  String get payments_rate => 'سعر الصرف';

  @override
  String get payments_rateHint => 'وحدات العملة الأساسية لوحدة من عملة التسوية';

  @override
  String get payments_allocation => 'التخصيص';

  @override
  String get payments_allocationAuto => 'تلقائي';

  @override
  String get payments_allocationManual => 'اختيار الفواتير';

  @override
  String get payments_allocationAutoHint => 'تسدد الخدمة أقدم الفواتير المفتوحة أولًا.';

  @override
  String get payments_invoices => 'الفواتير المفتوحة';

  @override
  String get payments_noInvoices => 'لا توجد فاتورة مفتوحة لهذا العميل';

  @override
  String get payments_allocateHint => 'المبلغ المخصص لهذه الفاتورة';

  @override
  String get payments_preview => 'معاينة';

  @override
  String get payments_previewTender => 'المستلم';

  @override
  String get payments_previewSettle => 'التسوية';

  @override
  String get payments_previewRate => 'السعر';

  @override
  String get payments_previewUnallocated => 'غير مخصص';

  @override
  String get payments_record => 'تسجيل الدفعة';

  @override
  String get payments_recorded => 'تم تسجيل الإيصال';

  @override
  String get payments_amountInvalid => 'أدخل مبلغًا صالحًا';

  @override
  String get payments_rateInvalid => 'أدخل سعر صرف صالحًا';

  @override
  String get payments_detailTitle => 'الإيصال';

  @override
  String get payments_statusConfirmed => 'مؤكد';

  @override
  String get payments_statusVoided => 'ملغى';

  @override
  String get payments_receiptNo => 'رقم الإيصال';

  @override
  String get payments_date => 'التاريخ';

  @override
  String get payments_baseAmount => 'المبلغ بالعملة الأساسية';

  @override
  String get payments_unallocated => 'غير مخصص';

  @override
  String get payments_allocations => 'التخصيصات';

  @override
  String payments_allocationTo(String invoiceNo) {
    return 'الفاتورة $invoiceNo';
  }

  @override
  String get payments_openInvoice => 'فتح الفاتورة';

  @override
  String get payments_receivedBy => 'استلمها';

  @override
  String get payments_reference => 'المرجع';

  @override
  String get payments_note => 'ملاحظة';

  @override
  String get payments_void => 'إلغاء الإيصال';

  @override
  String get payments_voidBody => 'الإلغاء يعكس الإيصال ويحرر فواتيره. يُحفظ السبب.';

  @override
  String get payments_voidConsequences => 'النتائج';

  @override
  String get payments_voidConsequenceReversal => 'يُرجع قيد عكسي المبلغ.';

  @override
  String get payments_voidConsequenceInvoices => 'تعود الفواتير مفتوحة.';

  @override
  String get payments_voided => 'تم إلغاء الإيصال';

  @override
  String get payments_voidNotAllowed => 'لا يمكن إلغاء هذا الإيصال.';

  @override
  String get payments_shareReceipt => 'مشاركة الإيصال';

  @override
  String get payments_amount => 'المبلغ';

  @override
  String get payments_currency => 'العملة';

  @override
  String get cashSale_title => 'بيع نقدي';

  @override
  String get cashSale_scanHint => 'امسح أو ابحث عن صنف';

  @override
  String get cashSale_add => 'إضافة';

  @override
  String get cashSale_itemNotFound => 'لا يوجد صنف مطابق';

  @override
  String get cashSale_items => 'الأصناف';

  @override
  String get cashSale_emptyItems => 'أضف صنفًا واحدًا على الأقل.';

  @override
  String get cashSale_quantity => 'الكمية';

  @override
  String get cashSale_remove => 'إزالة';

  @override
  String get cashSale_total => 'الإجمالي';

  @override
  String get cashSale_totalBase => 'الإجمالي بالعملة الأساسية';

  @override
  String get cashSale_currency => 'عملة البيع';

  @override
  String get cashSale_rate => 'سعر الصرف';

  @override
  String get cashSale_tenderCurrency => 'الدفع بعملة';

  @override
  String get cashSale_tenderAmount => 'المبلغ المستلم';

  @override
  String get cashSale_change => 'الباقي';

  @override
  String get cashSale_changeShort => 'المبلغ أقل من الإجمالي.';

  @override
  String get cashSale_confirm => 'تثبيت البيع';

  @override
  String get cashSale_posted => 'تم تثبيت البيع';

  @override
  String get cashSale_newSale => 'بيع جديد';

  @override
  String get cashSale_receipt => 'الإيصال';

  @override
  String get cashSale_customer => 'العميل';

  @override
  String get cashSale_customerRequired => 'اختر عميلًا';

  @override
  String get cashSale_quantityInvalid => 'أدخل كمية صالحة';

  @override
  String get returns_title => 'المرتجعات';

  @override
  String get returns_empty => 'لا توجد مرتجعات';

  @override
  String get returns_emptyBody => 'أنشئ مرتجعًا من فاتورة.';

  @override
  String get returns_new => 'مرتجع جديد';

  @override
  String get returns_invoice => 'الفاتورة';

  @override
  String get returns_invoiceHint => 'ابحث عن فاتورة برقمها';

  @override
  String get returns_noInvoice => 'لا توجد فاتورة مطابقة';

  @override
  String get returns_customer => 'العميل';

  @override
  String get returns_reason => 'السبب';

  @override
  String get returns_reasonRequired => 'اكتب سبب الإرجاع';

  @override
  String get returns_lines => 'البنود المرتجعة';

  @override
  String get returns_quantity => 'الكمية';

  @override
  String returns_remaining(String qty) {
    return 'قابل للإرجاع: $qty';
  }

  @override
  String get returns_condition => 'الحالة';

  @override
  String get returns_conditionRestock => 'إلى المخزون';

  @override
  String get returns_conditionScrap => 'تالف';

  @override
  String get returns_create => 'إنشاء المرتجع';

  @override
  String get returns_created => 'تم إنشاء المرتجع';

  @override
  String get returns_statusDraft => 'مسودة';

  @override
  String get returns_statusConfirmed => 'مؤكد';

  @override
  String get returns_statusCancelled => 'ملغى';

  @override
  String get returns_inventoryNotRequired => 'لا حاجة لإعادة التخزين';

  @override
  String get returns_inventoryPending => 'إعادة التخزين معلقة';

  @override
  String get returns_inventoryApplied => 'أعيد إلى المخزون';

  @override
  String get returns_inventoryFailed => 'فشلت إعادة التخزين';

  @override
  String get returns_inventoryFailedBody =>
      'رفضت خدمة المخزون إعادة التخزين. أعد المحاولة عندما تستجيب.';

  @override
  String get returns_retry => 'إعادة محاولة التخزين';

  @override
  String get returns_retryHint => 'يُعاد استخدام المفتاح نفسه، فلا يمكن أن يتكرر التخزين.';

  @override
  String get returns_retried => 'أعيدت محاولة التخزين';

  @override
  String get returns_detailTitle => 'المرتجع';

  @override
  String get returns_date => 'التاريخ';

  @override
  String get returns_total => 'الإجمالي';

  @override
  String get returns_totalBase => 'الإجمالي بالعملة الأساسية';

  @override
  String get returns_openInvoice => 'فتح الفاتورة';

  @override
  String get returns_noLines => 'اختر بندًا واحدًا على الأقل';

  @override
  String get returns_quantityInvalid => 'أدخل كمية صالحة';

  @override
  String get returns_currency => 'العملة';

  @override
  String get receipt_title => 'إيصال';

  @override
  String get receipt_share => 'مشاركة PDF';

  @override
  String get receipt_saved => 'حُفظ ملف PDF ونُسخ مساره.';

  @override
  String get receipt_failed => 'تعذر إنشاء ملف PDF';

  @override
  String get receipt_preview => 'معاينة';

  @override
  String get receipt_number => 'الرقم';

  @override
  String get receipt_date => 'التاريخ';

  @override
  String get receipt_customer => 'العميل';

  @override
  String get receipt_amount => 'المبلغ';

  @override
  String get receipt_total => 'الإجمالي';

  @override
  String get receipt_preparedBy => 'أعدّه';

  @override
  String get receipt_paymentTitle => 'إيصال دفع';

  @override
  String get receipt_cashSaleTitle => 'إيصال بيع نقدي';

  @override
  String get receipt_statementTitle => 'كشف حساب';

  @override
  String get receipt_statementPeriod => 'الفترة';

  @override
  String get receipt_opening => 'الرصيد الافتتاحي';

  @override
  String get receipt_closing => 'الرصيد الختامي';

  @override
  String get receipt_footer => 'صدر من تطبيق الموظفين';

  @override
  String get receipt_lineItem => 'الصنف';

  @override
  String get receipt_lineQuantity => 'الكمية';

  @override
  String get receipt_lineAmount => 'المبلغ';

  @override
  String get cashSale_noPrice => 'لا يوجد سعر لهذا الصنف بعملة البيع.';

  @override
  String get payments_voidReason => 'سبب الإلغاء';

  @override
  String get cart_title => 'السلة';

  @override
  String get cart_emptyTitle => 'سلتك فارغة';

  @override
  String get cart_emptyBody => 'أضف أصنافاً من قائمة الأسعار لتبدأ طلباً.';

  @override
  String get cart_browseCatalogue => 'تصفّح قائمة الأسعار';

  @override
  String get cart_subtotal => 'المجموع التقديري';

  @override
  String get cart_estimateNote => 'هذا تقدير. يؤكد المعمل السعر النهائي عند قبول الطلب.';

  @override
  String get cart_checkout => 'متابعة الطلب';

  @override
  String get cart_cartFull => 'السلة ممتلئة (100 صنف كحد أقصى).';

  @override
  String get cart_quantity => 'الكمية';

  @override
  String get cart_unitPrice => 'سعر الوحدة';

  @override
  String get cart_lineTotal => 'إجمالي السطر';

  @override
  String get cart_remove => 'إزالة';

  @override
  String get cart_unavailable => 'لم يعد هذا الصنف في قائمة الأسعار.';

  @override
  String get cart_outOfStock => 'لا يوجد رصيد متاح الآن.';

  @override
  String get cart_exceedsStock => 'الكمية تتجاوز الرصيد المتاح.';

  @override
  String get cart_unavailableHint => 'راجع هذه السطور قبل الإرسال.';

  @override
  String get cart_checkingPrices => 'جارٍ التحقق من الأسعار…';

  @override
  String get cart_checkFailed => 'تعذّر التحقق من الأسعار. الأسعار المعروضة هي آخر ما وصل.';

  @override
  String get cart_viewCart => 'عرض السلة';

  @override
  String get cart_quantityInvalid => 'أدخل كمية صحيحة.';

  @override
  String get cart_noLinesInCurrency => 'لا أصناف بهذه العملة.';

  @override
  String get cart_openCart => 'فتح السلة';

  @override
  String cart_lineCount(int count) {
    return '$count صنف';
  }

  @override
  String get checkout_title => 'إتمام الطلب';

  @override
  String get checkout_reviewTitle => 'مراجعة الطلب';

  @override
  String get checkout_method => 'طريقة الاستلام';

  @override
  String get checkout_pickup => 'استلام من المعمل';

  @override
  String get checkout_delivery => 'توصيل';

  @override
  String get checkout_address => 'عنوان التوصيل';

  @override
  String get checkout_contactName => 'اسم المستلم';

  @override
  String get checkout_contactPhone => 'هاتف المستلم';

  @override
  String get checkout_requestedDate => 'التاريخ المطلوب';

  @override
  String get checkout_dateHint => 'بتوقيت المعمل. لا يمكن اختيار يوم ماضٍ.';

  @override
  String get checkout_note => 'ملاحظة';

  @override
  String get checkout_noteHint => 'تعليمات اختيارية للمعمل';

  @override
  String get checkout_continue => 'مراجعة';

  @override
  String get checkout_back => 'تعديل';

  @override
  String get checkout_submit => 'إرسال الطلب';

  @override
  String get checkout_estimateNote => 'المجاميع تقديرية. السعر النهائي يحدده المعمل عند القبول.';

  @override
  String get checkout_deliveryFeeNote => 'أجرة التوصيل يحددها المعمل.';

  @override
  String get checkout_required => 'هذا الحقل مطلوب.';

  @override
  String get checkout_phoneInvalid => 'أدخل رقماً دولياً صحيحاً مثل ‎+963…';

  @override
  String get checkout_dateInPast => 'اختر اليوم أو يوماً بعده.';

  @override
  String get checkout_tooLong => 'النص طويل جداً.';

  @override
  String get checkout_currency => 'العملة';

  @override
  String get checkout_errorInactive => 'حسابك غير مفعّل للطلب الآن.';

  @override
  String get checkout_errorItemChanged => 'تغيّرت قائمة الأسعار. راجع السلة ثم أعد المحاولة.';

  @override
  String get checkout_errorInProgress => 'طلبك السابق قيد المعالجة. انتظر قليلاً.';

  @override
  String get checkout_placed => 'أُرسل الطلب.';

  @override
  String get checkout_kept => 'بقيت أصناف سلتك كما هي.';

  @override
  String get orders_allStatuses => 'الكل';

  @override
  String get orders_refreshFailed => 'تعذّر التحديث.';

  @override
  String get orderDetail_title => 'الطلب';

  @override
  String get orderDetail_notFoundTitle => 'الطلب غير موجود';

  @override
  String get orderDetail_notFoundBody => 'قد يكون الرابط قديماً أو لا يخص حسابك.';

  @override
  String get orderDetail_timeline => 'المسار';

  @override
  String get orderDetail_rejectReason => 'سبب الرفض';

  @override
  String get orderDetail_reservation => 'المخزون';

  @override
  String get orderDetail_reservationPending => 'جارٍ التحقق من المخزون…';

  @override
  String get orderDetail_reservationApplied => 'حُجز المخزون.';

  @override
  String get orderDetail_reservationFailed => 'سنراجع معك التوفر.';

  @override
  String get orderDetail_reservationNotRequired => 'لا يلزم حجز مخزون.';

  @override
  String get orderDetail_deliveryTo => 'التوصيل إلى';

  @override
  String get orderDetail_pickupAt => 'الاستلام من المعمل';

  @override
  String get orderDetail_note => 'ملاحظتك';

  @override
  String get orderDetail_placedAt => 'تاريخ الطلب';

  @override
  String get orderDetail_requestedFor => 'مطلوب في';

  @override
  String get orderDetail_timelineRequested => 'أُرسل';

  @override
  String get orderDetail_timelineConfirmed => 'مؤكد';

  @override
  String get orderDetail_timelinePartiallyInvoiced => 'فُوترة جزئية';

  @override
  String get orderDetail_timelineInvoiced => 'مفوتر';

  @override
  String get orderDetail_timelineRejected => 'مرفوض';

  @override
  String get orderDetail_timelineCancelled => 'ملغى';

  @override
  String orderDetail_updatedAt(String time) {
    return 'آخر تحديث $time';
  }

  @override
  String cart_priceChanged(String from, String to) {
    return 'تغيّر السعر من $from إلى $to.';
  }

  @override
  String get checkout_totals => 'المجاميع';

  @override
  String get businessDate => 'تاريخ العمل';

  @override
  String get common_actionAdd => 'إضافة';

  @override
  String get common_actionClose => 'إغلاق';

  @override
  String get common_actionContinue => 'متابعة';

  @override
  String get common_actionEdit => 'تعديل';

  @override
  String get common_actionRemove => 'إزالة';

  @override
  String get common_actionSave => 'حفظ';

  @override
  String get common_more => 'المزيد';

  @override
  String get inventory_title => 'المخزون';

  @override
  String get inventory_searchHint => 'ابحث بالاسم أو برمز الصنف';

  @override
  String get inventory_itemsEmpty => 'لا توجد أصناف';

  @override
  String get inventory_itemsEmptyBody => 'غيّر البحث أو المرشحات، أو أنشئ صنفاً.';

  @override
  String get inventory_itemTitle => 'صنف';

  @override
  String get inventory_itemNew => 'صنف جديد';

  @override
  String get inventory_itemCreate => 'إنشاء الصنف';

  @override
  String get inventory_itemCreated => 'تم إنشاء الصنف';

  @override
  String get inventory_itemEdit => 'تعديل الصنف';

  @override
  String get inventory_itemSaved => 'تم حفظ الصنف';

  @override
  String get inventory_itemArchived => 'تم أرشفة الصنف';

  @override
  String get inventory_itemArchive => 'أرشفة الصنف';

  @override
  String get inventory_itemArchiveBody => 'يختفي الصنف من كل القوائم، ويبقى سجله في دفتر الحركة.';

  @override
  String inventory_itemArchiveConfirm(String name) {
    return 'أرشفة $name؟';
  }

  @override
  String get inventory_itemConflict => 'تغيّر هذا الصنف على الخادم. أعد تحميله وحاول مرة أخرى.';

  @override
  String get inventory_itemType => 'نوع الصنف';

  @override
  String get inventory_typeRawMaterial => 'مادة أولية';

  @override
  String get inventory_typeConsumable => 'مستهلك';

  @override
  String get inventory_typeFinishedGood => 'منتج نهائي';

  @override
  String get inventory_typeTradedGood => 'بضاعة متاجرة';

  @override
  String get inventory_sku => 'رمز الصنف';

  @override
  String get inventory_skuHint => 'حروف أو أرقام أو نقطة أو شرطة أو شرطة سفلية';

  @override
  String get inventory_skuInvalid => 'من 1 إلى 40 حرفاً أو رقماً أو نقطة أو شرطة';

  @override
  String get inventory_name => 'الاسم';

  @override
  String get inventory_nameEn => 'الاسم بالإنجليزية';

  @override
  String get inventory_nameRequired => 'الاسم مطلوب.';

  @override
  String get inventory_barcode => 'الباركود';

  @override
  String get inventory_barcodeHint => 'امسح الباركود أو اكتبه';

  @override
  String get inventory_barcodeEditHint => 'اتركه فارغاً للإبقاء على الباركود الحالي.';

  @override
  String get inventory_barcodeDuplicate => 'هذا الباركود مستخدم لصنف آخر.';

  @override
  String get inventory_groupCode => 'رمز المجموعة';

  @override
  String get inventory_description => 'الوصف';

  @override
  String get inventory_image => 'الصورة';

  @override
  String get inventory_imageChoose => 'اختر صورة';

  @override
  String get inventory_imageChange => 'غيّر الصورة';

  @override
  String get inventory_imageRemove => 'أزل الصورة';

  @override
  String get inventory_imageHint => 'JPEG أو PNG أو WebP، بحد أقصى 5 ميغابايت.';

  @override
  String get inventory_imageInvalidType => 'اختر صورة JPEG أو PNG أو WebP.';

  @override
  String get inventory_imageTooLarge => 'حجم الصورة أكبر من 5 ميغابايت.';

  @override
  String get inventory_imageRequired => 'اختر صورة للصنف.';

  @override
  String get inventory_minStockLevel => 'الحد الأدنى للمخزون';

  @override
  String get inventory_unit => 'الوحدة';

  @override
  String get inventory_unitRequired => 'اختر وحدة.';

  @override
  String get inventory_unitsUnavailable => 'الوحدات غير متاحة. تحقق من صلاحيتك.';

  @override
  String get inventory_unitsForTypeEmpty =>
      'لا توجد وحدات محددة لهذا النوع من الأصناف. اطلب من المشرف إضافتها.';

  @override
  String get inventory_unitsTitle => 'الوحدات';

  @override
  String get inventory_unitsNote =>
      'تظهر الوحدات لأنواع الأصناف المختارة هنا. يمكن للمشرف إضافة وحدة أو تعديلها.';

  @override
  String get inventory_unitNew => 'وحدة جديدة';

  @override
  String get inventory_unitEdit => 'تعديل الوحدة';

  @override
  String get inventory_unitCreated => 'تم إنشاء الوحدة';

  @override
  String get inventory_unitUpdated => 'تم تحديث الوحدة';

  @override
  String get inventory_unitCode => 'رمز الوحدة';

  @override
  String get inventory_unitName => 'اسم الوحدة';

  @override
  String get inventory_unitCodeHint => 'من 1 إلى 10 أحرف أو أرقام أو نقطة أو شرطة أو شرطة سفلية';

  @override
  String get inventory_unitCodeInvalid =>
      'أدخل من 1 إلى 10 أحرف أو أرقام أو نقطة أو شرطة أو شرطة سفلية.';

  @override
  String get inventory_unitKind => 'نوع الوحدة';

  @override
  String get inventory_unitKindWeight => 'الوزن';

  @override
  String get inventory_unitKindVolume => 'الحجم';

  @override
  String get inventory_unitKindCount => 'العدد';

  @override
  String get inventory_unitKindLength => 'الطول';

  @override
  String get inventory_itemTypes => 'أنواع الأصناف';

  @override
  String get inventory_itemTypeAll => 'كل أنواع الأصناف';

  @override
  String get inventory_unitItemTypesHint =>
      'اترك الكل غير محدد لإظهار هذه الوحدة لكل أنواع الأصناف.';

  @override
  String get inventory_category => 'الفئة';

  @override
  String get inventory_categoryNone => 'بلا فئة';

  @override
  String get inventory_categoryName => 'اسم الفئة';

  @override
  String get inventory_categoryNew => 'فئة جديدة';

  @override
  String get inventory_categoryCreated => 'تم إنشاء الفئة';

  @override
  String get inventory_categoryUpdated => 'تم تحديث الفئة';

  @override
  String get inventory_categoryDeleted => 'تم حذف الفئة';

  @override
  String get inventory_categoryEdit => 'تعديل الفئة';

  @override
  String get inventory_categoryDelete => 'حذف الفئة';

  @override
  String inventory_categoryDeleteConfirm(String name) {
    return 'حذف $name؟ الأصناف التي تستخدمه ستمنع الحذف.';
  }

  @override
  String get inventory_categoriesTitle => 'الفئات';

  @override
  String get inventory_categoriesEmpty => 'لا توجد فئات';

  @override
  String get inventory_categoriesNote =>
      'تحمل الفئات نوع الصنف وسعات الخزانات وصورة. يمكن للمسؤول إضافة فئة أو تعديلها أو حذفها.';

  @override
  String get inventory_categoryItemTypeHint =>
      'تظهر هذه الفئة فقط لنوع الصنف المختار. اختر كل أنواع الأصناف لإظهارها لكل الأنواع.';

  @override
  String get inventory_categoriesForTypeEmpty =>
      'لا توجد فئات محددة لهذا النوع من الأصناف. اطلب من المشرف إضافتها.';

  @override
  String get inventory_categorySizes => 'السعات بالليتر';

  @override
  String get inventory_categorySizesHint =>
      'أرقام صحيحة موجبة بالليتر، مفصولة بفواصل مثل 500، 1000';

  @override
  String get inventory_categorySizesInvalid => 'أدخل أرقاماً صحيحة موجبة بالليتر مفصولة بفواصل.';

  @override
  String get inventory_sortOrder => 'ترتيب العرض';

  @override
  String get inventory_sortOrderInvalid => 'أدخل رقماً صحيحاً بين -1000 و1000.';

  @override
  String inventory_tankSize(int liters, String barrels) {
    return '$liters ليتر ($barrels برميل)';
  }

  @override
  String inventory_tankSizeOne(int liters, String barrels) {
    return '$liters ليتر ($barrels برميل)';
  }

  @override
  String get inventory_tankSpec => 'مواصفات الخزان';

  @override
  String get inventory_tankShape => 'شكل الخزان';

  @override
  String get inventory_shapeVerticalCylinder => 'أسطواني عمودي';

  @override
  String get inventory_shapeHorizontalCylinder => 'أسطواني أفقي';

  @override
  String get inventory_shapeRectangular => 'مستطيل';

  @override
  String get inventory_shapeConical => 'مخروطي';

  @override
  String get inventory_shapeOther => 'آخر';

  @override
  String get inventory_tankColor => 'اللون';

  @override
  String get inventory_tankColorRequired => 'اختر لون الخزان.';

  @override
  String get inventory_colorRed => 'أحمر';

  @override
  String get inventory_colorWhite => 'أبيض';

  @override
  String get inventory_colorBlack => 'أسود';

  @override
  String get inventory_colorGray => 'رمادي';

  @override
  String get inventory_tankCapacity => 'السعة بالليتر';

  @override
  String get inventory_tankCapacityHint => 'اختر سعة من الفئة المختارة.';

  @override
  String get inventory_tankCapacityRequired => 'اختر السعة بالليتر.';

  @override
  String get inventory_tankCapacitySelect => 'اختر السعة';

  @override
  String get inventory_tankCapacityNeedCategory => 'اختر فئة أولاً.';

  @override
  String get inventory_litersUnit => 'ليتر';

  @override
  String get inventory_quantity => 'الكمية';

  @override
  String get inventory_quantityInvalid => 'رقم بثلاث خانات عشرية كحد أقصى';

  @override
  String get inventory_onHand => 'الموجود';

  @override
  String get inventory_reserved => 'المحجوز';

  @override
  String get inventory_available => 'المتاح';

  @override
  String get inventory_itemOpenFromList => 'افتح الصنف من قائمة المخزون لعرضه وتعديله كاملاً.';

  @override
  String get inventory_lowStockOnly => 'المخزون المنخفض فقط';

  @override
  String get inventory_lowStock => 'مخزون منخفض';

  @override
  String get inventory_avgCost => 'متوسط الكلفة';

  @override
  String get inventory_stockValue => 'قيمة المخزون';

  @override
  String get inventory_value => 'القيمة';

  @override
  String inventory_lastMovement(String date) {
    return 'آخر حركة: $date';
  }

  @override
  String get inventory_balancesTitle => 'أرصدة المخزون';

  @override
  String get inventory_balancesEmpty => 'لا توجد أرصدة';

  @override
  String get inventory_balancesEmptyBody => 'غيّر المرشح، أو افتح قائمة الأصناف.';

  @override
  String get inventory_ledgerTitle => 'دفتر حركة المخزون';

  @override
  String get inventory_ledgerForItem => 'افتح دفتر حركة هذا الصنف';

  @override
  String get inventory_ledgerEmpty => 'لا توجد حركات';

  @override
  String get inventory_ledgerEmptyBody => 'غيّر المرشحات أو الفترة الزمنية.';

  @override
  String get inventory_balanceAfter => 'الرصيد بعد الحركة';

  @override
  String get inventory_oneItem => 'صنف واحد';

  @override
  String get inventory_anyDate => 'أي تاريخ';

  @override
  String get inventory_movementOpening => 'رصيد افتتاحي';

  @override
  String get inventory_movementPurchase => 'شراء';

  @override
  String get inventory_movementProductionConsume => 'استهلاك إنتاج';

  @override
  String get inventory_movementProductionOutput => 'ناتج إنتاج';

  @override
  String get inventory_movementFuel => 'وقود';

  @override
  String get inventory_movementSale => 'بيع';

  @override
  String get inventory_movementSaleReturn => 'مرتجع بيع';

  @override
  String get inventory_movementAdjustment => 'تسوية';

  @override
  String get inventory_availabilityTitle => 'فحص الإتاحة';

  @override
  String get inventory_availabilityLines => 'أصناف للفحص';

  @override
  String get inventory_availabilityEmpty => 'لا أصناف بعد';

  @override
  String get inventory_availabilityEmptyBody => 'امسح باركوداً أو ابحث باسم لإضافة أول صنف.';

  @override
  String get inventory_availabilityCheck => 'افحص الإتاحة';

  @override
  String get inventory_availabilityResult => 'النتيجة';

  @override
  String get inventory_availabilitySufficient => 'الكل متاح';

  @override
  String get inventory_availabilityShort => 'بعض الأصناف ناقصة';

  @override
  String get inventory_requested => 'المطلوب';

  @override
  String get inventory_shortage => 'النقص';

  @override
  String get inventory_scanHint => 'امسح أو ابحث عن صنف';

  @override
  String inventory_scanUnknown(String term) {
    return 'لا شيء يطابق \"$term\".';
  }

  @override
  String get inventory_scanUnknownTitle => 'باركود غير معروف';

  @override
  String get inventory_scanNoStock => 'لا يوجد سجل مخزون لهذا الصنف بعد.';

  @override
  String get inventory_stocktakeTitle => 'الجرد';

  @override
  String get inventory_stocktakeNew => 'جرد جديد';

  @override
  String get inventory_stocktakeSaveDraft => 'حفظ المسودة';

  @override
  String inventory_stocktakeSaved(String docNo) {
    return 'تم حفظ المسودة $docNo';
  }

  @override
  String get inventory_stocktakeConfirm => 'تأكيد الجرد';

  @override
  String get inventory_stocktakeConfirmTitle => 'راجع الجرد';

  @override
  String get inventory_stocktakeConfirmBody =>
      'التأكيد يكتب الجرد في دفتر الحركة ولا يمكن التراجع عنه.';

  @override
  String get inventory_stocktakeConfirmFinalTitle => 'هل تريد تطبيق هذا الجرد؟';

  @override
  String get inventory_stocktakeConfirmFinalBody => 'تتغير الكميات الآن. لا يمكن التراجع عن هذا.';

  @override
  String inventory_stocktakeConfirmFinalBodyFor(int lines, String increase) {
    return '$lines سطراً تتغير، وبإجمالي $increase إضافة. لا يمكن التراجع عن هذا.';
  }

  @override
  String inventory_stocktakeConfirmed(String docNo) {
    return 'تم تطبيق الجرد $docNo';
  }

  @override
  String get inventory_stocktakeCancelDraft => 'إلغاء المسودة';

  @override
  String get inventory_stocktakeCancelBody => 'تُلغى المسودة وتبقى في السجل. اكتب السبب.';

  @override
  String inventory_stocktakeCancelled(String docNo) {
    return 'أُلغي المستند $docNo';
  }

  @override
  String get inventory_stocktakeDiscard => 'إسقاط العد المحلي';

  @override
  String get inventory_stocktakeDiscardBody =>
      'يُحذف العد من هذا الجهاز. تبقى المسودة المحفوظة على الخادم.';

  @override
  String get inventory_stocktakeResumed => 'تم استئناف جرد من هذا الجهاز.';

  @override
  String get inventory_stocktakeEmpty => 'لم يُحسب شيء بعد';

  @override
  String get inventory_stocktakeEmptyBody => 'امسح صنفاً لإضافة أول سطر.';

  @override
  String get inventory_systemQty => 'كمية النظام';

  @override
  String get inventory_countedQty => 'المحسوب';

  @override
  String get inventory_difference => 'الفرق';

  @override
  String get inventory_notCounted => 'لم يُحسب';

  @override
  String get inventory_lineNote => 'ملاحظة السطر';

  @override
  String get inventory_reason => 'السبب';

  @override
  String get inventory_cancelReason => 'سبب الإلغاء';

  @override
  String inventory_increases(int count) {
    return '$count زيادة';
  }

  @override
  String inventory_decreases(int count) {
    return '$count نقص';
  }

  @override
  String get inventory_draftVersion => 'نسخة المسودة';

  @override
  String get inventory_adjustmentsTitle => 'تسويات المخزون';

  @override
  String get inventory_adjustmentsEmpty => 'لا توجد تسويات';

  @override
  String get inventory_adjustmentsEmptyBody => 'ابدأ جرداً لحساب الأصناف.';

  @override
  String get inventory_adjustmentTitle => 'تسوية';

  @override
  String get inventory_adjustmentType => 'النوع';

  @override
  String get inventory_adjustmentTypeOpening => 'جرد افتتاحي';

  @override
  String get inventory_adjustmentTypeStocktake => 'جرد';

  @override
  String get inventory_adjustmentTypeManual => 'يدوي';

  @override
  String get inventory_adjustmentStatusDraft => 'مسودة';

  @override
  String get inventory_adjustmentStatusConfirmed => 'مؤكد';

  @override
  String get inventory_adjustmentStatusCancelled => 'ملغى';

  @override
  String get inventory_adjustmentLines => 'الأسطر';

  @override
  String inventory_adjustmentLineCount(int count) {
    return '$count سطر';
  }

  @override
  String get procurement_title => 'المشتريات';

  @override
  String get procurement_suppliers => 'الموردون';

  @override
  String get suppliers_title => 'المورد';

  @override
  String get suppliers_searchHint => 'ابحث عن مورد';

  @override
  String get suppliers_empty => 'لا يوجد موردون';

  @override
  String get suppliers_emptyBody => 'أضف أول مورد لبدء المشتريات.';

  @override
  String get suppliers_new => 'مورد جديد';

  @override
  String get suppliers_edit => 'تعديل المورد';

  @override
  String get suppliers_code => 'الرمز';

  @override
  String get suppliers_name => 'الاسم';

  @override
  String get suppliers_contact => 'جهة الاتصال';

  @override
  String get suppliers_phone => 'الهاتف';

  @override
  String get suppliers_email => 'البريد الإلكتروني';

  @override
  String get suppliers_address => 'العنوان';

  @override
  String get suppliers_taxNumber => 'الرقم الضريبي';

  @override
  String get suppliers_defaultCurrency => 'العملة الافتراضية';

  @override
  String get suppliers_defaultCurrencyNone => 'بدون عملة افتراضية';

  @override
  String get suppliers_paymentTerms => 'مهلة الدفع بالأيام';

  @override
  String get suppliers_notes => 'ملاحظات';

  @override
  String get suppliers_save => 'حفظ';

  @override
  String get suppliers_cancel => 'إلغاء';

  @override
  String get suppliers_confirm => 'تأكيد';

  @override
  String get suppliers_created => 'تم إنشاء المورد.';

  @override
  String get suppliers_updated => 'تم تحديث المورد.';

  @override
  String get suppliers_fieldRequired => 'هذا الحقل مطلوب.';

  @override
  String get suppliers_fieldCode => 'استخدم من 1 إلى 20 حرفاً أو رقماً أو . _ -';

  @override
  String get suppliers_fieldPhone => 'رقم الهاتف غير صالح.';

  @override
  String get suppliers_fieldEmail => 'البريد الإلكتروني غير صالح.';

  @override
  String get suppliers_fieldTerms => 'استخدم من 0 إلى 365 يوماً.';

  @override
  String get suppliers_fieldAmount => 'أدخل مبلغاً بمنزلتين عشريتين على الأكثر.';

  @override
  String get suppliers_active => 'نشط';

  @override
  String get suppliers_inactive => 'موقوف';

  @override
  String get suppliers_deactivate => 'إيقاف المورد';

  @override
  String get suppliers_deactivateTitle => 'إيقاف هذا المورد؟';

  @override
  String get suppliers_deactivateBody => 'يبقى السجل والفواتير، ولا يمكن إنشاء مستندات جديدة له.';

  @override
  String get suppliers_deactivated => 'تم إيقاف المورد.';

  @override
  String get suppliers_statement => 'كشف الحساب';

  @override
  String get suppliers_statementTitle => 'كشف حساب المورد';

  @override
  String get suppliers_statementEmpty => 'لا توجد حركات في هذه العملة.';

  @override
  String get suppliers_statementShareCsv => 'مشاركة CSV';

  @override
  String get suppliers_statementCsvCopied => 'تم نسخ ملف CSV.';

  @override
  String get suppliers_statementCsvFailed => 'تعذّر إنشاء ملف CSV.';

  @override
  String get suppliers_openingBalance => 'الرصيد الافتتاحي';

  @override
  String get suppliers_openingBalanceBody => 'المبلغ موقّع. الموجب هو ما علينا للمورد.';

  @override
  String get suppliers_openingBalanceSaved => 'تم تسجيل الرصيد الافتتاحي.';

  @override
  String get suppliers_openingBalanceExists =>
      'لهذا المورد حركات. أتسجيل الرصيد الافتتاحي رغم ذلك؟';

  @override
  String get suppliers_openingBalanceAlready => 'سُجّل رصيد افتتاحي لهذه العملة من قبل.';

  @override
  String get suppliers_amount => 'المبلغ';

  @override
  String get suppliers_date => 'التاريخ';

  @override
  String get suppliers_note => 'ملاحظة';

  @override
  String get suppliers_currency => 'العملة';

  @override
  String get suppliers_opening => 'الرصيد قبل الحركات';

  @override
  String get suppliers_closing => 'الرصيد بعد الحركات';

  @override
  String get suppliers_entries => 'الحركات';

  @override
  String get suppliers_entryOpeningBalance => 'رصيد افتتاحي';

  @override
  String get suppliers_entryInvoice => 'فاتورة شراء';

  @override
  String get suppliers_entryInvoiceCancel => 'إلغاء فاتورة شراء';

  @override
  String get suppliers_entryPayment => 'دفعة للمورد';

  @override
  String get suppliers_entryPaymentVoid => 'إلغاء دفعة';

  @override
  String get suppliers_entryAdjustment => 'تسوية';

  @override
  String get procurement_invoices => 'فواتير الشراء';

  @override
  String get purchase_title => 'فاتورة شراء';

  @override
  String get purchase_new => 'فاتورة شراء جديدة';

  @override
  String get purchase_edit => 'تعديل الفاتورة';

  @override
  String get purchase_empty => 'لا توجد فواتير شراء';

  @override
  String get purchase_emptyBody => 'ابدأ بفاتورة شراء لمورد نشط.';

  @override
  String get purchase_statusDraft => 'مسودة';

  @override
  String get purchase_statusConfirmed => 'مؤكدة';

  @override
  String get purchase_statusCancelled => 'ملغاة';

  @override
  String get purchase_inventoryNotRequired => 'المخزون غير مطلوب';

  @override
  String get purchase_inventoryPending => 'المخزون قيد التطبيق';

  @override
  String get purchase_inventoryApplied => 'طُبّق المخزون';

  @override
  String get purchase_inventoryFailed => 'فشل تطبيق المخزون';

  @override
  String get purchase_paymentUnpaid => 'غير مدفوعة';

  @override
  String get purchase_paymentPartial => 'مدفوعة جزئياً';

  @override
  String get purchase_paymentPaid => 'مدفوعة';

  @override
  String get purchase_supplier => 'المورد';

  @override
  String get purchase_supplierInvoiceNo => 'رقم فاتورة المورد';

  @override
  String get purchase_date => 'تاريخ الفاتورة';

  @override
  String get purchase_dueDate => 'تاريخ الاستحقاق';

  @override
  String get purchase_currency => 'العملة';

  @override
  String get purchase_fxRate => 'سعر الصرف';

  @override
  String get purchase_tax => 'الضريبة';

  @override
  String get purchase_note => 'ملاحظة';

  @override
  String get purchase_lines => 'الأسطر';

  @override
  String get purchase_addLine => 'إضافة سطر';

  @override
  String get purchase_removeLine => 'حذف السطر';

  @override
  String get purchase_item => 'الصنف';

  @override
  String get purchase_quantity => 'الكمية';

  @override
  String get purchase_unitCost => 'سعر الوحدة';

  @override
  String get purchase_lineTotal => 'إجمالي السطر';

  @override
  String get purchase_subtotal => 'المجموع الفرعي';

  @override
  String get purchase_total => 'الإجمالي';

  @override
  String get purchase_totalBase => 'الإجمالي بالعملة الأساسية';

  @override
  String get purchase_paid => 'المدفوع';

  @override
  String get purchase_save => 'حفظ المسودة';

  @override
  String get purchase_saved => 'تم حفظ المسودة.';

  @override
  String get purchase_confirm => 'تأكيد الفاتورة';

  @override
  String get purchase_confirmTitle => 'تأكيد هذه الفاتورة؟';

  @override
  String get purchase_confirmBody => 'تُسجَّل الفاتورة في دفتر المورد، ويُطبَّق المخزون بعدها.';

  @override
  String get purchase_confirmed => 'تم تأكيد الفاتورة.';

  @override
  String get purchase_cancel => 'إلغاء الفاتورة';

  @override
  String get purchase_cancelTitle => 'إلغاء هذه الفاتورة؟';

  @override
  String get purchase_cancelBody => 'تُعكس الفاتورة في دفتر المورد.';

  @override
  String get purchase_cancelled => 'تم إلغاء الفاتورة.';

  @override
  String get purchase_retry => 'إعادة تطبيق المخزون';

  @override
  String get purchase_retried => 'أُعيد إرسال تطبيق المخزون.';

  @override
  String get purchase_stockError => 'سبب فشل المخزون';

  @override
  String get purchase_needSupplier => 'اختر مورداً أولاً.';

  @override
  String get purchase_needLines => 'أضف سطراً واحداً على الأقل بكمية وسعر صحيحين.';

  @override
  String get purchase_fieldQuantity => 'أدخل كمية أكبر من صفر.';

  @override
  String get purchase_fieldCost => 'أدخل مبلغاً صحيحاً.';

  @override
  String get purchase_fieldFx => 'أدخل سعر صرف أكبر من صفر.';

  @override
  String get purchase_pickItem => 'ابحث عن صنف';

  @override
  String get purchase_noItems => 'لا توجد أصناف مطابقة.';

  @override
  String get procurement_payments => 'دفعات الموردين';

  @override
  String get supplierPayments_title => 'دفعة مورد';

  @override
  String get supplierPayments_new => 'دفعة جديدة';

  @override
  String get supplierPayments_empty => 'لا توجد دفعات';

  @override
  String get supplierPayments_emptyBody => 'سجّل أول دفعة لمورد.';

  @override
  String get supplierPayments_statusConfirmed => 'مؤكدة';

  @override
  String get supplierPayments_statusVoided => 'ملغاة';

  @override
  String get supplierPayments_methodCash => 'نقداً';

  @override
  String get supplierPayments_methodBankTransfer => 'حوالة بنكية';

  @override
  String get supplierPayments_methodOther => 'أخرى';

  @override
  String get supplierPayments_method => 'طريقة الدفع';

  @override
  String get supplierPayments_account => 'الحساب';

  @override
  String get supplierPayments_noAccount => 'لا يوجد حساب للدفع.';

  @override
  String get supplierPayments_tender => 'المبلغ المسلَّم';

  @override
  String get supplierPayments_settle => 'المبلغ المسدَّد';

  @override
  String get supplierPayments_reference => 'المرجع';

  @override
  String get supplierPayments_unallocated => 'غير مخصّص';

  @override
  String get supplierPayments_allocations => 'التخصيصات';

  @override
  String get supplierPayments_allocate => 'تخصيص لفواتير';

  @override
  String get supplierPayments_autoAllocate =>
      'يخصّص الخادم أقدم الفواتير أولاً، ويبقى الفائض رصيداً.';

  @override
  String get supplierPayments_save => 'تسجيل الدفعة';

  @override
  String get supplierPayments_saved => 'سُجّلت الدفعة.';

  @override
  String get supplierPayments_void => 'إلغاء الدفعة';

  @override
  String get supplierPayments_voidTitle => 'إلغاء هذه الدفعة؟';

  @override
  String get supplierPayments_voidBody => 'تُعكس الدفعة وتعود فواتيرها غير مسددة.';

  @override
  String get supplierPayments_voided => 'أُلغيت الدفعة.';

  @override
  String get supplierPayments_needAmount => 'أدخل مبلغاً أكبر من صفر.';

  @override
  String get supplierPayments_needAccount => 'اختر حساباً أولاً.';

  @override
  String get supplierPayments_needSupplier => 'اختر مورداً أولاً.';

  @override
  String get supplierPayments_date => 'تاريخ الدفعة';

  @override
  String get production_title => 'الإنتاج';

  @override
  String get production_equipment => 'المعدات';

  @override
  String get production_boms => 'الوصفات';

  @override
  String get production_runs => 'دورات الإنتاج';

  @override
  String get production_fuel => 'الوقود';

  @override
  String get production_reports => 'تقارير الإنتاج';

  @override
  String get production_pickItem => 'اختر صنفاً';

  @override
  String get production_noItems => 'لا يوجد صنف مطابق.';

  @override
  String get equipment_title => 'المعدات';

  @override
  String get equipment_searchHint => 'ابحث في المعدات';

  @override
  String get equipment_empty => 'لا توجد معدات بعد';

  @override
  String get equipment_emptyBody => 'أضف أول فرن أو آلة لتسميتها في دورات الإنتاج.';

  @override
  String get equipment_new => 'معدة جديدة';

  @override
  String get equipment_edit => 'تعديل المعدة';

  @override
  String get equipment_code => 'الرمز';

  @override
  String get equipment_name => 'الاسم';

  @override
  String get equipment_type => 'النوع';

  @override
  String get equipment_status => 'الحالة';

  @override
  String get equipment_defaultFuel => 'صنف الوقود الافتراضي';

  @override
  String get equipment_noFuel => 'لا يوجد صنف وقود';

  @override
  String get equipment_fuelSet => 'تم تعيين صنف الوقود';

  @override
  String get equipment_clearFuel => 'إزالة صنف الوقود';

  @override
  String get equipment_notes => 'ملاحظات';

  @override
  String get equipment_save => 'حفظ';

  @override
  String get equipment_created => 'أُضيفت المعدة.';

  @override
  String get equipment_updated => 'حُدّثت المعدة.';

  @override
  String get equipment_needCode => 'أدخل الرمز.';

  @override
  String get equipment_needName => 'أدخل الاسم.';

  @override
  String get equipment_fieldCode => 'استخدم 1 إلى 20 حرفاً أو رقماً أو نقطة أو شرطة أو شرطة سفلية.';

  @override
  String get equipment_showRetired => 'إظهار المتقاعدة';

  @override
  String get equipment_typeMachine => 'آلة';

  @override
  String get equipment_typeGenerator => 'مولّد';

  @override
  String get equipment_typeMold => 'قالب';

  @override
  String get equipment_typeVehicle => 'مركبة';

  @override
  String get equipment_typeOther => 'أخرى';

  @override
  String get equipment_statusActive => 'فعّالة';

  @override
  String get equipment_statusMaintenance => 'صيانة';

  @override
  String get equipment_statusRetired => 'متقاعدة';

  @override
  String get bom_title => 'الوصفة';

  @override
  String get bom_empty => 'لا توجد وصفات بعد';

  @override
  String get bom_emptyBody => 'تسرد الوصفة المواد التي يحتاجها صنف نهائي واحد.';

  @override
  String get bom_new => 'وصفة جديدة';

  @override
  String get bom_edit => 'تعديل الوصفة';

  @override
  String get bom_finishedItem => 'الصنف النهائي';

  @override
  String get bom_needItem => 'اختر الصنف النهائي.';

  @override
  String get bom_name => 'اسم الوصفة';

  @override
  String get bom_notes => 'ملاحظات';

  @override
  String get bom_components => 'المكوّنات';

  @override
  String get bom_addComponent => 'إضافة مكوّن';

  @override
  String get bom_quantityPerUnit => 'الكمية لكل وحدة';

  @override
  String get bom_wastePercent => 'الهدر %';

  @override
  String get bom_removeComponent => 'إزالة المكوّن';

  @override
  String get bom_save => 'حفظ';

  @override
  String get bom_created => 'أُنشئت الوصفة.';

  @override
  String get bom_updated => 'حُدّثت الوصفة.';

  @override
  String get bom_activated => 'الوصفة فعّالة.';

  @override
  String get bom_activate => 'تفعيل الوصفة';

  @override
  String get bom_activateTitle => 'تفعيل هذه الوصفة؟';

  @override
  String get bom_activateBody =>
      'تُؤرشف الوصفة الفعّالة لهذا الصنف. الدورات الجديدة تستخدم هذه الوصفة.';

  @override
  String get bom_needComponents => 'أضف مكوّناً واحداً على الأقل بكمية أكبر من صفر.';

  @override
  String get bom_duplicate => 'هذا المكوّن موجود في الوصفة.';

  @override
  String get bom_version => 'الإصدار';

  @override
  String get bom_activatedAt => 'تاريخ التفعيل';

  @override
  String get bom_cancel => 'إلغاء';

  @override
  String get bom_confirm => 'تفعيل';

  @override
  String get bom_statusDraft => 'مسودة';

  @override
  String get bom_statusActive => 'فعّالة';

  @override
  String get bom_statusArchived => 'مؤرشفة';

  @override
  String get run_title => 'دورة تشغيل';

  @override
  String get run_new => 'تخطيط دورة';

  @override
  String get run_empty => 'لا توجد دورات تشغيل';

  @override
  String get run_emptyBody => 'خطّط دورة لاستهلاك مكوّنات الوصفة.';

  @override
  String get run_needsResend => 'بحاجة إلى إعادة إرسال';

  @override
  String get run_statusPlanned => 'مخطّطة';

  @override
  String get run_statusInProgress => 'قيد التنفيذ';

  @override
  String get run_statusCompleted => 'مكتملة';

  @override
  String get run_statusCancelled => 'ملغاة';

  @override
  String get run_statusReversed => 'معكوسة';

  @override
  String get run_inventory => 'ترحيل المخزون';

  @override
  String get run_inventoryNotRequired => 'لا يتطلب مخزوناً';

  @override
  String get run_inventoryPending => 'جارٍ ترحيل المخزون';

  @override
  String get run_inventoryApplied => 'رُحّل المخزون';

  @override
  String get run_inventoryFailed => 'فشل ترحيل المخزون';

  @override
  String get run_inventoryFailedTitle => 'فشل ترحيل المخزون';

  @override
  String get run_bom => 'الوصفة';

  @override
  String get run_pickBom => 'اختر وصفة فعّالة';

  @override
  String get run_selectBom => 'اختر وصفة فعّالة';

  @override
  String get run_noBoms => 'لا توجد وصفة فعّالة بعد. فعّل وصفة أولاً.';

  @override
  String get run_goodQty => 'الكمية السليمة';

  @override
  String get run_rejectQty => 'الكمية المرفوضة';

  @override
  String get run_equipment => 'المعدّة';

  @override
  String get run_pickEquipment => 'اختر المعدّة';

  @override
  String get run_shift => 'الوردية';

  @override
  String get run_plannedDate => 'تاريخ التخطيط';

  @override
  String get run_businessDate => 'يوم العمل';

  @override
  String get run_note => 'ملاحظة';

  @override
  String get run_planSave => 'خطّط الدورة';

  @override
  String get run_needOutput => 'اختر وصفة وأدخل كمية أكبر من صفر.';

  @override
  String get run_planned => 'تم تخطيط الدورة.';

  @override
  String get run_outputs => 'الناتج';

  @override
  String get run_materials => 'المكوّنات';

  @override
  String get run_actual => 'الفعلي';

  @override
  String get run_variance => 'الفرق';

  @override
  String get run_costs => 'التكاليف';

  @override
  String get run_materialCost => 'تكلفة المواد';

  @override
  String get run_extraCost => 'تكلفة إضافية';

  @override
  String get run_totalCost => 'التكلفة الإجمالية';

  @override
  String get run_start => 'ابدأ';

  @override
  String get run_complete => 'أكمل';

  @override
  String get run_completeTitle => 'أكمل الدورة';

  @override
  String get run_completeBody => 'أدخل ما قمت بعدّه. يبدأ ترحيل المخزون عند التأكيد.';

  @override
  String get run_needActual => 'أدخل كمية صحيحة في كل سطر.';

  @override
  String get run_started => 'بدأت الدورة.';

  @override
  String get run_completed => 'اكتملت الدورة.';

  @override
  String get run_cancel => 'إلغاء الدورة';

  @override
  String get run_cancelBody => 'تتوقف الدورة. لا يمكن متابعة دورة بدأت.';

  @override
  String get run_cancelled => 'أُلغيت الدورة.';

  @override
  String get run_cancelReason => 'سبب الإلغاء';

  @override
  String get run_resend => 'أعد إرسال ترحيل المخزون';

  @override
  String get run_resendTitle => 'إعادة إرسال ترحيل المخزون؟';

  @override
  String get run_resendBody => 'يرحّل الخادم آثار المخزون للدورة مرة أخرى بنفس السجل.';

  @override
  String get run_resent => 'أُعيد إرسال ترحيل المخزون.';

  @override
  String get run_reverse => 'عكس الدورة';

  @override
  String get run_reverseTitle => 'عكس هذه الدورة؟';

  @override
  String get run_reverseBody => 'تُلغى حركة المخزون وتُغلق الدورة. لا يمكن التراجع عن ذلك.';

  @override
  String get run_reversed => 'عُكست الدورة.';

  @override
  String get run_continue => 'متابعة';

  @override
  String get run_startedAt => 'بدأت';

  @override
  String get run_completedAt => 'اكتملت';

  @override
  String get fuel_title => 'الوقود';

  @override
  String get fuel_new => 'تسجيل وقود';

  @override
  String get fuel_empty => 'لا توجد سجلات وقود';

  @override
  String get fuel_emptyBody => 'سجّل الديزل أو البنزين على المعدّة لتبقى تكلفتها دقيقة.';

  @override
  String get fuel_equipment => 'المعدّة';

  @override
  String get fuel_item => 'صنف الوقود';

  @override
  String get fuel_quantity => 'الكمية';

  @override
  String get fuel_date => 'يوم العمل';

  @override
  String get fuel_hours => 'ساعات التشغيل';

  @override
  String get fuel_note => 'ملاحظة';

  @override
  String get fuel_save => 'سجّل';

  @override
  String get fuel_recorded => 'حُفظ سجل الوقود.';

  @override
  String get fuel_void => 'إبطال السجل';

  @override
  String get fuel_voidBody => 'يُبطل السجل ويُلغى أثره على المخزون. اذكر السبب.';

  @override
  String get fuel_voided => 'أُبطل سجل الوقود.';

  @override
  String get fuel_voidReason => 'سبب الإبطال';

  @override
  String get fuel_reasonHint => 'لماذا يُبطل هذا السجل؟';

  @override
  String get fuel_unitCost => 'تكلفة الوحدة';

  @override
  String get fuel_statusConfirmed => 'مؤكد';

  @override
  String get fuel_statusVoided => 'مبطل';

  @override
  String get fuel_needEquipment => 'اختر المعدّة وصنف الوقود.';

  @override
  String get fuel_needQuantity => 'أدخل كمية صحيحة.';

  @override
  String get reports_title => 'تقارير الإنتاج';

  @override
  String get reports_waste => 'الهدر';

  @override
  String get reports_output => 'الناتج';

  @override
  String get reports_fuel => 'الوقود';

  @override
  String get reports_thisWeek => 'هذا الأسبوع';

  @override
  String get reports_thisMonth => 'هذا الشهر';

  @override
  String get reports_lastMonth => 'الشهر الماضي';

  @override
  String get reports_chooseRange => 'اختر نطاقاً زمنياً';

  @override
  String get reports_planned => 'المخطّط';

  @override
  String get reports_actual => 'الفعلي';

  @override
  String get reports_wasteQty => 'الهدر';

  @override
  String get reports_wastePercent => 'الهدر %';

  @override
  String get reports_good => 'سليم';

  @override
  String get reports_reject => 'مرفوض';

  @override
  String get reports_runs => 'الدورات';

  @override
  String get reports_cost => 'التكلفة';

  @override
  String get reports_quantity => 'الكمية';

  @override
  String get reports_logs => 'السجلات';

  @override
  String get reports_equipment => 'المعدّة';

  @override
  String get reports_material => 'المادة';

  @override
  String get reports_item => 'الصنف';

  @override
  String get reports_run => 'الدورة';

  @override
  String get reports_rows => 'الأسطر';

  @override
  String get reports_share => 'مشاركة CSV';

  @override
  String get reports_chartWaste => 'الهدر حسب المادة: المخطّط والفعلي';

  @override
  String get reports_chartOutput => 'الناتج حسب الصنف: سليم ومرفوض';

  @override
  String get reports_chartFuel => 'الوقود حسب المعدّة';

  @override
  String get reports_emptyBody => 'لا توجد أسطر في هذه الفترة.';

  @override
  String get hr_title => 'الموارد البشرية';

  @override
  String get hr_workers => 'العاملون';

  @override
  String get hr_attendance => 'الحضور';

  @override
  String get hr_adjustments => 'تسويات الأجور';

  @override
  String get hr_payroll => 'الرواتب';

  @override
  String get workers_searchHint => 'ابحث عن عامل';

  @override
  String get workers_empty => 'لا يوجد عاملون بعد';

  @override
  String get workers_emptyBody => 'أضف أول عامل لبدء الحضور اليومي.';

  @override
  String get workers_new => 'عامل جديد';

  @override
  String get workers_edit => 'تعديل العامل';

  @override
  String get workers_detail => 'العامل';

  @override
  String get workers_save => 'حفظ العامل';

  @override
  String get workers_created => 'أُضيف العامل.';

  @override
  String get workers_updated => 'حُفظ العامل.';

  @override
  String get workers_code => 'الرمز';

  @override
  String get workers_fullName => 'الاسم الكامل';

  @override
  String get workers_phone => 'الهاتف';

  @override
  String get workers_jobTitle => 'المسمى الوظيفي';

  @override
  String get workers_hireDate => 'تاريخ التعيين';

  @override
  String get workers_terminationDate => 'تاريخ إنهاء الخدمة';

  @override
  String get workers_status => 'الحالة';

  @override
  String get workers_payType => 'نوع الأجر';

  @override
  String get workers_payTypeDaily => 'يومي';

  @override
  String get workers_payTypeMonthly => 'شهري';

  @override
  String get workers_payCurrency => 'عملة الأجر';

  @override
  String get workers_notes => 'ملاحظات';

  @override
  String get workers_statusActive => 'نشط';

  @override
  String get workers_statusInactive => 'غير نشط';

  @override
  String get workers_statusTerminated => 'منتهي الخدمة';

  @override
  String get workers_rates => 'سجل الأجور';

  @override
  String get workers_ratesEmpty => 'لا يوجد أجر مسجّل';

  @override
  String get workers_ratesEmptyBody => 'أضف أول أجر حتى تستطيع الرواتب دفع هذا العامل.';

  @override
  String get workers_addRate => 'إضافة أجر';

  @override
  String get workers_rate => 'الأجر';

  @override
  String get workers_rateCurrency => 'العملة';

  @override
  String get workers_effectiveFrom => 'من';

  @override
  String get workers_effectiveTo => 'إلى';

  @override
  String get workers_rateOpenEnded => 'ساري حتى الآن';

  @override
  String get workers_rateSaved => 'أُضيف الأجر.';

  @override
  String get workers_rateOverlap => 'هذه الفترة تتداخل مع فترة أجر موجودة.';

  @override
  String get workers_rateInvalidPeriod => 'يجب ألا يسبق تاريخ النهاية تاريخ البداية.';

  @override
  String get workers_fieldRequired => 'هذا الحقل مطلوب.';

  @override
  String get workers_fieldCode => 'استخدم 1 إلى 20 حرفاً أو رقماً أو نقطة أو شرطة أو شرطة سفلية.';

  @override
  String get workers_fieldName => 'أدخل اسم العامل.';

  @override
  String get workers_fieldJobTitle => 'أدخل مسمى وظيفي لا يتجاوز 80 حرفاً.';

  @override
  String get workers_fieldPhone => 'أدخل رقم هاتف لا يتجاوز 20 خانة.';

  @override
  String get workers_fieldDate => 'أدخل تاريخاً صحيحاً.';

  @override
  String get workers_pickDate => 'اختر التاريخ';

  @override
  String get workers_clearDate => 'مسح التاريخ';

  @override
  String get workers_rateInvalid => 'أدخل مبلغاً أكبر من صفر وبمنزلتين عشريتين كحد أقصى.';

  @override
  String get workers_noDate => 'بلا تاريخ';

  @override
  String get attendance_title => 'الحضور';

  @override
  String get attendance_previousDay => 'اليوم السابق';

  @override
  String get attendance_nextDay => 'اليوم التالي';

  @override
  String get attendance_pickDate => 'اختر يوماً';

  @override
  String get attendance_present => 'حاضر';

  @override
  String get attendance_absent => 'غائب';

  @override
  String get attendance_halfDay => 'نصف يوم';

  @override
  String get attendance_paidLeave => 'إجازة مدفوعة';

  @override
  String get attendance_unpaidLeave => 'إجازة غير مدفوعة';

  @override
  String get attendance_holiday => 'عطلة';

  @override
  String get attendance_summaryPresent => 'حاضر';

  @override
  String get attendance_summaryAbsent => 'غائب';

  @override
  String get attendance_summaryOther => 'أخرى';

  @override
  String get attendance_summaryUnmarked => 'غير محدد';

  @override
  String get attendance_recorded => 'مسجّل';

  @override
  String get attendance_saveOne => 'حفظ هذا العامل';

  @override
  String get attendance_details => 'الوقت الإضافي والملاحظة';

  @override
  String get attendance_correct => 'تصحيح السجل';

  @override
  String get attendance_overtime => 'ساعات العمل الإضافي';

  @override
  String get attendance_overtimeInvalid => 'أدخل ساعات حتى 999 وبمنزلتين عشريتين كحد أقصى.';

  @override
  String get attendance_note => 'ملاحظة';

  @override
  String get attendance_submit => 'حفظ اليوم';

  @override
  String get attendance_confirmTitle => 'حفظ سجل الحضور؟';

  @override
  String attendance_confirmBody(int count) {
    return 'ستُحفظ $count سجلات.';
  }

  @override
  String attendance_saved(int count) {
    return 'حُفظت $count سجلات.';
  }

  @override
  String get attendance_savedOne => 'حُفظ السجل.';

  @override
  String get attendance_empty => 'لا يوجد عاملون نشطون';

  @override
  String get attendance_emptyBody => 'أضف عاملاً نشطاً أو أعد تفعيله قبل الحضور.';

  @override
  String get attendance_needStatus => 'حدّد حالة عامل واحد على الأقل أولاً.';

  @override
  String get attendance_duplicate => 'يوجد سجل لهذا العامل في هذا اليوم بالفعل.';

  @override
  String get attendance_correctBody => 'يرفض الخادم تسجيل سجل ثانٍ للعامل نفسه في اليوم نفسه.';

  @override
  String get attendance_draftRestored => 'استُرجع مسودة غير مكتملة لهذا اليوم.';

  @override
  String attendance_overtimeShort(String hours) {
    return 'إضافي $hours س';
  }

  @override
  String get attendance_readOnly => 'يمكنك عرض الحضور دون تسجيله.';

  @override
  String get attendance_sheetTitle => 'التفاصيل';

  @override
  String get attendance_worker => 'العامل';

  @override
  String get attendance_status => 'الحالة';

  @override
  String get adjustments_title => 'تسويات الأجور';

  @override
  String get adjustments_empty => 'لا توجد تسويات بعد';

  @override
  String get adjustments_emptyBody => 'سجّل سلفة أو خصماً أو مكافأة.';

  @override
  String get adjustments_new => 'تسوية جديدة';

  @override
  String get adjustments_kind => 'النوع';

  @override
  String get adjustments_kindAdvance => 'سلفة';

  @override
  String get adjustments_kindDeduction => 'خصم';

  @override
  String get adjustments_kindBonus => 'مكافأة';

  @override
  String get adjustments_kindOvertimePay => 'أجر إضافي';

  @override
  String get adjustments_statusActive => 'نشطة';

  @override
  String get adjustments_statusApplied => 'مطبّقة';

  @override
  String get adjustments_statusVoided => 'ملغاة';

  @override
  String get adjustments_amount => 'المبلغ';

  @override
  String get adjustments_currency => 'العملة';

  @override
  String get adjustments_fxRate => 'سعر الصرف';

  @override
  String get adjustments_fxRateHint => 'وحدات العملة الأساسية لكل وحدة من العملة المختارة.';

  @override
  String get adjustments_businessDate => 'التاريخ';

  @override
  String get adjustments_method => 'طريقة الدفع';

  @override
  String get adjustments_methodCash => 'نقداً';

  @override
  String get adjustments_methodBankTransfer => 'حوالة بنكية';

  @override
  String get adjustments_methodOther => 'أخرى';

  @override
  String get adjustments_account => 'الحساب';

  @override
  String get adjustments_noAccount => 'بلا حساب';

  @override
  String get adjustments_noAccounts => 'لا يوجد حساب متاح.';

  @override
  String get adjustments_reason => 'السبب';

  @override
  String get adjustments_advanceOnly => 'طريقة الدفع والحساب للسلف فقط.';

  @override
  String get adjustments_save => 'تسجيل التسوية';

  @override
  String get adjustments_saved => 'سُجّلت التسوية.';

  @override
  String get adjustments_void => 'إلغاء التسوية';

  @override
  String get adjustments_voidTitle => 'إلغاء هذه التسوية؟';

  @override
  String get adjustments_voidBody => 'تُعكس التسوية ولن تُطبّق على الرواتب.';

  @override
  String get adjustments_voided => 'أُلغيت التسوية.';

  @override
  String get adjustments_voidReason => 'سبب الإلغاء';

  @override
  String get adjustments_worker => 'العامل';

  @override
  String get adjustments_allWorkers => 'كل العاملين';

  @override
  String get adjustments_anyDate => 'أي تاريخ';

  @override
  String get adjustments_period => 'الفترة';

  @override
  String get adjustments_from => 'من';

  @override
  String get adjustments_to => 'إلى';

  @override
  String get adjustments_clearFilters => 'مسح المرشحات';

  @override
  String get adjustments_needWorker => 'اختر عاملاً أولاً.';

  @override
  String get adjustments_needAmount => 'أدخل مبلغاً أكبر من صفر.';

  @override
  String get adjustments_needFx => 'أدخل سعر صرف أكبر من صفر.';

  @override
  String get adjustments_appliedHint => 'طُبّقت في الرواتب ولا يمكن إلغاؤها.';

  @override
  String get adjustments_voidedHint => 'هذه التسوية ملغاة.';

  @override
  String get adjustments_fxInvalid => 'أدخل سعر صرف بست منازل عشرية كحد أقصى.';

  @override
  String get adjustments_pickWorker => 'اختر عاملاً';

  @override
  String get adjustments_reasonTooLong => 'السبب طويل جداً.';

  @override
  String get adjustments_detail => 'التسوية';

  @override
  String get adjustments_searchWorker => 'ابحث عن عامل';

  @override
  String get adjustments_noWorker => 'لا يوجد عامل مطابق.';

  @override
  String get payroll_title => 'الرواتب';

  @override
  String get payroll_empty => 'لا توجد فترات رواتب بعد';

  @override
  String get payroll_emptyBody => 'افتح فترة لحساب الأجور.';

  @override
  String get payroll_new => 'فترة جديدة';

  @override
  String get payroll_create => 'فتح الفترة';

  @override
  String get payroll_created => 'فُتحت الفترة.';

  @override
  String get payroll_name => 'الاسم';

  @override
  String get payroll_startDate => 'تاريخ البداية';

  @override
  String get payroll_endDate => 'تاريخ النهاية';

  @override
  String get payroll_statusDraft => 'مسودة';

  @override
  String get payroll_statusCalculated => 'محسوبة';

  @override
  String get payroll_statusApproved => 'معتمدة';

  @override
  String get payroll_statusPaid => 'مدفوعة';

  @override
  String get payroll_statusCancelled => 'ملغاة';

  @override
  String get payroll_allStatuses => 'الكل';

  @override
  String get payroll_calculate => 'حساب';

  @override
  String get payroll_calculateTitle => 'حساب هذه الفترة؟';

  @override
  String get payroll_calculateBody =>
      'تُبنى لقطة البنود مرة واحدة من العاملين النشطين وأجورهم وسجلات الحضور.';

  @override
  String get payroll_calculated => 'حُسبت الفترة.';

  @override
  String get payroll_fxTitle => 'أسعار الصرف';

  @override
  String get payroll_fxBody => 'أدخل سعر العملة الأساسية لكل عملة يُدفع بها عامل.';

  @override
  String payroll_fxRate(String currency) {
    return 'سعر $currency';
  }

  @override
  String get payroll_fxRateInvalid => 'أدخل سعراً أكبر من صفر بست منازل عشرية كحد أقصى.';

  @override
  String payroll_fxBaseNote(String currency) {
    return 'العملة الأساسية: $currency (السعر 1).';
  }

  @override
  String get payroll_noFx => 'كل العاملين النشطين يُدفعون بالعملة الأساسية.';

  @override
  String get payroll_approve => 'اعتماد';

  @override
  String get payroll_approveTitle => 'اعتماد هذه الفترة؟';

  @override
  String get payroll_approveBody =>
      'يعتمد الاعتماد بنود الفترة المحسوبة ولا يمكن إعادة حسابها بعده.';

  @override
  String get payroll_approved => 'اعتمدت الفترة.';

  @override
  String get payroll_cancel => 'إلغاء الفترة';

  @override
  String get payroll_cancelTitle => 'إلغاء هذه الفترة؟';

  @override
  String get payroll_cancelBody => 'تُغلق الفترة ولا يمكن دفعها.';

  @override
  String get payroll_cancelled => 'أُلغيت الفترة.';

  @override
  String get payroll_confirm => 'تأكيد';

  @override
  String get payroll_cancelReason => 'سبب الإلغاء';

  @override
  String get payroll_items => 'البنود';

  @override
  String get payroll_itemsEmpty => 'لا توجد بنود بعد';

  @override
  String get payroll_itemsEmptyBody => 'احسب الفترة لبناء البنود.';

  @override
  String get payroll_worker => 'العامل';

  @override
  String get payroll_payType => 'نوع الأجر';

  @override
  String get payroll_rate => 'الأجر';

  @override
  String get payroll_fxUsed => 'سعر الصرف المستخدم';

  @override
  String get payroll_daysWorked => 'أيام العمل';

  @override
  String get payroll_gross => 'الإجمالي';

  @override
  String get payroll_overtime => 'الإضافي';

  @override
  String get payroll_bonus => 'المكافأة';

  @override
  String get payroll_deduction => 'الخصم';

  @override
  String get payroll_advance => 'السلفة المستردة';

  @override
  String get payroll_net => 'الصافي';

  @override
  String get payroll_netBase => 'الصافي بالعملة الأساسية';

  @override
  String get payroll_totals => 'الإجماليات';

  @override
  String get payroll_totalNetBase => 'إجمالي الصافي بالعملة الأساسية';

  @override
  String payroll_totalCurrency(String currency) {
    return 'إجمالي الصافي ($currency)';
  }

  @override
  String get payroll_itemPending => 'قيد الانتظار';

  @override
  String get payroll_itemPaid => 'مدفوع';

  @override
  String get payroll_needName => 'أدخل اسم الفترة.';

  @override
  String get payroll_invalidRange => 'يجب ألا يسبق تاريخ النهاية تاريخ البداية.';

  @override
  String get payroll_period => 'الفترة';

  @override
  String get payroll_version => 'الإصدار';

  @override
  String get payroll_confirmedAt => 'وقت الاعتماد';

  @override
  String get payroll_paidAt => 'وقت الدفع';

  @override
  String get payroll_waitingApproval => 'بانتظار الاعتماد';

  @override
  String get finance_accountsTitle => 'الحسابات';

  @override
  String get finance_accountsEmpty => 'لا توجد حسابات بعد';

  @override
  String get finance_accountsEmptyBody => 'افتح أول صندوق نقدي أو حساب مصرفي.';

  @override
  String get finance_newAccount => 'حساب جديد';

  @override
  String get finance_createTitle => 'فتح حساب';

  @override
  String get finance_balancesTitle => 'الأرصدة حسب العملة';

  @override
  String finance_totalCurrency(String currency) {
    return 'الإجمالي ($currency)';
  }

  @override
  String get finance_accountType => 'نوع الحساب';

  @override
  String get finance_typeCash => 'صندوق نقدي';

  @override
  String get finance_typeBank => 'حساب مصرفي';

  @override
  String get finance_balance => 'الرصيد';

  @override
  String get finance_code => 'الرمز';

  @override
  String get finance_name => 'الاسم';

  @override
  String get finance_currency => 'العملة';

  @override
  String get finance_openingBalance => 'الرصيد الافتتاحي';

  @override
  String get finance_openingDate => 'تاريخ الافتتاح';

  @override
  String get finance_isDefault => 'الحساب الافتراضي';

  @override
  String get finance_isDefaultHint => 'استخدم هذا الحساب كافتراضي لعملته.';

  @override
  String get finance_default => 'افتراضي';

  @override
  String get finance_inactive => 'غير مفعّل';

  @override
  String get finance_save => 'حفظ الحساب';

  @override
  String get finance_created => 'تم فتح الحساب.';

  @override
  String get finance_fieldRequired => 'هذا الحقل مطلوب.';

  @override
  String get finance_fieldCode =>
      'استخدم من 1 إلى 20 حرفًا أو رقمًا أو نقطة أو شرطة أو شرطة سفلية.';

  @override
  String get finance_fieldName => 'استخدم 80 حرفًا كحد أقصى.';

  @override
  String get finance_fieldAmount => 'أدخل مبلغًا بمنزلتين عشريتين كحد أقصى.';

  @override
  String get finance_expensesTitle => 'المصروفات';

  @override
  String get finance_expensesEmpty => 'لا توجد مصروفات بعد';

  @override
  String get finance_expensesEmptyBody => 'سجّل أول مصروف ليظهر هنا.';

  @override
  String get finance_newExpense => 'مصروف جديد';

  @override
  String get finance_expenseCreateTitle => 'تسجيل مصروف';

  @override
  String get finance_expenseDetailTitle => 'تفاصيل المصروف';

  @override
  String get finance_expenseCategory => 'الفئة';

  @override
  String get finance_expenseChooseCategory => 'اختر الفئة';

  @override
  String get finance_expenseNoCategories => 'لا توجد فئات مصروفات متاحة.';

  @override
  String get finance_expenseAccount => 'الحساب';

  @override
  String get finance_expenseChooseAccount => 'اختر الحساب';

  @override
  String get finance_expenseNoAccounts => 'لا يوجد حساب مفعّل بهذه العملة.';

  @override
  String get finance_expenseAmount => 'المبلغ';

  @override
  String get finance_expenseDate => 'تاريخ المصروف';

  @override
  String get finance_expenseNote => 'الملاحظة';

  @override
  String get finance_expenseSave => 'حفظ المصروف';

  @override
  String get finance_expenseCreated => 'تم تسجيل المصروف.';

  @override
  String get finance_expenseNoteTooLong => 'استخدم 2000 حرف كحد أقصى.';

  @override
  String get finance_expenseAllCategories => 'كل الفئات';

  @override
  String get finance_expenseAllAccounts => 'كل الحسابات';

  @override
  String get finance_expenseAllStatuses => 'كل الحالات';

  @override
  String get finance_expenseAnyDate => 'أي تاريخ';

  @override
  String get finance_expenseClearFilters => 'مسح الفلاتر';

  @override
  String get finance_expensePayee => 'المستفيد';

  @override
  String get finance_expenseReference => 'المرجع';

  @override
  String get finance_expenseEquipment => 'المعدة';

  @override
  String get finance_expenseAmountBase => 'المبلغ بالعملة الأساسية';

  @override
  String get finance_expenseFxRate => 'سعر الصرف';

  @override
  String get finance_expenseVoidedAt => 'وقت الإلغاء';

  @override
  String get finance_statusConfirmed => 'مؤكد';

  @override
  String get finance_statusVoided => 'ملغى';

  @override
  String get finance_transfersTitle => 'التحويلات';

  @override
  String get finance_transfersEmpty => 'لا توجد تحويلات بعد';

  @override
  String get finance_transfersEmptyBody => 'سجّل أول تحويل ليظهر هنا.';

  @override
  String get finance_newTransfer => 'تحويل جديد';

  @override
  String get finance_transferCreateTitle => 'تسجيل تحويل';

  @override
  String get finance_transferDetailTitle => 'تفاصيل التحويل';

  @override
  String get finance_transferFromAccount => 'من الحساب';

  @override
  String get finance_transferToAccount => 'إلى الحساب';

  @override
  String get finance_transferChooseAccount => 'اختر الحساب';

  @override
  String get finance_transferNoAccounts => 'لا يوجد حساب مفعّل متاح.';

  @override
  String get finance_transferAmount => 'المبلغ';

  @override
  String get finance_transferFromAmount => 'المبلغ المُرسل';

  @override
  String get finance_transferToAmount => 'المبلغ المستلم';

  @override
  String get finance_transferRate => 'سعر الصرف';

  @override
  String get finance_transferRateRequired => 'أدخل سعر الصرف لهذا التحويل.';

  @override
  String get finance_transferRateInvalid => 'أدخل سعر صرف موجبًا بست منازل عشرية كحد أقصى.';

  @override
  String finance_transferOfficialRate(String rate) {
    return 'السعر الرسمي: $rate';
  }

  @override
  String get finance_transferNoOfficialRate => 'لا يوجد سعر رسمي متاح؛ أدخله.';

  @override
  String finance_transferRateValue(String foreign, String rate, String base) {
    return '1 $foreign = $rate $base';
  }

  @override
  String get finance_transferImpliedRate => 'السعر الضمني';

  @override
  String finance_transferImpliedRateValue(String from, String rate, String to) {
    return '1 $from = $rate $to';
  }

  @override
  String get finance_transferNote => 'الملاحظة';

  @override
  String get finance_transferNoteTooLong => 'استخدم 2000 حرف كحد أقصى.';

  @override
  String get finance_transferDate => 'تاريخ التحويل';

  @override
  String get finance_transferSave => 'تسجيل التحويل';

  @override
  String get finance_transferCreated => 'تم تسجيل التحويل.';

  @override
  String get finance_transferConfirmTitle => 'تسجيل هذا التحويل؟';

  @override
  String get finance_transferConfirm => 'تأكيد';

  @override
  String get finance_transferSameAccount => 'حساب المصدر والوجهة نفسه';

  @override
  String get finance_transferUnsupportedCurrency =>
      'يجب أن يكون أحد طرفي التحويل بالعملة الأساسية.';

  @override
  String get finance_transferAllAccounts => 'كل الحسابات';

  @override
  String get finance_transferAllStatuses => 'كل الحالات';

  @override
  String get finance_transferAnyDate => 'أي تاريخ';

  @override
  String get finance_transferClearFilters => 'مسح الفلاتر';

  @override
  String get finance_transferVoidedAt => 'وقت الإلغاء';

  @override
  String get finance_ratesTitle => 'أسعار الصرف';

  @override
  String get finance_newRate => 'سعر جديد';

  @override
  String get finance_rateCreateTitle => 'تسجيل سعر الصرف';

  @override
  String get finance_currentRatesTitle => 'الأسعار الحالية';

  @override
  String get finance_rateHistoryTitle => 'سجل الأسعار';

  @override
  String get finance_baseCurrency => 'العملة الأساسية';

  @override
  String finance_rateValue(String currency, String rate, String base) {
    return '1 $currency = $rate $base';
  }

  @override
  String get finance_rateMissing => 'لا يوجد سعر مسجل';

  @override
  String finance_rateEffectiveAt(String at) {
    return 'ساري من $at';
  }

  @override
  String get finance_rateScheduled => 'مجدول';

  @override
  String get finance_rateHistoryEmpty => 'لا توجد أسعار مسجلة بعد.';

  @override
  String get finance_rateLoadMore => 'تحميل المزيد';

  @override
  String get finance_rateLoadMoreError => 'تعذّر تحميل المزيد من الأسعار.';

  @override
  String get finance_rateCurrency => 'العملة';

  @override
  String get finance_rateLabel => 'السعر';

  @override
  String finance_rateCurrentHint(String rate) {
    return 'السعر الرسمي الحالي: $rate';
  }

  @override
  String get finance_rateNoCurrentHint => 'لا يوجد سعر رسمي حالي؛ أدخل سعراً.';

  @override
  String get finance_rateRequired => 'أدخل السعر.';

  @override
  String get finance_rateInvalid => 'أدخل سعراً موجباً بست منازل عشرية كحد أقصى.';

  @override
  String get finance_rateEffectiveDate => 'تاريخ السريان';

  @override
  String get finance_rateConfirmTitle => 'تسجيل سعر الصرف هذا؟';

  @override
  String get finance_rateConfirmBody => 'سيُستخدم هذا السعر للمستندات الجديدة من تاريخ سريانه.';

  @override
  String get finance_rateConfirm => 'تأكيد';

  @override
  String get finance_rateSave => 'تسجيل السعر';

  @override
  String get finance_rateCreated => 'تم تسجيل سعر الصرف.';

  @override
  String get finance_rateNoCurrencies => 'لا توجد عملات غير أساسية مهيأة.';

  @override
  String get payroll_pay => 'دفع';

  @override
  String get payroll_payTitle => 'دفع هذا البند؟';

  @override
  String get payroll_payBody => 'سيُسجّل الدفع ولا يمكن التراجع عنه هنا.';

  @override
  String get payroll_payMethod => 'طريقة الدفع';

  @override
  String get payroll_payAccount => 'الحساب';

  @override
  String get payroll_payNoAccount => 'بلا حساب';

  @override
  String get payroll_payReference => 'المرجع';

  @override
  String get payroll_payDate => 'تاريخ الدفع';

  @override
  String get payroll_payNote => 'ملاحظة';

  @override
  String get payroll_payConfirm => 'تأكيد الدفع';

  @override
  String get payroll_paidItem => 'تم تسجيل الدفع.';

  @override
  String get payroll_receiptTitle => 'إيصال دفع الأجر';

  @override
  String get payroll_receiptOpen => 'الإيصال';

  @override
  String get payroll_receiptShare => 'مشاركة الإيصال';

  @override
  String get payroll_receiptPeriod => 'فترة الرواتب';

  @override
  String get payroll_receiptMethod => 'طريقة الدفع';

  @override
  String get payroll_receiptAccount => 'الحساب';

  @override
  String get payroll_receiptReference => 'المرجع';

  @override
  String get payroll_receiptDate => 'تاريخ الدفع';

  @override
  String get payroll_receiptNet => 'صافي الأجر';

  @override
  String get payroll_receiptNetBase => 'صافي الأجر بالعملة الأساسية';

  @override
  String get payroll_receiptNote => 'ملاحظة';

  @override
  String get finance_reportsTitle => 'التقارير المالية';

  @override
  String get finance_reportProfitLoss => 'الأرباح والخسائر';

  @override
  String get finance_reportCashFlow => 'التدفق النقدي';

  @override
  String get finance_reportExpenses => 'المصروفات حسب الفئة';

  @override
  String get finance_reportTankCost => 'تكلفة الخزان';

  @override
  String get finance_reportThisMonth => 'هذا الشهر';

  @override
  String get finance_reportLastMonth => 'الشهر الماضي';

  @override
  String get finance_reportThisYear => 'هذه السنة';

  @override
  String get finance_reportChooseRange => 'اختر نطاقاً زمنياً';

  @override
  String get finance_reportPeriod => 'الفترة';

  @override
  String finance_reportPeriodRange(String from, String to) {
    return 'من $from إلى $to';
  }

  @override
  String get finance_reportCurrency => 'العملة';

  @override
  String get finance_reportCurrencyAll => 'كل العملات';

  @override
  String finance_reportAsOf(String at) {
    return 'حتى $at';
  }

  @override
  String finance_reportBaseOnly(String currency) {
    return 'هذا التقرير متاح بالعملة الأساسية ($currency) فقط؛ تُعرض المبالغ بعملة $currency.';
  }

  @override
  String get finance_reportNoRows => 'لا توجد أسطر في هذه الفترة.';

  @override
  String get finance_reportShareCsv => 'مشاركة CSV';

  @override
  String get finance_reportSharePdf => 'مشاركة PDF';

  @override
  String get finance_reportShared => 'تمت مشاركة التقرير.';

  @override
  String get finance_reportShareFailed => 'تعذّرت مشاركة التقرير.';

  @override
  String get finance_reportCsvMetric => 'البند';

  @override
  String get finance_reportCsvAmount => 'المبلغ';

  @override
  String get finance_plRevenue => 'الإيرادات';

  @override
  String get finance_plReturns => 'المرتجعات';

  @override
  String get finance_plCostOfGoods => 'تكلفة البضاعة المباعة';

  @override
  String get finance_plGrossProfit => 'إجمالي الربح';

  @override
  String get finance_plExpenses => 'المصروفات';

  @override
  String get finance_plWages => 'الأجور';

  @override
  String get finance_plNetProfit => 'صافي الربح';

  @override
  String get finance_cashOpening => 'الرصيد الافتتاحي';

  @override
  String get finance_cashInflow => 'الداخل';

  @override
  String get finance_cashOutflow => 'الخارج';

  @override
  String get finance_cashNet => 'الصافي';

  @override
  String get finance_cashNetBase => 'الصافي بالعملة الأساسية';

  @override
  String get finance_cashClosing => 'الرصيد الختامي';

  @override
  String get finance_cashNetBaseTotal => 'إجمالي الصافي بالعملة الأساسية';

  @override
  String get finance_cashByCurrency => 'حسب العملة';

  @override
  String get finance_cashAccounts => 'الحسابات';

  @override
  String get finance_expenseReportTotal => 'إجمالي المصروفات';

  @override
  String get finance_tankGoodUnits => 'الوحدات السليمة';

  @override
  String get finance_tankMaterials => 'تكلفة المواد';

  @override
  String get finance_tankFuel => 'تكلفة الوقود';

  @override
  String get finance_tankWages => 'تكلفة الأجور';

  @override
  String get finance_tankTotal => 'التكلفة الإجمالية';

  @override
  String get finance_tankTotals => 'إجماليات التكلفة';

  @override
  String get finance_tankUnitCost => 'تكلفة الوحدة';

  @override
  String get finance_tankItem => 'الصنف المنتَج';

  @override
  String get finance_chartProfitLoss => 'الأرباح والخسائر';

  @override
  String get finance_chartCashFlow => 'التدفق النقدي حسب الحساب';

  @override
  String get finance_chartExpenses => 'المصروفات حسب الفئة';

  @override
  String get finance_chartTankCost => 'تكلفة الخزان حسب الصنف';

  @override
  String get admin_title => 'المستخدمون';

  @override
  String get admin_newUser => 'مستخدم جديد';

  @override
  String get admin_emptyTitle => 'لا يوجد مستخدمون';

  @override
  String get admin_emptyBody => 'لا يوجد مستخدم يطابق هذه المرشحات.';

  @override
  String get admin_filterPending => 'قيد الانتظار';

  @override
  String get admin_filterActive => 'نشط';

  @override
  String get admin_filterSuspended => 'موقوف';

  @override
  String get admin_filterAdmin => 'المديرون';

  @override
  String get admin_filterStaff => 'الموظفون';

  @override
  String get admin_filterCustomer => 'العملاء';

  @override
  String admin_lastLogin(String at) {
    return 'آخر دخول: $at';
  }

  @override
  String get admin_editPermissions => 'الصلاحيات';

  @override
  String get admin_ownAccount => 'هذا حسابك';

  @override
  String get admin_statusPending => 'قيد الانتظار';

  @override
  String get admin_statusActive => 'نشط';

  @override
  String get admin_statusSuspended => 'موقوف';

  @override
  String get admin_suspend => 'إيقاف';

  @override
  String get admin_activate => 'تفعيل';

  @override
  String admin_suspendTitle(String name) {
    return 'إيقاف $name؟';
  }

  @override
  String get admin_suspendBody => 'يفقد الحساب الوصول فوراً وتنتهي جميع جلساته.';

  @override
  String get admin_suspendConfirm => 'إيقاف';

  @override
  String admin_activateTitle(String name) {
    return 'تفعيل $name؟';
  }

  @override
  String get admin_activateBody => 'يمكن للحساب تسجيل الدخول مرة أخرى.';

  @override
  String get admin_activateConfirm => 'تفعيل';

  @override
  String get admin_suspended => 'تم إيقاف المستخدم.';

  @override
  String get admin_activated => 'تم تفعيل المستخدم.';

  @override
  String get admin_selfProtected => 'لا يمكنك إيقاف حسابك أو تغيير صلاحياته.';

  @override
  String get admin_createTitle => 'مستخدم جديد';

  @override
  String get admin_fullName => 'الاسم الكامل';

  @override
  String get admin_email => 'البريد الإلكتروني';

  @override
  String get admin_phone => 'الهاتف (بالصيغة الدولية، مثال +963...)';

  @override
  String get admin_role => 'الدور';

  @override
  String get admin_locale => 'اللغة';

  @override
  String get admin_localeAr => 'العربية';

  @override
  String get admin_localeEn => 'الإنجليزية';

  @override
  String get admin_permissionsTitle => 'الصلاحيات';

  @override
  String get admin_permissionsHint => 'اختر قالباً ثم عدّله كما تريد.';

  @override
  String get admin_permissionsAdminNote => 'المدير يملك جميع الصلاحيات تلقائياً.';

  @override
  String admin_selectedCount(int count) {
    return 'المحدد: $count';
  }

  @override
  String get admin_save => 'حفظ الصلاحيات';

  @override
  String get admin_created => 'تم إنشاء المستخدم. ستصله دعوة لتسجيل الدخول.';

  @override
  String get admin_permissionsSaved => 'تم حفظ الصلاحيات.';

  @override
  String get admin_fieldRequired => 'هذا الحقل مطلوب.';

  @override
  String get admin_fieldName => 'أدخل اسماً لا يزيد عن 120 حرفاً.';

  @override
  String get admin_fieldEmail => 'أدخل بريداً إلكترونياً صالحاً.';

  @override
  String get admin_fieldPhone => 'أدخل رقم هاتف بالصيغة الدولية، مثال +963...';

  @override
  String get admin_noPermissionEdit => 'افتح موظفاً من قائمة المستخدمين لتغيير صلاحياته.';

  @override
  String get admin_errorSelf => 'لا يمكنك تنفيذ هذا الإجراء على حسابك.';

  @override
  String get admin_moduleUsers => 'المستخدمون';

  @override
  String get admin_moduleInventory => 'المخزون';

  @override
  String get admin_moduleProcurement => 'المشتريات';

  @override
  String get admin_moduleProduction => 'الإنتاج';

  @override
  String get admin_moduleSales => 'المبيعات';

  @override
  String get admin_moduleHr => 'الموارد البشرية';

  @override
  String get admin_moduleFinance => 'المالية';

  @override
  String get admin_moduleReports => 'التقارير';

  @override
  String get admin_permUsersManage => 'إدارة المستخدمين';

  @override
  String get admin_permInventoryRead => 'عرض المخزون';

  @override
  String get admin_permInventoryWrite => 'إدارة الأصناف والفئات';

  @override
  String get admin_permInventoryAdjust => 'الجرد والتسويات';

  @override
  String get admin_permProcurementRead => 'عرض المشتريات';

  @override
  String get admin_permProcurementWrite => 'إدارة الموردين وفواتير الشراء';

  @override
  String get admin_permProcurementPay => 'دفع الموردين';

  @override
  String get admin_permProductionRead => 'عرض الإنتاج';

  @override
  String get admin_permProductionWrite => 'إدارة المعدات والوصفات والتشغيل والوقود';

  @override
  String get admin_permSalesRead => 'عرض المبيعات';

  @override
  String get admin_permSalesWrite => 'إدارة العملاء والطلبات';

  @override
  String get admin_permSalesConfirm => 'تأكيد الطلبات والفواتير';

  @override
  String get admin_permSalesPay => 'تسجيل المدفوعات';

  @override
  String get admin_permSalesVoid => 'إلغاء الفواتير والمرتجعات';

  @override
  String get admin_permSalesOverrideCredit => 'تجاوز حد الائتمان';

  @override
  String get admin_permSalesOverridePrice => 'تجاوز السعر';

  @override
  String get admin_permHrRead => 'عرض الموارد البشرية';

  @override
  String get admin_permHrWrite => 'إدارة العمال والحضور والتسويات';

  @override
  String get admin_permPayrollApprove => 'اعتماد الرواتب';

  @override
  String get admin_permPayrollPay => 'دفع الرواتب';

  @override
  String get admin_permFinanceRead => 'عرض الحسابات';

  @override
  String get admin_permFinanceWrite => 'إدارة الحسابات والمصروفات والتحويلات';

  @override
  String get admin_permRatesWrite => 'تحديد أسعار الصرف';

  @override
  String get admin_permReportsRead => 'عرض التقارير';

  @override
  String get admin_permCostsRead => 'عرض التكاليف';

  @override
  String get admin_permAuditRead => 'عرض سجل التدقيق';

  @override
  String get admin_presetSalesClerk => 'موظف مبيعات';

  @override
  String get admin_presetWarehouse => 'أمين مستودع';

  @override
  String get admin_presetProduction => 'مشرف إنتاج';

  @override
  String get admin_presetHr => 'موظف موارد بشرية';

  @override
  String get admin_presetAccountant => 'محاسب';

  @override
  String get admin_presetReadOnly => 'اطلاع فقط';

  @override
  String get settings_sessions => 'الجلسة وتسجيل الخروج';

  @override
  String get settings_sessions_helper =>
      'تسجيل الخروج ينهي هذه الجلسة على هذا الجهاز. الجلسة الملغاة من مكان آخر تنتهي عند الطلب التالي.';

  @override
  String settings_signed_in_as(String role) {
    return 'مسجّل الدخول باسم $role';
  }

  @override
  String get settings_diagnostics => 'التشخيص';

  @override
  String get settings_diagnostics_helper =>
      'شارك التطبيق والإصدار وأرقام الدعم مع فريق الدعم. التقرير لا يحتوي بيانات شخصية.';

  @override
  String get settings_about => 'حول التطبيق';

  @override
  String get settings_version => 'الإصدار';

  @override
  String get settings_contract => 'إصدار العقد';

  @override
  String get settings_updates => 'التحديثات';

  @override
  String settings_update_available(String latest, String current) {
    return 'الإصدار $latest متوفر. لديك $current.';
  }

  @override
  String get update_soft_title => 'يتوفر تحديث';

  @override
  String update_soft_body(String latest, String current) {
    return 'الإصدار $latest متوفر. لديك $current. ثبّت الإصدار الجديد عندما تستطيع.';
  }

  @override
  String get update_soft_later => 'لاحقاً';

  @override
  String get device_root_warning_title => 'يبدو أن هذا الهاتف مُتجذَّر (root)';

  @override
  String get device_root_warning_body =>
      'هذا تنبيه فقط. يستمر التطبيق في العمل، ويواصل الخادم التحقق من كل عملية. لأعمال الرواتب والمدفوعات، استخدم هاتفاً غير مُتجذَّر.';

  @override
  String get diagnostics_timings => 'أزمنة استجابة الخادم';

  @override
  String get diagnostics_noTimings => 'لا توجد طلبات بعد';

  @override
  String get notifications_permission_title => 'تفعيل الإشعارات؟';

  @override
  String get notifications_permission_body =>
      'احصل على تنبيه عند تحديث الطلبات أو حسابك. يمكنك التخطي والتطبيق يعمل كما هو.';

  @override
  String get notifications_permission_allow => 'تفعيل';

  @override
  String get notifications_permission_not_now => 'ليس الآن';

  @override
  String get settings_notifications => 'الإشعارات';

  @override
  String get notifications_status_on => 'الإشعارات مفعّلة على هذا الجهاز.';

  @override
  String get notifications_status_off => 'الإشعارات متوقفة. فعّلها لتصلك تحديثات الطلبات والحساب.';

  @override
  String get notifications_status_blocked => 'الإشعارات محظورة. اسمح بها من إعدادات الهاتف.';
}
