import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khedma/l10n/app_localizations.dart';
import 'package:khedma/src/application/data/local_application_repository.dart';
import 'package:khedma/src/application/data/providers.dart';
import 'package:khedma/src/catalog/data/fake_service_repository.dart';
import 'package:khedma/src/catalog/data/providers.dart';
import 'package:khedma/src/catalog/domain/gov_service.dart';
import 'package:khedma/src/catalog/presentation/service_detail_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

const service = GovService(
  id: 'national-id',
  category: 'civil-status',
  nameAr: 'إصدار بطاقة الرقم القومي',
  nameEn: 'National ID issuance',
  descriptionAr: 'إصدار بطاقة الرقم القومي',
  descriptionEn: 'Issue a national ID card',
  feeMinor: 5000,
  processingDays: 7,
  requiredDocumentsAr: ['بطاقة قديمة'],
  requiredDocumentsEn: ['Old card'],
);

Widget subject() {
  return ProviderScope(
    overrides: [
      serviceRepositoryProvider.overrideWithValue(
        FakeServiceRepository(latency: Duration.zero),
      ),
      applicationRepositoryProvider.overrideWithValue(
        LocalApplicationRepository(submissionLatency: Duration.zero),
      ),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const ServiceDetailScreen(service: service),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a saved draft is offered where the citizen starts', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'khedma_draft_national-id': jsonEncode({
        'serviceId': 'national-id',
        'fullName': 'Sayed Shalan',
        'nationalId': '29501011234567',
        'phone': '01120207774',
        'status': 'draft',
      }),
    });

    await tester.pumpWidget(subject());
    await tester.pumpAndSettle();

    // Without this the draft only appeared if they reopened the form, which
    // is the last thing someone who left mid-form does.
    expect(find.text('You have a draft for this service'), findsOneWidget);
    expect(find.text('Continue your draft'), findsOneWidget);
    expect(find.text('Discard draft'), findsOneWidget);
  });

  testWidgets('a service with no draft shows no notice', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(subject());
    await tester.pumpAndSettle();

    expect(find.text('You have a draft for this service'), findsNothing);
  });

  testWidgets('discarding the draft removes it and hides the notice', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'khedma_draft_national-id': jsonEncode({
        'serviceId': 'national-id',
        'fullName': 'Sayed Shalan',
        'nationalId': '29501011234567',
        'phone': '01120207774',
        'status': 'draft',
      }),
    });

    await tester.pumpWidget(subject());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Discard draft'));
    await tester.pumpAndSettle();
    // The dialog names what is being deleted before it goes.
    expect(find.textContaining('will be deleted'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Discard draft'));
    await tester.pumpAndSettle();

    expect(find.text('You have a draft for this service'), findsNothing);
    final stored = await LocalApplicationRepository(
      submissionLatency: Duration.zero,
    ).loadDraft('national-id');
    expect(stored, isNull);
  });
}
