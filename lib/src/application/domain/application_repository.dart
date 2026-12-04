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
}
