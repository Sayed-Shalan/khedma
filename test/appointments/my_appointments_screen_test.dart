import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khedma/src/appointments/domain/service_appointment.dart';
import 'package:khedma/src/appointments/data/local_appointment_repository.dart';
import 'package:khedma/src/appointments/presentation/my_appointments_screen.dart';
import 'package:khedma/src/catalog/data/fake_service_repository.dart';
import 'package:khedma/src/catalog/data/providers.dart';
import 'package:khedma/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget buildSubject({Locale locale = const Locale('ar')}) {
  return ProviderScope(
    overrides: [
      serviceRepositoryProvider.overrideWithValue(
        FakeServiceRepository(latency: Duration.zero),
      ),
    ],
    child: MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const MyAppointmentsScreen(),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('shows the empty state when nothing is booked', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();
    expect(find.text('لا توجد مواعيد محجوزة بعد'), findsOneWidget);
  });

  testWidgets('lists upcoming before past with the confirmation code', (
    tester,
  ) async {
    final today = DateTime.now();
    final future = today.add(const Duration(days: 3));
    final past = today.subtract(const Duration(days: 5));
    SharedPreferences.setMockInitialValues({
      'khedma_appointments':
          '['
          '{"serviceId":"passport-renewal","officeId":"giza","day":"${past.toIso8601String()}","timeSlot":"11:00","confirmationCode":"111222"},'
          '{"serviceId":"passport-renewal","officeId":"cairo","day":"${future.toIso8601String()}","timeSlot":"09:00","confirmationCode":"333444"}'
          ']',
    });
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(find.text('المواعيد القادمة'), findsOneWidget);
    expect(find.text('مواعيد سابقة'), findsOneWidget);
    expect(find.textContaining('333444'), findsOneWidget);
    expect(find.textContaining('111222'), findsOneWidget);
    // The upcoming appointment is rendered above the past one.
    expect(
      tester.getTopLeft(find.textContaining('333444')).dy,
      lessThan(tester.getTopLeft(find.textContaining('111222')).dy),
    );
    expect(find.textContaining('مكتب القاهرة'), findsOneWidget);
    // The service name comes from the catalog, not the raw id.
    expect(find.text('تجديد جواز السفر'), findsNWidgets(2));
  });

  testWidgets('cancelling an upcoming appointment moves it to the cancelled '
      'section after confirmation', (tester) async {
    final soon = DateTime.now().add(const Duration(days: 2));
    SharedPreferences.setMockInitialValues({
      'khedma_appointments':
          '[{"serviceId":"passport-renewal","officeId":"cairo","day":"${soon.toIso8601String()}","timeSlot":"10:00","confirmationCode":"482913"}]',
    });
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    await tester.tap(find.text('إلغاء الموعد'));
    await tester.pumpAndSettle();
    expect(find.text('إلغاء الموعد؟'), findsOneWidget);

    // Backing out leaves the appointment alone.
    await tester.tap(find.text('احتفظ بالموعد'));
    await tester.pumpAndSettle();
    expect(find.text('المواعيد القادمة'), findsOneWidget);

    await tester.tap(find.text('إلغاء الموعد'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('نعم، ألغِ الموعد'));
    await tester.pumpAndSettle();

    expect(find.text('مواعيد ملغاة'), findsOneWidget);
    expect(find.text('ملغى'), findsOneWidget);
    expect(find.text('المواعيد القادمة'), findsNothing);

    final stored = await LocalAppointmentRepository(
      bookingLatency: Duration.zero,
    ).listAppointments();
    expect(stored.single.isCancelled, isTrue);
  });

  testWidgets('a cancelled appointment offers to take its slot back', (
    tester,
  ) async {
    // A day inside the booking window, so the form can pre-select it.
    var day = DateTime.now().add(const Duration(days: 1));
    while (day.weekday == DateTime.friday || day.weekday == DateTime.saturday) {
      day = day.add(const Duration(days: 1));
    }
    final bookedDay = DateTime(day.year, day.month, day.day);
    SharedPreferences.setMockInitialValues({
      'khedma_appointments': jsonEncode([
        ServiceAppointment(
          serviceId: 'national-id',
          officeId: 'cairo',
          day: bookedDay,
          timeSlot: '10:00',
          confirmationCode: '111111',
          bookedAt: DateTime.now(),
          cancelledAt: DateTime.now(),
        ).toJson(),
      ]),
    });

    await tester.pumpWidget(buildSubject(locale: const Locale('en')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Book this slot again'));
    await tester.pumpAndSettle();

    // The form opens at the same office, day and hour, so the citizen is not
    // asked to find them again.
    expect(find.text('National ID issuance'), findsOneWidget);
    expect(find.text('10:00'), findsOneWidget);
    expect(
      find.descendant(
        of: find.widgetWithText(ListTile, '10:00'),
        matching: find.byIcon(Icons.check_circle),
      ),
      findsOneWidget,
    );
  });

  testWidgets('cancelling asks why and the card keeps the answer', (
    tester,
  ) async {
    var day = DateTime.now().add(const Duration(days: 1));
    while (day.weekday == DateTime.friday || day.weekday == DateTime.saturday) {
      day = day.add(const Duration(days: 1));
    }
    SharedPreferences.setMockInitialValues({
      'khedma_appointments': jsonEncode([
        ServiceAppointment(
          serviceId: 'national-id',
          officeId: 'cairo',
          day: DateTime(day.year, day.month, day.day),
          timeSlot: '10:00',
          confirmationCode: '111111',
          bookedAt: DateTime.now(),
        ).toJson(),
      ]),
    });

    await tester.pumpWidget(buildSubject(locale: const Locale('en')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cancel appointment'));
    await tester.pumpAndSettle();

    // The dialog asks, and the answer is a choice rather than a free-text
    // field the citizen has to fill in.
    expect(find.text('Why are you cancelling?'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'I cannot attend'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Yes, cancel it'));
    await tester.pumpAndSettle();

    expect(find.text('Reason: I cannot attend'), findsOneWidget);
    final stored = await LocalAppointmentRepository(
      bookingLatency: Duration.zero,
    ).listAppointments();
    expect(stored.single.cancellationReason, 'cannotAttend');
  });

  testWidgets('renders English copy in the en locale', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(buildSubject(locale: const Locale('en')));
    await tester.pumpAndSettle();
    expect(find.text('No appointments booked yet'), findsOneWidget);
    expect(find.text('My appointments'), findsOneWidget);
  });

  test('time slots and offices stay in the documented order', () {
    expect(ServiceAppointment.timeSlots.first, '09:00');
    expect(ServiceAppointment.timeSlots.last, '13:00');
    expect(ServiceAppointment.officeIds, contains('cairo'));
  });
}
