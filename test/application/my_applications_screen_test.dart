import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khedma/l10n/app_localizations.dart';
import 'package:khedma/src/application/data/local_application_repository.dart';
import 'package:khedma/src/application/data/providers.dart';
import 'package:khedma/src/application/presentation/application_detail_screen.dart';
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

  setUp(() {
    // Copying the reference goes through the platform channel; a widget test
    // has to answer it, or the confirmation never arrives.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async => null,
        );
  });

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

  testWidgets('opens the submitted details from a tracked application', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'khedma_submissions':
          '[{"serviceId":"passport-renewal","fullName":"سيد شعلان","nationalId":"29501011234567","phone":"01120207774","status":"submitted","referenceNumber":"20261204-123456","submittedAt":"2026-12-04T08:00:00.000Z"}]',
    });

    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    await tester.tap(find.text('تجديد جواز السفر'));
    await tester.pumpAndSettle();

    expect(find.text('تفاصيل الطلب'), findsOneWidget);
    expect(find.text('20261204-123456'), findsOneWidget);
    // The national ID is partly hidden: recognisable, not a full copy.
    expect(
      find.text(ApplicationDetailScreen.displayNationalId('29501011234567')),
      findsOneWidget,
    );
    expect(find.text('01120207774'), findsWidgets);
    expect(
      find.textContaining('يراجع المكتب الطلب ويُرسل القرار إلى'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('نسخ رقم الطلب'));
    // The copy goes through a platform channel, so the snackbar arrives a
    // microtask after the tap.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('تم نسخ رقم الطلب'), findsOneWidget);
  });

  testWidgets('shows an empty state before any submission', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(find.text('لم تقدم أي طلبات بعد'), findsOneWidget);
    // The empty state is not a dead end: it offers the way back.
    expect(find.text('تصفح الخدمات'), findsOneWidget);
  });
}
