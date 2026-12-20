import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khedma/src/appointments/data/local_appointment_repository.dart';
import 'package:khedma/src/appointments/data/providers.dart';
import 'package:khedma/src/appointments/presentation/booking_screen.dart';
import 'package:khedma/src/catalog/data/fake_service_repository.dart';
import 'package:khedma/src/catalog/domain/gov_service.dart';
import 'package:khedma/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget buildSubject(GovService service, {Locale locale = const Locale('ar')}) {
  return ProviderScope(
    overrides: [
      appointmentRepositoryProvider.overrideWithValue(
        LocalAppointmentRepository(bookingLatency: Duration.zero),
      ),
    ],
    child: MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: AppointmentBookingScreen(service: service),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<GovService> firstService() async {
    final services = await FakeServiceRepository(
      latency: Duration.zero,
    ).listServices();
    return services.first;
  }

  testWidgets('a slot already booked at that office is shown as taken', (
    tester,
  ) async {
    DateTime firstWorkingDay() {
      var cursor = DateTime.now();
      while (true) {
        cursor = cursor.add(const Duration(days: 1));
        if (cursor.weekday == DateTime.friday ||
            cursor.weekday == DateTime.saturday) {
          continue;
        }
        return DateTime(cursor.year, cursor.month, cursor.day);
      }
    }

    final day = firstWorkingDay();
    SharedPreferences.setMockInitialValues({
      'khedma_appointments':
          '[{"serviceId":"national-id","officeId":"cairo","day":"${day.toIso8601String()}","timeSlot":"10:00","confirmationCode":"111222"}]',
    });
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      buildSubject((await tester.runAsync(firstService))!),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<DateTime>));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownMenuItem<DateTime>).first);
    await tester.pumpAndSettle();

    // The slot is listed but marked and not selectable.
    expect(find.text('محجوز'), findsOneWidget);
    await tester.tap(find.text('10:00'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تأكيد الحجز'));
    await tester.pumpAndSettle();
    expect(find.text('اختر اليوم والوقت'), findsOneWidget);
  });

  testWidgets('books an appointment and shows the confirmation code (ar)', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      buildSubject((await tester.runAsync(firstService))!),
    );
    await tester.pumpAndSettle();

    // Day and time are required before booking.
    await tester.tap(find.text('تأكيد الحجز'));
    await tester.pumpAndSettle();
    expect(find.text('اختر اليوم والوقت'), findsOneWidget);

    // Pick the first working day from the dropdown.
    await tester.tap(find.byType(DropdownButtonFormField<DateTime>));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownMenuItem<DateTime>).first);
    await tester.pumpAndSettle();

    // Pick the 10:00 slot.
    await tester.tap(find.text('10:00'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('تأكيد الحجز'));
    await tester.pumpAndSettle();

    expect(find.text('تم حجز موعدك'), findsOneWidget);
    expect(find.textContaining('كود التأكيد'), findsOneWidget);
    // The booking landed in the repository, too.
    final booked = (await tester.runAsync(
      LocalAppointmentRepository(
        bookingLatency: Duration.zero,
      ).listAppointments,
    ))!;
    expect(booked, hasLength(1));
    expect(booked.single.timeSlot, '10:00');
  });

  testWidgets('renders English copy in the en locale', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      buildSubject(
        (await tester.runAsync(firstService))!,
        locale: const Locale('en'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Cairo office'), findsOneWidget);
    expect(find.text('Confirm booking'), findsOneWidget);
  });
}
