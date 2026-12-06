import 'package:flutter_test/flutter_test.dart';
import 'package:khedma/src/appointments/data/local_appointment_repository.dart';
import 'package:khedma/src/appointments/domain/service_appointment.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  ServiceAppointment appointment({String serviceId = 'national-id'}) {
    return ServiceAppointment(
      serviceId: serviceId,
      officeId: 'cairo',
      day: DateTime(2026, 12, 8),
      timeSlot: '10:00',
    );
  }

  test('book assigns a confirmation code and persists newest first', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = LocalAppointmentRepository(
      bookingLatency: Duration.zero,
    );

    final first = await repository.book(appointment());
    await repository.book(appointment(serviceId: 'passport'));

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
}
