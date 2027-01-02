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
  String get languageMenuLabel => 'اللغة';

  @override
  String get languageSystem => 'لغة الجهاز';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get categoryAll => 'الكل';

  @override
  String get categoryCivilStatus => 'الأحوال المدنية';

  @override
  String get categoryHealth => 'الصحة';

  @override
  String get categoryTraffic => 'المرور';

  @override
  String get categoryBusiness => 'الأعمال';

  @override
  String get categoryRealEstate => 'الشهر العقاري';

  @override
  String get categorySocial => 'التضامن الاجتماعي';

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
  String get noResultsHint =>
      'لا توجد خدمة مطابقة. جرّب كلمة أخرى أو أزل عوامل التصفية.';

  @override
  String get clearFilters => 'إزالة التصفية';

  @override
  String currencyEgp(String amount) {
    return '$amount جنيه';
  }

  @override
  String get cancelReasonQuestion => 'لماذا تلغي الموعد؟';

  @override
  String get cancelReasonChangedPlan => 'تغيّرت خططي';

  @override
  String get cancelReasonCannotAttend => 'لا أستطيع الحضور';

  @override
  String get cancelReasonOther => 'سبب آخر';

  @override
  String cancelledBecause(String reason) {
    return 'سبب الإلغاء: $reason';
  }

  @override
  String get keepDraft => 'احتفظ بالمسودة';

  @override
  String get draftsLabel => 'مسودات لم تُقدَّم بعد';

  @override
  String get recentlyViewed => 'زرتها مؤخرًا';

  @override
  String get draftBadge => 'مسودة محفوظة';

  @override
  String get draftExistsTitle => 'لديك مسودة لهذه الخدمة';

  @override
  String get continueDraft => 'أكمل المسودة';

  @override
  String get discardDraft => 'احذف المسودة';

  @override
  String get discardDraftBody =>
      'سيتم حذف ما أدخلته في هذه المسودة، ويمكنك البدء من جديد.';

  @override
  String get applyNow => 'ابدأ الطلب';

  @override
  String get fullNameLabel => 'الاسم رباعي';

  @override
  String get nationalIdLabel => 'الرقم القومي';

  @override
  String get phoneLabel => 'رقم الموبايل';

  @override
  String get nextLabel => 'التالي';

  @override
  String get backLabel => 'رجوع';

  @override
  String get reviewTitle => 'مراجعة البيانات';

  @override
  String get submitLabel => 'إرسال الطلب';

  @override
  String get applicationSubmittedTitle => 'تم استلام طلبك';

  @override
  String get referenceNumberLabel => 'رقم الطلب';

  @override
  String get requiredFieldError => 'هذا الحقل مطلوب';

  @override
  String get nationalIdError => 'الرقم القومي يجب أن يكون 14 رقمًا';

  @override
  String get phoneError => 'رقم الموبايل يجب أن يكون 11 رقمًا ويبدأ بـ 01';

  @override
  String get draftRestoredMessage => 'استعدنا مسودتك السابقة';

  @override
  String get prefilledFromLastApplication =>
      'معبأة من طلبك السابق. عدّل أي بيانات مختلفة.';

  @override
  String get serviceLabel => 'الخدمة';

  @override
  String get myApplicationsTitle => 'طلباتي';

  @override
  String get applicationDetailTitle => 'تفاصيل الطلب';

  @override
  String get copyReference => 'نسخ رقم الطلب';

  @override
  String get referenceCopied => 'تم نسخ رقم الطلب';

  @override
  String get submittedDetailsTitle => 'البيانات المُرسلة';

  @override
  String get nextStepLabel => 'الخطوة التالية';

  @override
  String nextStepBody(String phone) {
    return 'يراجع المكتب الطلب ويُرسل القرار إلى $phone.';
  }

  @override
  String get noApplicationsYet => 'لم تقدم أي طلبات بعد';

  @override
  String get browseServices => 'تصفح الخدمات';

  @override
  String get submittedOnLabel => 'تاريخ التقديم';

  @override
  String get statusUnderReview => 'قيد المراجعة';

  @override
  String get bookAppointment => 'احجز موعد';

  @override
  String get officeLabel => 'المكتب';

  @override
  String get officeCairo => 'مكتب القاهرة';

  @override
  String get officeGiza => 'مكتب الجيزة';

  @override
  String get officeAlexandria => 'مكتب الإسكندرية';

  @override
  String get appointmentDayLabel => 'اليوم';

  @override
  String get timeSlotLabel => 'الوقت';

  @override
  String get slotTakenLabel => 'محجوز';

  @override
  String get slotAlreadyBookedError =>
      'تم حجز هذا الموعد للتو. اختر وقتًا آخر.';

  @override
  String get confirmBookingLabel => 'تأكيد الحجز';

  @override
  String get bookingConfirmedTitle => 'تم حجز موعدك';

  @override
  String get confirmationCodeLabel => 'كود التأكيد';

  @override
  String get selectDayAndTimeError => 'اختر اليوم والوقت';

  @override
  String get myAppointmentsTitle => 'مواعيدي';

  @override
  String get noAppointmentsYet => 'لا توجد مواعيد محجوزة بعد';

  @override
  String get upcomingAppointmentsLabel => 'المواعيد القادمة';

  @override
  String get pastAppointmentsLabel => 'مواعيد سابقة';

  @override
  String get viewMyAppointments => 'عرض مواعيدي';

  @override
  String get bookThisSlotAgain => 'احجز هذا الموعد مرة أخرى';

  @override
  String get cancelAppointment => 'إلغاء الموعد';

  @override
  String get cancelAppointmentTitle => 'إلغاء الموعد؟';

  @override
  String get cancelAppointmentBody =>
      'لا يمكن التراجع عن الإلغاء. يمكنك حجز موعد جديد في أي وقت.';

  @override
  String get keepAppointment => 'احتفظ بالموعد';

  @override
  String get confirmCancelAppointment => 'نعم، ألغِ الموعد';

  @override
  String get cancelledAppointmentsLabel => 'مواعيد ملغاة';

  @override
  String get statusCancelled => 'ملغى';

  @override
  String get appointmentCancelledMessage => 'تم إلغاء الموعد';
}
