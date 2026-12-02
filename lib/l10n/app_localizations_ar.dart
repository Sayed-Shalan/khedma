// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'خدمة';

  @override
  String get catalogTitle => 'الخدمات الحكومية';

  @override
  String get searchHint => 'ابحث عن خدمة';

  @override
  String get feeLabel => 'الرسوم';

  @override
  String get processingTimeLabel => 'مدة التنفيذ';

  @override
  String get requiredDocumentsLabel => 'المستندات المطلوبة';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
      zero: 'اليوم',
    );
    return '$_temp0';
  }

  @override
  String get freeOfCharge => 'مجانًا';

  @override
  String get openServiceHint => 'افتح تفاصيل الخدمة';

  @override
  String get noResults => 'لا توجد خدمات مطابقة';

  @override
  String currencyEgp(String amount) {
    return '$amount جنيه';
  }
}
