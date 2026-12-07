import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/appointment_repository.dart';
import '../domain/service_appointment.dart';
import 'local_appointment_repository.dart';

final appointmentRepositoryProvider = Provider<AppointmentRepository>(
  (ref) => LocalAppointmentRepository(),
);

/// The citizen's booked appointments, newest first.
final appointmentsProvider = FutureProvider<List<ServiceAppointment>>((ref) {
  return ref.watch(appointmentRepositoryProvider).listAppointments();
});
