import 'service_appointment.dart';

/// Where appointments live. The local implementation simulates the booking
/// call; a remote implementation swaps in behind this interface.
abstract interface class AppointmentRepository {
  /// Booked appointments, newest booking first.
  Future<List<ServiceAppointment>> listAppointments();

  /// Books the appointment and returns it with its confirmation code.
  Future<ServiceAppointment> book(ServiceAppointment appointment);

  /// Cancels the appointment identified by its confirmation code, recording
  /// why when the citizen said. Returns the cancelled appointment, or null
  /// when no appointment carries that code.
  Future<ServiceAppointment?> cancel(String confirmationCode, {String? reason});
}

/// Thrown when the chosen office, day and slot already has an appointment.
class SlotAlreadyBookedException implements Exception {
  const SlotAlreadyBookedException();

  @override
  String toString() => 'SlotAlreadyBookedException';
}
