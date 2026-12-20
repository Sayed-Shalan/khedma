import 'package:flutter_test/flutter_test.dart';
import 'package:khedma/src/appointments/data/local_appointment_repository.dart';
import 'package:khedma/src/appointments/domain/appointment_repository.dart';
import 'package:khedma/src/appointments/domain/service_appointment.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  ServiceAppointment appointment({
    String serviceId = 'national-id',
    String timeSlot = '10:00',
  }) {
    return ServiceAppointment(
      serviceId: serviceId,
      officeId: 'cairo',
      day: DateTime(2026, 12, 8),
      timeSlot: timeSlot,
    );
  }

  test('book assigns a confirmation code and persists newest first', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = LocalAppointmentRepository(
      bookingLatency: Duration.zero,
    );

    final first = await repository.book(appointment());
    await repository.book(
      appointment(serviceId: 'passport', timeSlot: '11:00'),
    );

    expect(first.confirmationCode, isNotNull);
    expect(first.confirmationCode, hasLength(6));
    expect(first.bookedAt, isNotNull);

    // A fresh instance reads what the first one wrote (SharedPreferences).
    final listed = await LocalAppointmentRepository(
      bookingLatency: Duration.zero,
    ).listAppointments();
    expect(listed, hasLength(2));
    expect(listed.first.serviceId, 'passport');
    expect(listed.last.serviceId, 'national-id');
    expect(listed.last.officeId, 'cairo');
    expect(listed.last.timeSlot, '10:00');
  });

  test('cancel marks the appointment and keeps it in the list', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = LocalAppointmentRepository(
      bookingLatency: Duration.zero,
    );
    final booked = await repository.book(appointment());

    final cancelled = await repository.cancel(booked.confirmationCode!);
    expect(cancelled, isNotNull);
    expect(cancelled!.isCancelled, isTrue);

    final listed = await repository.listAppointments();
    expect(listed, hasLength(1));
    expect(listed.single.cancelledAt, isNotNull);
    expect(listed.single.confirmationCode, booked.confirmationCode);
  });

  test('cancelling an unknown code changes nothing', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = LocalAppointmentRepository(
      bookingLatency: Duration.zero,
    );
    await repository.book(appointment());

    expect(await repository.cancel('000000'), isNull);
    final listed = await repository.listAppointments();
    expect(listed.single.isCancelled, isFalse);
  });

  test('a corrupted store reads as empty instead of throwing', () async {
    SharedPreferences.setMockInitialValues({'khedma_appointments': '{nope'});
    final repository = LocalAppointmentRepository(
      bookingLatency: Duration.zero,
    );
    expect(await repository.listAppointments(), isEmpty);
    // And the store recovers for the next booking.
    await repository.book(appointment());
    expect(await repository.listAppointments(), hasLength(1));
  });

  test(
    'refuses a second appointment for the same office, day and slot',
    () async {
      SharedPreferences.setMockInitialValues({});
      final repository = LocalAppointmentRepository(
        bookingLatency: Duration.zero,
      );
      final day = DateTime(2026, 12, 21);
      final first = ServiceAppointment(
        serviceId: 'passport-renewal',
        officeId: 'cairo',
        day: day,
        timeSlot: '10:00',
      );
      await repository.book(first);

      await expectLater(
        repository.book(
          ServiceAppointment(
            serviceId: 'national-id',
            officeId: 'cairo',
            day: day,
            timeSlot: '10:00',
          ),
        ),
        throwsA(isA<SlotAlreadyBookedException>()),
      );
      expect(await repository.listAppointments(), hasLength(1));
    },
  );

  test('the same slot at another office or another day is free', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = LocalAppointmentRepository(
      bookingLatency: Duration.zero,
    );
    final day = DateTime(2026, 12, 21);
    await repository.book(
      ServiceAppointment(
        serviceId: 'passport-renewal',
        officeId: 'cairo',
        day: day,
        timeSlot: '10:00',
      ),
    );

    await repository.book(
      ServiceAppointment(
        serviceId: 'passport-renewal',
        officeId: 'giza',
        day: day,
        timeSlot: '10:00',
      ),
    );
    await repository.book(
      ServiceAppointment(
        serviceId: 'passport-renewal',
        officeId: 'cairo',
        day: DateTime(2026, 12, 22),
        timeSlot: '10:00',
      ),
    );

    expect(await repository.listAppointments(), hasLength(3));
  });
}
