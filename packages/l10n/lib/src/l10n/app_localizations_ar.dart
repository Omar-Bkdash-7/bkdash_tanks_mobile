// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'بكداش';

  @override
  String get actionRetry => 'إعادة المحاولة';

  @override
  String get actionCancel => 'إلغاء';

  @override
  String get stateLoading => 'جارٍ التحميل…';

  @override
  String get stateEmpty => 'لا توجد بيانات بعد';

  @override
  String get stateOffline => 'لا يوجد اتصال بالإنترنت';

  @override
  String get stateForbidden => 'لا تملك صلاحية لهذا الإجراء';

  @override
  String get errorUnexpected => 'حدث خطأ غير متوقع';

  @override
  String get errorUnknownCode => 'تعذر عرض هذه الرسالة، راجع الدعم';

  @override
  String errorSupportCode(String code) {
    return 'رمز المتابعة: $code';
  }

  @override
  String get errorNetwork => 'تعذر الاتصال بالخادم';

  @override
  String get errorTimeout => 'انتهت مهلة الاتصال، أعد المحاولة';

  @override
  String get errorUnauthorized => 'انتهت الجلسة، سجّل الدخول من جديد';

  @override
  String get errorRateLimited => 'محاولات كثيرة، انتظر قليلاً';

  @override
  String get timeJustNow => 'الآن';

  @override
  String timeMinutesAgo(int count) {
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
  String timeHoursAgo(int count) {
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
  String get timeYesterday => 'أمس';
}
