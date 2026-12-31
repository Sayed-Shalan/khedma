import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khedma/l10n/app_localizations.dart';
import 'package:khedma/src/application/data/local_application_repository.dart';
import 'package:khedma/src/application/data/providers.dart';
import 'package:khedma/src/application/presentation/my_applications_screen.dart';
import 'package:khedma/src/catalog/data/fake_service_repository.dart';
import 'package:khedma/src/catalog/data/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget subject({Locale locale = const Locale('en')}) {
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
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const MyApplicationsScreen(),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a draft appears in the tracking list with a way back to it', (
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

    // The tracking screen is where a citizen looks for their applications;
    // an unfinished one that is invisible here looks lost.
    expect(find.text('Drafts not submitted yet'), findsOneWidget);
    expect(find.text('National ID issuance'), findsOneWidget);
    expect(find.text('Continue your draft'), findsOneWidget);
    expect(find.text('No applications submitted yet'), findsNothing);
  });

  testWidgets('no drafts and no submissions keeps the empty state', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(subject());
    await tester.pumpAndSettle();

    expect(find.text('No applications submitted yet'), findsOneWidget);
    expect(find.text('Drafts not submitted yet'), findsNothing);
  });
}
