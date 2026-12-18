import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khedma/l10n/app_localizations.dart';
import 'package:khedma/src/application/data/local_application_repository.dart';
import 'package:khedma/src/application/data/providers.dart';
import 'package:khedma/src/application/presentation/application_screen.dart';
import 'package:khedma/src/catalog/data/fake_service_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _service = FakeServiceRepository(latency: Duration.zero);

Widget buildSubject() {
  return ProviderScope(
    overrides: [
      applicationRepositoryProvider.overrideWithValue(
        LocalApplicationRepository(submissionLatency: Duration.zero),
      ),
    ],
    child: MaterialApp(
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: FutureBuilder(
        future: _service.listServices(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const SizedBox.shrink();
          }
          return ApplicationScreen(service: snapshot.data!.first);
        },
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('walks details, review and submission to a reference number', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'الاسم رباعي'),
      'سيد شعلان محمد',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'الرقم القومي'),
      '29501011234567',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'رقم الموبايل'),
      '01120207774',
    );
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();

    expect(find.text('مراجعة البيانات'), findsOneWidget);
    expect(find.text('سيد شعلان محمد'), findsOneWidget);

    await tester.tap(find.text('إرسال الطلب'));
    await tester.pumpAndSettle();

    expect(find.text('تم استلام طلبك'), findsOneWidget);
    expect(find.textContaining('رقم الطلب:'), findsOneWidget);
  });

  testWidgets('rejects an invalid national ID with a localized error', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'الاسم رباعي'),
      'سيد شعلان محمد',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'الرقم القومي'),
      '123',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'رقم الموبايل'),
      '01120207774',
    );
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();

    expect(find.text('الرقم القومي يجب أن يكون 14 رقمًا'), findsOneWidget);
    expect(find.text('مراجعة البيانات'), findsNothing);
  });

  testWidgets('starts from the details of the last application', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'khedma_submissions':
          '[{"serviceId":"national-id","fullName":"سيد شعلان","nationalId":"29501011234567","phone":"01120207774","status":"submitted","referenceNumber":"20261217-111111","submittedAt":"2026-12-17T08:00:00.000Z"}]',
    });

    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    // No draft for this service, but the citizen has applied before.
    expect(
      find.text('معبأة من طلبك السابق. عدّل أي بيانات مختلفة.'),
      findsOneWidget,
    );
    expect(find.text('سيد شعلان'), findsOneWidget);
    expect(find.text('29501011234567'), findsOneWidget);
    expect(find.text('01120207774'), findsOneWidget);
  });

  testWidgets('restores a saved draft', (tester) async {
    SharedPreferences.setMockInitialValues({
      'flutter.khedma_draft_passport-renewal':
          '{"serviceId":"passport-renewal","fullName":"سيد شعلان","nationalId":"29501011234567","phone":"01120207774","status":"draft"}',
    });
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(find.text('استعدنا مسودتك السابقة'), findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.widgetWithText(TextField, 'الاسم رباعي'))
          .controller!
          .text,
      'سيد شعلان',
    );
  });
}
