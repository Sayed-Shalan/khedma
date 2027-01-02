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
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ar, this message translates to:
  /// **'خدمة'**
  String get appTitle;

  /// No description provided for @languageMenuLabel.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get languageMenuLabel;

  /// No description provided for @languageSystem.
  ///
  /// In ar, this message translates to:
  /// **'لغة الجهاز'**
  String get languageSystem;

  /// No description provided for @languageArabic.
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @languageEnglish.
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @categoryAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get categoryAll;

  /// No description provided for @categoryCivilStatus.
  ///
  /// In ar, this message translates to:
  /// **'الأحوال المدنية'**
  String get categoryCivilStatus;

  /// No description provided for @categoryHealth.
  ///
  /// In ar, this message translates to:
  /// **'الصحة'**
  String get categoryHealth;

  /// No description provided for @categoryTraffic.
  ///
  /// In ar, this message translates to:
  /// **'المرور'**
  String get categoryTraffic;

  /// No description provided for @categoryBusiness.
  ///
  /// In ar, this message translates to:
  /// **'الأعمال'**
  String get categoryBusiness;

  /// No description provided for @categoryRealEstate.
  ///
  /// In ar, this message translates to:
  /// **'الشهر العقاري'**
  String get categoryRealEstate;

  /// No description provided for @categorySocial.
  ///
  /// In ar, this message translates to:
  /// **'التضامن الاجتماعي'**
  String get categorySocial;

  /// No description provided for @catalogTitle.
  ///
  /// In ar, this message translates to:
  /// **'الخدمات الحكومية'**
  String get catalogTitle;

  /// No description provided for @searchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن خدمة'**
  String get searchHint;

  /// No description provided for @feeLabel.
  ///
  /// In ar, this message translates to:
  /// **'الرسوم'**
  String get feeLabel;

  /// No description provided for @processingTimeLabel.
  ///
  /// In ar, this message translates to:
  /// **'مدة التنفيذ'**
  String get processingTimeLabel;

  /// No description provided for @requiredDocumentsLabel.
  ///
  /// In ar, this message translates to:
  /// **'المستندات المطلوبة'**
  String get requiredDocumentsLabel;

  /// No description provided for @daysCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0 {اليوم} =1 {يوم واحد} =2 {يومان} few {{count} أيام} many {{count} يومًا} other {{count} يوم}}'**
  String daysCount(int count);

  /// No description provided for @freeOfCharge.
  ///
  /// In ar, this message translates to:
  /// **'مجانًا'**
  String get freeOfCharge;

  /// No description provided for @openServiceHint.
  ///
  /// In ar, this message translates to:
  /// **'افتح تفاصيل الخدمة'**
  String get openServiceHint;

  /// No description provided for @noResults.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد خدمات مطابقة'**
  String get noResults;

  /// No description provided for @noResultsHint.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد خدمة مطابقة. جرّب كلمة أخرى أو أزل عوامل التصفية.'**
  String get noResultsHint;

  /// No description provided for @clearFilters.
  ///
  /// In ar, this message translates to:
  /// **'إزالة التصفية'**
  String get clearFilters;

  /// No description provided for @currencyEgp.
  ///
  /// In ar, this message translates to:
  /// **'{amount} جنيه'**
  String currencyEgp(String amount);

  /// No description provided for @cancelReasonQuestion.
  ///
  /// In ar, this message translates to:
  /// **'لماذا تلغي الموعد؟'**
  String get cancelReasonQuestion;

  /// No description provided for @cancelReasonChangedPlan.
  ///
  /// In ar, this message translates to:
  /// **'تغيّرت خططي'**
  String get cancelReasonChangedPlan;

  /// No description provided for @cancelReasonCannotAttend.
  ///
  /// In ar, this message translates to:
  /// **'لا أستطيع الحضور'**
  String get cancelReasonCannotAttend;

  /// No description provided for @cancelReasonOther.
  ///
  /// In ar, this message translates to:
  /// **'سبب آخر'**
  String get cancelReasonOther;

  /// No description provided for @cancelledBecause.
  ///
  /// In ar, this message translates to:
  /// **'سبب الإلغاء: {reason}'**
  String cancelledBecause(String reason);

  /// No description provided for @keepDraft.
  ///
  /// In ar, this message translates to:
  /// **'احتفظ بالمسودة'**
  String get keepDraft;

  /// No description provided for @draftsLabel.
  ///
  /// In ar, this message translates to:
  /// **'مسودات لم تُقدَّم بعد'**
  String get draftsLabel;

  /// No description provided for @recentlyViewed.
  ///
  /// In ar, this message translates to:
  /// **'زرتها مؤخرًا'**
  String get recentlyViewed;

  /// No description provided for @draftBadge.
  ///
  /// In ar, this message translates to:
  /// **'مسودة محفوظة'**
  String get draftBadge;

  /// No description provided for @draftExistsTitle.
  ///
  /// In ar, this message translates to:
  /// **'لديك مسودة لهذه الخدمة'**
  String get draftExistsTitle;

  /// No description provided for @continueDraft.
  ///
  /// In ar, this message translates to:
  /// **'أكمل المسودة'**
  String get continueDraft;

  /// No description provided for @discardDraft.
  ///
  /// In ar, this message translates to:
  /// **'احذف المسودة'**
  String get discardDraft;

  /// No description provided for @discardDraftBody.
  ///
  /// In ar, this message translates to:
  /// **'سيتم حذف ما أدخلته في هذه المسودة، ويمكنك البدء من جديد.'**
  String get discardDraftBody;

  /// No description provided for @applyNow.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الطلب'**
  String get applyNow;

  /// No description provided for @fullNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'الاسم رباعي'**
  String get fullNameLabel;

  /// No description provided for @nationalIdLabel.
  ///
  /// In ar, this message translates to:
  /// **'الرقم القومي'**
  String get nationalIdLabel;

  /// No description provided for @phoneLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم الموبايل'**
  String get phoneLabel;

  /// No description provided for @nextLabel.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get nextLabel;

  /// No description provided for @backLabel.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get backLabel;

  /// No description provided for @reviewTitle.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة البيانات'**
  String get reviewTitle;

  /// No description provided for @submitLabel.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الطلب'**
  String get submitLabel;

  /// No description provided for @applicationSubmittedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم استلام طلبك'**
  String get applicationSubmittedTitle;

  /// No description provided for @referenceNumberLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم الطلب'**
  String get referenceNumberLabel;

  /// No description provided for @requiredFieldError.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحقل مطلوب'**
  String get requiredFieldError;

  /// No description provided for @nationalIdError.
  ///
  /// In ar, this message translates to:
  /// **'الرقم القومي يجب أن يكون 14 رقمًا'**
  String get nationalIdError;

  /// No description provided for @phoneError.
  ///
  /// In ar, this message translates to:
  /// **'رقم الموبايل يجب أن يكون 11 رقمًا ويبدأ بـ 01'**
  String get phoneError;

  /// No description provided for @draftRestoredMessage.
  ///
  /// In ar, this message translates to:
  /// **'استعدنا مسودتك السابقة'**
  String get draftRestoredMessage;

  /// No description provided for @prefilledFromLastApplication.
  ///
  /// In ar, this message translates to:
  /// **'معبأة من طلبك السابق. عدّل أي بيانات مختلفة.'**
  String get prefilledFromLastApplication;

  /// No description provided for @serviceLabel.
  ///
  /// In ar, this message translates to:
  /// **'الخدمة'**
  String get serviceLabel;

  /// No description provided for @myApplicationsTitle.
  ///
  /// In ar, this message translates to:
  /// **'طلباتي'**
  String get myApplicationsTitle;

  /// No description provided for @applicationDetailTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الطلب'**
  String get applicationDetailTitle;

  /// No description provided for @copyReference.
  ///
  /// In ar, this message translates to:
  /// **'نسخ رقم الطلب'**
  String get copyReference;

  /// No description provided for @referenceCopied.
  ///
  /// In ar, this message translates to:
  /// **'تم نسخ رقم الطلب'**
  String get referenceCopied;

  /// No description provided for @submittedDetailsTitle.
  ///
  /// In ar, this message translates to:
  /// **'البيانات المُرسلة'**
  String get submittedDetailsTitle;

  /// No description provided for @nextStepLabel.
  ///
  /// In ar, this message translates to:
  /// **'الخطوة التالية'**
  String get nextStepLabel;

  /// No description provided for @nextStepBody.
  ///
  /// In ar, this message translates to:
  /// **'يراجع المكتب الطلب ويُرسل القرار إلى {phone}.'**
  String nextStepBody(String phone);

  /// No description provided for @noApplicationsYet.
  ///
  /// In ar, this message translates to:
  /// **'لم تقدم أي طلبات بعد'**
  String get noApplicationsYet;

  /// No description provided for @browseServices.
  ///
  /// In ar, this message translates to:
  /// **'تصفح الخدمات'**
  String get browseServices;

  /// No description provided for @submittedOnLabel.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ التقديم'**
  String get submittedOnLabel;

  /// No description provided for @statusUnderReview.
  ///
  /// In ar, this message translates to:
  /// **'قيد المراجعة'**
  String get statusUnderReview;

  /// No description provided for @bookAppointment.
  ///
  /// In ar, this message translates to:
  /// **'احجز موعد'**
  String get bookAppointment;

  /// No description provided for @officeLabel.
  ///
  /// In ar, this message translates to:
  /// **'المكتب'**
  String get officeLabel;

  /// No description provided for @officeCairo.
  ///
  /// In ar, this message translates to:
  /// **'مكتب القاهرة'**
  String get officeCairo;

  /// No description provided for @officeGiza.
  ///
  /// In ar, this message translates to:
  /// **'مكتب الجيزة'**
  String get officeGiza;

  /// No description provided for @officeAlexandria.
  ///
  /// In ar, this message translates to:
  /// **'مكتب الإسكندرية'**
  String get officeAlexandria;

  /// No description provided for @appointmentDayLabel.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get appointmentDayLabel;

  /// No description provided for @timeSlotLabel.
  ///
  /// In ar, this message translates to:
  /// **'الوقت'**
  String get timeSlotLabel;

  /// No description provided for @slotTakenLabel.
  ///
  /// In ar, this message translates to:
  /// **'محجوز'**
  String get slotTakenLabel;

  /// No description provided for @slotAlreadyBookedError.
  ///
  /// In ar, this message translates to:
  /// **'تم حجز هذا الموعد للتو. اختر وقتًا آخر.'**
  String get slotAlreadyBookedError;

  /// No description provided for @confirmBookingLabel.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الحجز'**
  String get confirmBookingLabel;

  /// No description provided for @bookingConfirmedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم حجز موعدك'**
  String get bookingConfirmedTitle;

  /// No description provided for @confirmationCodeLabel.
  ///
  /// In ar, this message translates to:
  /// **'كود التأكيد'**
  String get confirmationCodeLabel;

  /// No description provided for @selectDayAndTimeError.
  ///
  /// In ar, this message translates to:
  /// **'اختر اليوم والوقت'**
  String get selectDayAndTimeError;

  /// No description provided for @myAppointmentsTitle.
  ///
  /// In ar, this message translates to:
  /// **'مواعيدي'**
  String get myAppointmentsTitle;

  /// No description provided for @noAppointmentsYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مواعيد محجوزة بعد'**
  String get noAppointmentsYet;

  /// No description provided for @upcomingAppointmentsLabel.
  ///
  /// In ar, this message translates to:
  /// **'المواعيد القادمة'**
  String get upcomingAppointmentsLabel;

  /// No description provided for @pastAppointmentsLabel.
  ///
  /// In ar, this message translates to:
  /// **'مواعيد سابقة'**
  String get pastAppointmentsLabel;

  /// No description provided for @viewMyAppointments.
  ///
  /// In ar, this message translates to:
  /// **'عرض مواعيدي'**
  String get viewMyAppointments;

  /// No description provided for @bookThisSlotAgain.
  ///
  /// In ar, this message translates to:
  /// **'احجز هذا الموعد مرة أخرى'**
  String get bookThisSlotAgain;

  /// No description provided for @cancelAppointment.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الموعد'**
  String get cancelAppointment;

  /// No description provided for @cancelAppointmentTitle.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الموعد؟'**
  String get cancelAppointmentTitle;

  /// No description provided for @cancelAppointmentBody.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن التراجع عن الإلغاء. يمكنك حجز موعد جديد في أي وقت.'**
  String get cancelAppointmentBody;

  /// No description provided for @keepAppointment.
  ///
  /// In ar, this message translates to:
  /// **'احتفظ بالموعد'**
  String get keepAppointment;

  /// No description provided for @confirmCancelAppointment.
  ///
  /// In ar, this message translates to:
  /// **'نعم، ألغِ الموعد'**
  String get confirmCancelAppointment;

  /// No description provided for @cancelledAppointmentsLabel.
  ///
  /// In ar, this message translates to:
  /// **'مواعيد ملغاة'**
  String get cancelledAppointmentsLabel;

  /// No description provided for @statusCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغى'**
  String get statusCancelled;

  /// No description provided for @appointmentCancelledMessage.
  ///
  /// In ar, this message translates to:
  /// **'تم إلغاء الموعد'**
  String get appointmentCancelledMessage;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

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
