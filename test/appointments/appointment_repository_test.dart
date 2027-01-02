import 'dart:math';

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

  test('cancelling records the reason when the citizen gives one', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = LocalAppointmentRepository(
      bookingLatency: Duration.zero,
    );
    final booked = await repository.book(appointment());

    final cancelled = await repository.cancel(
      booked.confirmationCode!,
      reason: 'changedPlan',
    );

    expect(cancelled?.cancellationReason, 'changedPlan');
    // The code is stored, not the words, so a language switch reads right.
    final listed = await repository.listAppointments();
    expect(listed.single.cancellationReason, 'changedPlan');
  });

  test('a cancellation with no reason keeps it null', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = LocalAppointmentRepository(
      bookingLatency: Duration.zero,
    );
    final booked = await repository.book(appointment());

    final cancelled = await repository.cancel(booked.confirmationCode!);

    expect(cancelled?.cancellationReason, isNull);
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

  test('a cancelled appointment frees its slot again', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = LocalAppointmentRepository(
      bookingLatency: Duration.zero,
    );
    final booked = await repository.book(appointment());
    await repository.cancel(booked.confirmationCode!);

    // Cancelling used to leave the seat held, so the citizen could never book
    // the slot they had just given up.
    final rebooked = await repository.book(appointment());
    expect(rebooked.confirmationCode, isNotNull);
    expect(rebooked.isCancelled, isFalse);
    final listed = await repository.listAppointments();
    expect(listed, hasLength(2));
    expect(listed.where((a) => !a.isCancelled), hasLength(1));
  });

  test('a live appointment still holds its slot', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = LocalAppointmentRepository(
      bookingLatency: Duration.zero,
    );
    await repository.book(appointment());

    await expectLater(
      repository.book(appointment()),
      throwsA(isA<SlotAlreadyBookedException>()),
    );
  });

  test('slotIsTaken ignores a cancelled appointment', () {
    final day = DateTime(2026, 12, 8);
    final held = ServiceAppointment(
      serviceId: 'national-id',
      officeId: 'cairo',
      day: day,
      timeSlot: '10:00',
    );
    final cancelled = ServiceAppointment(
      serviceId: 'passport',
      officeId: 'giza',
      day: day,
      timeSlot: '10:00',
      cancelledAt: DateTime(2026, 12, 7),
    );

    expect(
      slotIsTaken([held], officeId: 'cairo', day: day, slot: '10:00'),
      isTrue,
    );
    expect(
      slotIsTaken([held], officeId: 'cairo', day: day, slot: '11:00'),
      isFalse,
    );
    expect(
      slotIsTaken([cancelled], officeId: 'giza', day: day, slot: '10:00'),
      isFalse,
    );
  });

  test('confirmation codes do not repeat', () async {
    SharedPreferences.setMockInitialValues({});
    // A random source that keeps returning the same value would hand out the
    // same code twice; the repository has to notice and pick another one.
    final repository = LocalAppointmentRepository(
      bookingLatency: Duration.zero,
      random: _StuckRandom(),
    );

    final first = await repository.book(appointment(timeSlot: '09:00'));
    final second = await repository.book(appointment(timeSlot: '10:00'));

    expect(first.confirmationCode, '100000');
    expect(second.confirmationCode, isNot(first.confirmationCode));
  });
}

/// Returns 0 once and then counts up, which reproduces a collision on the
/// first attempt of the second booking.
class _StuckRandom implements Random {
  int _calls = 0;

  @override
  int nextInt(int max) => _calls++ < 2 ? 0 : (_calls - 2) % max;

  @override
  bool nextBool() => false;

  @override
  double nextDouble() => 0;
}
