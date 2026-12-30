import 'service_application.dart';

/// Draft storage and submission for service applications.
abstract interface class ApplicationRepository {
  /// The saved draft for [serviceId], or null when there is none.
  Future<ServiceApplication?> loadDraft(String serviceId);

  /// Persists the draft locally so a citizen can leave and come back.
  Future<void> saveDraft(ServiceApplication draft);

  /// Every saved draft, newest first is not meaningful here: a draft has no
  /// ordering beyond its service, so the list is unordered.
  ///
  /// The catalog needs this to mark the services a citizen already started;
  /// asking per service would mean a read per card.
  Future<List<ServiceApplication>> listDrafts();

  /// Removes the saved draft for [serviceId].
  ///
  /// A draft is the citizen's own half-finished work, so it is theirs to throw
  /// away as well as to keep: without this, a draft they no longer want sits
  /// in front of them on every visit.
  Future<void> deleteDraft(String serviceId);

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
