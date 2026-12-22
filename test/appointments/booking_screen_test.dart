import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khedma/l10n/app_localizations.dart';
import 'package:khedma/src/appointments/data/local_appointment_repository.dart';
import 'package:khedma/src/appointments/data/providers.dart';
import 'package:khedma/src/appointments/domain/service_appointment.dart';
import 'package:khedma/src/appointments/presentation/booking_screen.dart';
import 'package:khedma/src/catalog/domain/gov_service.dart';
import 'package:khedma/src/core/format/app_date_format.dart';
import 'package:shared_preferences/shared_preferences.dart';

const service = GovService(
  id: 'national-id',
  category: 'identity',
  nameAr: 'بطاقة الرقم القومي',
  nameEn: 'National ID card',
  descriptionAr: 'إصدار أو تجديد بطاقة الرقم القومي',
  descriptionEn: 'Issue or renew a national ID card',
  feeMinor: 5000,
  processingDays: 7,
  requiredDocumentsAr: ['بطاقة قديمة'],
  requiredDocumentsEn: ['Old card'],
);

/// The next day the office is open, worked out the same way the screen does
/// it, so the test selects a day the dropdown actually offers.
DateTime nextWorkingDay() {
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget subject() {
    return ProviderScope(
      overrides: [
        appointmentRepositoryProvider.overrideWithValue(
          LocalAppointmentRepository(bookingLatency: Duration.zero),
        ),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const AppointmentBookingScreen(service: service),
      ),
    );
  }

  testWidgets('a cancelled appointment gives its slot back', (tester) async {
    final day = nextWorkingDay();
    SharedPreferences.setMockInitialValues({
      'khedma_appointments': jsonEncode([
        ServiceAppointment(
          serviceId: 'passport',
          officeId: 'cairo',
          day: day,
          timeSlot: '10:00',
          confirmationCode: '111111',
          bookedAt: DateTime.now(),
          cancelledAt: DateTime.now(),
        ).toJson(),
        ServiceAppointment(
          serviceId: 'passport',
          officeId: 'cairo',
          day: day,
          timeSlot: '11:00',
          confirmationCode: '222222',
          bookedAt: DateTime.now(),
        ).toJson(),
      ]),
    });

    await tester.pumpWidget(subject());
    await tester.pumpAndSettle();

    // Pick the day that holds both appointments.
    await tester.tap(find.byType(DropdownButtonFormField<DateTime>));
    await tester.pumpAndSettle();
    final dayLabel = formatDate(day, 'en', withWeekday: true);
    await tester.tap(find.text(dayLabel).last);
    await tester.pumpAndSettle();

    ListTile slotTile(String slot) =>
        tester.widget<ListTile>(find.widgetWithText(ListTile, slot));

    // The cancelled appointment no longer holds 10:00, so it is selectable;
    // the live one still holds 11:00.
    expect(slotTile('10:00').enabled, isTrue);
    expect(slotTile('11:00').enabled, isFalse);
    expect(find.text('Taken'), findsOneWidget);

    await tester.tap(find.text('10:00'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.widgetWithText(ListTile, '10:00'),
        matching: find.byIcon(Icons.check_circle),
      ),
      findsOneWidget,
    );

    // And it really books: the confirmation code is the proof, not a snackbar.
    // The button sits below the slot list, so scroll it into view first.
    await tester.dragUntilVisible(
      find.text('Confirm booking'),
      find.byType(ListView),
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm booking'));
    await tester.pumpAndSettle();

    expect(find.text('Your appointment is booked'), findsOneWidget);
    final listed = await LocalAppointmentRepository(
      bookingLatency: Duration.zero,
    ).listAppointments();
    expect(listed.where((a) => !a.isCancelled), hasLength(2));
    expect(
      listed.where((a) => !a.isCancelled && a.timeSlot == '10:00'),
      hasLength(1),
    );
  });
}
