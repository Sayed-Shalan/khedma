// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Khedma';

  @override
  String get languageMenuLabel => 'Language';

  @override
  String get languageSystem => 'Device language';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get categoryAll => 'All';

  @override
  String get categoryCivilStatus => 'Civil status';

  @override
  String get categoryHealth => 'Health';

  @override
  String get categoryTraffic => 'Traffic';

  @override
  String get categoryBusiness => 'Business';

  @override
  String get categoryRealEstate => 'Real estate';

  @override
  String get categorySocial => 'Social';

  @override
  String get catalogTitle => 'Services';

  @override
  String get searchHint => 'Search for a service';

  @override
  String get feeLabel => 'Fee';

  @override
  String get processingTimeLabel => 'Processing time';

  @override
  String get requiredDocumentsLabel => 'Required documents';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: 'one day',
      zero: 'today',
    );
    return '$_temp0';
  }

  @override
  String get freeOfCharge => 'Free';

  @override
  String get openServiceHint => 'Open service details';

  @override
  String get noResults => 'No matching services';

  @override
  String get noResultsHint =>
      'No service matches that search. Try another word, or clear the filters.';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String currencyEgp(String amount) {
    return 'EGP $amount';
  }

  @override
  String get cancelReasonQuestion => 'Why are you cancelling?';

  @override
  String get cancelReasonChangedPlan => 'My plans changed';

  @override
  String get cancelReasonCannotAttend => 'I cannot attend';

  @override
  String get cancelReasonOther => 'Another reason';

  @override
  String cancelledBecause(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get keepDraft => 'Keep the draft';

  @override
  String get draftsLabel => 'Drafts not submitted yet';

  @override
  String get recentlyViewed => 'Recently viewed';

  @override
  String get draftBadge => 'Draft saved';

  @override
  String get draftExistsTitle => 'You have a draft for this service';

  @override
  String get continueDraft => 'Continue your draft';

  @override
  String get discardDraft => 'Discard draft';

  @override
  String get discardDraftBody =>
      'What you entered in this draft will be deleted. You can start again from an empty form.';

  @override
  String get applyNow => 'Start application';

  @override
  String get fullNameLabel => 'Full name (four parts)';

  @override
  String get nationalIdLabel => 'National ID number';

  @override
  String get phoneLabel => 'Mobile number';

  @override
  String get nextLabel => 'Next';

  @override
  String get backLabel => 'Back';

  @override
  String get reviewTitle => 'Review your details';

  @override
  String get submitLabel => 'Submit application';

  @override
  String get applicationSubmittedTitle => 'Application received';

  @override
  String get referenceNumberLabel => 'Reference number';

  @override
  String get requiredFieldError => 'This field is required';

  @override
  String get nationalIdError => 'National ID must be 14 digits';

  @override
  String get phoneError => 'Mobile number must be 11 digits starting with 01';

  @override
  String get draftRestoredMessage => 'We restored your saved draft';

  @override
  String get prefilledFromLastApplication =>
      'Filled in from your last application. Change anything that is different.';

  @override
  String get serviceLabel => 'Service';

  @override
  String get myApplicationsTitle => 'My applications';

  @override
  String get applicationDetailTitle => 'Application details';

  @override
  String get copyReference => 'Copy reference number';

  @override
  String get referenceCopied => 'Reference number copied';

  @override
  String get submittedDetailsTitle => 'What you submitted';

  @override
  String get nextStepLabel => 'Next step';

  @override
  String nextStepBody(String phone) {
    return 'The office reviews this application and sends the decision to $phone.';
  }

  @override
  String get noApplicationsYet => 'No applications submitted yet';

  @override
  String get browseServices => 'Browse services';

  @override
  String get submittedOnLabel => 'Submitted on';

  @override
  String get statusUnderReview => 'Under review';

  @override
  String get bookAppointment => 'Book an appointment';

  @override
  String get officeLabel => 'Office';

  @override
  String get officeCairo => 'Cairo office';

  @override
  String get officeGiza => 'Giza office';

  @override
  String get officeAlexandria => 'Alexandria office';

  @override
  String get appointmentDayLabel => 'Day';

  @override
  String get timeSlotLabel => 'Time';

  @override
  String get slotTakenLabel => 'Taken';

  @override
  String get slotAlreadyBookedError =>
      'That slot was just taken. Pick another time.';

  @override
  String get confirmBookingLabel => 'Confirm booking';

  @override
  String get bookingConfirmedTitle => 'Your appointment is booked';

  @override
  String get confirmationCodeLabel => 'Confirmation code';

  @override
  String get selectDayAndTimeError => 'Pick a day and a time';

  @override
  String get myAppointmentsTitle => 'My appointments';

  @override
  String get noAppointmentsYet => 'No appointments booked yet';

  @override
  String get upcomingAppointmentsLabel => 'Upcoming';

  @override
  String get pastAppointmentsLabel => 'Past appointments';

  @override
  String get viewMyAppointments => 'View my appointments';

  @override
  String get bookThisSlotAgain => 'Book this slot again';

  @override
  String get cancelAppointment => 'Cancel appointment';

  @override
  String get cancelAppointmentTitle => 'Cancel this appointment?';

  @override
  String get cancelAppointmentBody =>
      'This cannot be undone. You can book a new appointment at any time.';

  @override
  String get keepAppointment => 'Keep it';

  @override
  String get confirmCancelAppointment => 'Yes, cancel it';

  @override
  String get cancelledAppointmentsLabel => 'Cancelled';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get appointmentCancelledMessage => 'Appointment cancelled';
}
