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
  String get common_loading => 'جارٍ التحميل…';

  @override
  String get common_empty => 'لا توجد بيانات بعد';

  @override
  String get common_offline => 'لا يوجد اتصال بالإنترنت';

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
}
