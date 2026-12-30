import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khedma/l10n/app_localizations.dart';
import 'package:khedma/src/application/data/local_application_repository.dart';
import 'package:khedma/src/application/data/providers.dart';
import 'package:khedma/src/catalog/data/fake_service_repository.dart';
import 'package:khedma/src/catalog/data/providers.dart';
import 'package:khedma/src/catalog/presentation/catalog_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
      home: const CatalogScreen(),
    ),
  );
}

String draftJson(String serviceId) => jsonEncode({
  'serviceId': serviceId,
  'fullName': 'Sayed Shalan',
  'nationalId': '29501011234567',
  'phone': '01120207774',
  'status': 'draft',
});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a service with a saved draft is marked in the list', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'khedma_draft_national-id': draftJson('national-id'),
    });

    await tester.pumpWidget(subject());
    await tester.pumpAndSettle();

    // One service has a draft; the rest of the catalog must not claim one.
    expect(find.text('Draft saved'), findsOneWidget);
  });

  testWidgets('no drafts means no markers', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(subject());
    await tester.pumpAndSettle();

    expect(find.text('Draft saved'), findsNothing);
  });
}
