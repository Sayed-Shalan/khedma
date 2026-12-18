import 'package:flutter_test/flutter_test.dart';
import 'package:khedma/src/application/data/local_application_repository.dart';
import 'package:khedma/src/application/domain/service_application.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late LocalApplicationRepository repository;

  const draft = ServiceApplication(
    serviceId: 'passport-renewal',
    fullName: 'Sayed Shalan',
    nationalId: '29501011234567',
    phone: '01120207774',
    status: ApplicationStatus.draft,
  );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    repository = LocalApplicationRepository(submissionLatency: Duration.zero);
  });

  test('round-trips a draft per service', () async {
    expect(await repository.loadDraft('passport-renewal'), isNull);

    await repository.saveDraft(draft);
    final loaded = await repository.loadDraft('passport-renewal');

    expect(loaded, isNotNull);
    expect(loaded!.fullName, 'Sayed Shalan');
    expect(loaded.nationalId, '29501011234567');
    expect(loaded.status, ApplicationStatus.draft);
  });

  test('drafts are scoped per service', () async {
    await repository.saveDraft(draft);
    expect(await repository.loadDraft('national-id'), isNull);
  });

  test('a corrupted draft is cleared, not fatal', () async {
    SharedPreferences.setMockInitialValues({
      'flutter.khedma_draft_passport-renewal': '{broken json',
    });
    expect(await repository.loadDraft('passport-renewal'), isNull);
  });

  test('submit returns a reference number and clears the draft', () async {
    await repository.saveDraft(draft);

    final submitted = await repository.submit(draft);

    expect(submitted.status, ApplicationStatus.submitted);
    expect(submitted.referenceNumber, isNotNull);
    expect(
      RegExp(r'^\d{8}-\d{6}$').hasMatch(submitted.referenceNumber!),
      isTrue,
      reason: 'reference numbers look like official receipts',
    );
    expect(await repository.loadDraft('passport-renewal'), isNull);
  });

  group('submissions', () {
    test('submit keeps the application for the tracking screen', () async {
      final submitted = await repository.submit(draft);

      final submissions = await repository.listSubmissions();
      expect(submissions, hasLength(1));
      expect(submissions.single.referenceNumber, submitted.referenceNumber);
      expect(submissions.single.status, ApplicationStatus.submitted);
      expect(submissions.single.submittedAt, isNotNull);
    });

    test('submissions list newest first', () async {
      await repository.submit(draft);
      await repository.submit(draft.copyWith(fullName: 'Second Applicant'));

      final submissions = await repository.listSubmissions();
      expect(submissions, hasLength(2));
      expect(submissions.first.fullName, 'Second Applicant');
    });

    test('a corrupted submissions store reads as empty', () async {
      SharedPreferences.setMockInitialValues({
        'flutter.khedma_submissions': '{not json',
      });

      expect(await repository.listSubmissions(), isEmpty);
    });

    test('draft json without submittedAt still parses', () async {
      SharedPreferences.setMockInitialValues({
        'flutter.khedma_submissions':
            '[{"serviceId":"passport-renewal","fullName":"Sayed","nationalId":"29501011234567","phone":"01120207774","status":"submitted","referenceNumber":"20261203-123456"}]',
      });

      final submissions = await repository.listSubmissions();
      expect(submissions, hasLength(1));
      expect(submissions.single.submittedAt, isNull);
    });
  });

  test('the last applicant details come from the newest submission', () async {
    final repository = LocalApplicationRepository(
      submissionLatency: Duration.zero,
    );
    expect(await repository.lastApplicantDetails(), isNull);

    await repository.submit(
      const ServiceApplication(
        serviceId: 'passport-renewal',
        fullName: 'سيد شعلان',
        nationalId: '29501011234567',
        phone: '01120207774',
        status: ApplicationStatus.draft,
      ),
    );
    await repository.submit(
      const ServiceApplication(
        serviceId: 'national-id',
        fullName: 'سيد شعلان',
        nationalId: '29501011234567',
        phone: '01120207774',
        status: ApplicationStatus.draft,
      ),
    );

    final last = await repository.lastApplicantDetails();
    expect(last?.serviceId, 'national-id');
    expect(last?.nationalId, '29501011234567');
  });
}
