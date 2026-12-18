import 'service_application.dart';

/// Draft storage and submission for service applications.
abstract interface class ApplicationRepository {
  /// The saved draft for [serviceId], or null when there is none.
  Future<ServiceApplication?> loadDraft(String serviceId);

  /// Persists the draft locally so a citizen can leave and come back.
  Future<void> saveDraft(ServiceApplication draft);

  /// Submits the application and returns it with a reference number.
  /// Clears the local draft on success and keeps the submitted
  /// application for the tracking screen.
  Future<ServiceApplication> submit(ServiceApplication application);

  /// Submitted applications, newest first, for the tracking screen.
  Future<List<ServiceApplication>> listSubmissions();

  /// The details of the most recent submission, or null when nothing has been
  /// submitted yet.
  ///
  /// A citizen applying for a second service should not retype their name,
  /// national ID and phone: those do not change between applications, and a
  /// form that starts empty makes a mistake more likely, not less.
  Future<ServiceApplication?> lastApplicantDetails();
}
