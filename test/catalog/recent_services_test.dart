import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khedma/l10n/app_localizations.dart';
import 'package:khedma/src/application/data/local_application_repository.dart';
import 'package:khedma/src/application/data/providers.dart';
import 'package:khedma/src/catalog/data/fake_service_repository.dart';
import 'package:khedma/src/catalog/data/providers.dart';
import 'package:khedma/src/catalog/data/recent_services_store.dart';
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the store keeps the newest first, without duplicates', () async {
    SharedPreferences.setMockInitialValues({});
    final store = RecentServicesStore(maxEntries: 3);

    await store.record('a');
    await store.record('b');
    await store.record('a');
    await store.record('c');
    await store.record('d');

    // Newest first, a repeated visit moves to the front, and the oldest falls
    // off the end.
    expect(await store.read(), ['d', 'c', 'a']);
  });

  test('a corrupted list reads as empty instead of throwing', () async {
    SharedPreferences.setMockInitialValues({'khedma_recent_services': '{nope'});

    expect(await RecentServicesStore().read(), isEmpty);
  });

  testWidgets('recently viewed services appear above the search field', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'khedma_recent_services': jsonEncode(['national-id']),
    });

    await tester.pumpWidget(subject());
    await tester.pumpAndSettle();

    expect(find.text('Recently viewed'), findsOneWidget);
    // The chip names the service; the catalog card further down does too, so
    // the name appears more than once on purpose.
    expect(find.text('National ID issuance'), findsWidgets);
  });

  testWidgets('nothing is shown when nothing was viewed', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(subject());
    await tester.pumpAndSettle();

    expect(find.text('Recently viewed'), findsNothing);
  });
}
