// Renders the app's primary screens to PNG files for the README.
//
// Not part of `flutter test` (it lives outside `test/`), because the output
// is documentation, not an assertion: run it explicitly and commit the
// images.
//
//   flutter test tool/screenshots_test.dart --update-goldens
//
// The real fonts are loaded by hand: the test binding substitutes a
// placeholder font that draws every glyph as a box, and Arabic needs a font
// with Arabic coverage, so the screens are rendered with Roboto plus Noto
// Kufi Arabic as the fallback.
// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khedma/l10n/app_localizations.dart';
import 'package:khedma/src/appointments/data/local_appointment_repository.dart';
import 'package:khedma/src/appointments/data/providers.dart';
import 'package:khedma/src/appointments/presentation/booking_screen.dart';
import 'package:khedma/src/appointments/presentation/my_appointments_screen.dart';
import 'package:khedma/src/application/domain/service_application.dart';
import 'package:khedma/src/application/presentation/application_detail_screen.dart';
import 'package:khedma/src/application/presentation/application_screen.dart';
import 'package:khedma/src/catalog/data/fake_service_repository.dart';
import 'package:khedma/src/catalog/data/providers.dart';
import 'package:khedma/src/catalog/domain/gov_service.dart';
import 'package:khedma/src/catalog/presentation/catalog_screen.dart';
import 'package:khedma/src/catalog/presentation/service_detail_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> loadFont(String family, String path) async {
  final file = File(path);
  if (!file.existsSync()) return;
  final bytes = await file.readAsBytes();
  final loader = FontLoader(family)
    ..addFont(Future.value(ByteData.view(bytes.buffer)));
  await loader.load();
}

Widget app(Widget home, {Locale locale = const Locale('ar')}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: locale,
    supportedLocales: const [Locale('ar'), Locale('en')],
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00695C)),
      useMaterial3: true,
      fontFamily: 'Roboto',
      fontFamilyFallback: const ['NotoKufiArabic'],
    ),
    home: home,
  );
}

Widget subject(
  Widget home, {
  Locale locale = const Locale('ar'),
  List<GovService> catalog = const [],
}) {
  return ProviderScope(
    overrides: [
      serviceRepositoryProvider.overrideWithValue(
        FakeServiceRepository(latency: Duration.zero),
      ),
      appointmentRepositoryProvider.overrideWithValue(
        LocalAppointmentRepository(bookingLatency: Duration.zero),
      ),
      // The catalog resolves through `Future.delayed`, which the fake-async
      // zone never completes, so the loaded list is injected directly.
      if (catalog.isNotEmpty)
        catalogProvider.overrideWith((ref) async => catalog),
    ],
    child: app(home, locale: locale),
  );
}

ServiceApplication sampleApplication() => ServiceApplication(
  serviceId: 'passport-renewal',
  fullName: 'سيد شعلان',
  nationalId: '29501011234567',
  phone: '01120207774',
  status: ApplicationStatus.submitted,
  referenceNumber: '20261216-482913',
  submittedAt: DateTime.utc(2026, 12, 16, 8),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final flutterRoot = Platform.environment['FLUTTER_ROOT'] ?? '';
  final fonts = [
    (
      'Roboto',
      '$flutterRoot/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf',
    ),
    (
      'MaterialIcons',
      '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ),
    (
      'NotoKufiArabic',
      '/usr/share/fonts/truetype/noto/NotoKufiArabic-Regular.ttf',
    ),
  ];

  setUp(() async {
    for (final (family, path) in fonts) {
      await loadFont(family, path);
    }
  });

  /// Repositories resolve through `Future.delayed`, which the fake-async
  /// zone never completes, so fixture loading runs inside `runAsync`.
  Future<List<GovService>> services(WidgetTester tester) async =>
      (await tester.runAsync(
        () => FakeServiceRepository(latency: Duration.zero).listServices(),
      ))!;

  Future<GovService> firstService(WidgetTester tester) async =>
      (await services(tester)).first;

  Future<void> shoot(
    WidgetTester tester,
    Widget home,
    String name, {
    Locale locale = const Locale('ar'),
    List<GovService> catalog = const [],
  }) async {
    tester.view.physicalSize = const Size(1080, 2160);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(subject(home, locale: locale, catalog: catalog));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../docs/screenshots/$name.png'),
    );
  }

  testWidgets('catalog (ar)', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await shoot(tester, const CatalogScreen(), 'catalog_ar');
  });

  testWidgets('service detail (ar)', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await shoot(
      tester,
      ServiceDetailScreen(service: await firstService(tester)),
      'service_detail_ar',
    );
  });

  testWidgets('application form (ar)', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await shoot(
      tester,
      ApplicationScreen(service: await firstService(tester)),
      'application_ar',
    );
  });

  testWidgets('appointment booking (ar)', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await shoot(
      tester,
      AppointmentBookingScreen(service: await firstService(tester)),
      'booking_ar',
    );
  });

  /// The next Sunday: offices are closed on Fridays and Saturdays, and a
  /// hard-coded date would put the sample appointment in the past within a
  /// week and quietly turn the screenshot into an empty state.
  DateTime nextSunday() {
    var day = DateTime.now().add(const Duration(days: 1));
    while (day.weekday != DateTime.sunday) {
      day = day.add(const Duration(days: 1));
    }
    return DateTime(day.year, day.month, day.day);
  }

  void seedAppointment() {
    final soon = nextSunday();
    SharedPreferences.setMockInitialValues({
      'khedma_appointments':
          '[{"serviceId":"passport-renewal","officeId":"cairo","day":"${soon.toIso8601String()}","timeSlot":"10:00","confirmationCode":"482913"}]',
    });
  }

  testWidgets('my appointments (ar)', (tester) async {
    seedAppointment();
    await shoot(
      tester,
      const MyAppointmentsScreen(),
      'my_appointments_ar',
      catalog: await services(tester),
    );
  });

  testWidgets('my appointments (en)', (tester) async {
    seedAppointment();
    await shoot(
      tester,
      const MyAppointmentsScreen(),
      'my_appointments_en',
      locale: const Locale('en'),
      catalog: await services(tester),
    );
  });

  /// A cancelled appointment keeps its record and offers its seat back
  /// (ADR 0005), which is the state worth showing next to the live one.
  void seedCancelledAppointment() {
    final soon = nextSunday();
    final bookedAt = DateTime.now()
        .subtract(const Duration(days: 2))
        .toIso8601String();
    SharedPreferences.setMockInitialValues({
      'khedma_appointments':
          '[{"serviceId":"passport-renewal","officeId":"cairo","day":"${soon.toIso8601String()}","timeSlot":"10:00","confirmationCode":"482913","bookedAt":"$bookedAt","cancelledAt":"$bookedAt"}]',
    });
  }

  testWidgets('cancelled appointment (ar)', (tester) async {
    seedCancelledAppointment();
    await shoot(
      tester,
      const MyAppointmentsScreen(),
      'my_appointments_cancelled_ar',
      catalog: await services(tester),
    );
  });

  testWidgets('cancelled appointment (en)', (tester) async {
    seedCancelledAppointment();
    await shoot(
      tester,
      const MyAppointmentsScreen(),
      'my_appointments_cancelled_en',
      locale: const Locale('en'),
      catalog: await services(tester),
    );
  });

  testWidgets('catalog (en)', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await shoot(
      tester,
      const CatalogScreen(),
      'catalog_en',
      locale: const Locale('en'),
    );
  });

  testWidgets('service detail (en)', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await shoot(
      tester,
      ServiceDetailScreen(service: await firstService(tester)),
      'service_detail_en',
      locale: const Locale('en'),
    );
  });

  testWidgets('application form (en)', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await shoot(
      tester,
      ApplicationScreen(service: await firstService(tester)),
      'application_en',
      locale: const Locale('en'),
    );
  });

  testWidgets('appointment booking (en)', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await shoot(
      tester,
      AppointmentBookingScreen(service: await firstService(tester)),
      'booking_en',
      locale: const Locale('en'),
    );
  });

  testWidgets('application detail (ar)', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await shoot(
      tester,
      ApplicationDetailScreen(
        application: sampleApplication(),
        service: await firstService(tester),
      ),
      'application_detail_ar',
    );
  });

  testWidgets('application detail (en)', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await shoot(
      tester,
      ApplicationDetailScreen(
        application: sampleApplication(),
        service: await firstService(tester),
      ),
      'application_detail_en',
      locale: const Locale('en'),
    );
  });
}
