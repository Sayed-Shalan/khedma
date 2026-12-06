import 'service_appointment.dart';

/// Where appointments live. The local implementation simulates the booking
/// call; a remote implementation swaps in behind this interface.
abstract interface class AppointmentRepository {
  /// Booked appointments, newest booking first.
  Future<List<ServiceAppointment>> listAppointments();

  /// Books the appointment and returns it with its confirmation code.
  Future<ServiceAppointment> book(ServiceAppointment appointment);
}
