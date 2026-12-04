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

Widget buildSubject() {
  return ProviderScope(
    overrides: [
      applicationRepositoryProvider.overrideWithValue(
        LocalApplicationRepository(submissionLatency: Duration.zero),
      ),
      serviceRepositoryProvider.overrideWithValue(
        FakeServiceRepository(latency: Duration.zero),
      ),
    ],
    child: MaterialApp(
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const MyApplicationsScreen(),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('lists submitted applications with reference and status', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'flutter.khedma_submissions':
          '[{"serviceId":"passport-renewal","fullName":"سيد شعلان","nationalId":"29501011234567","phone":"01120207774","status":"submitted","referenceNumber":"20261204-123456","submittedAt":"2026-12-04T08:00:00.000Z"}]',
    });

    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(find.text('طلباتي'), findsOneWidget);
    expect(find.text('تجديد جواز السفر'), findsOneWidget);
    expect(find.textContaining('20261204-123456'), findsOneWidget);
    expect(find.text('قيد المراجعة'), findsOneWidget);
  });

  testWidgets('shows an empty state before any submission', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(find.text('لم تقدم أي طلبات بعد'), findsOneWidget);
  });
}
