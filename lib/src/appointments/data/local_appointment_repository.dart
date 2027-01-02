import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/appointment_repository.dart';
import '../domain/service_appointment.dart';

/// Stores booked appointments on-device.
///
/// Booking sits behind the same interface a remote implementation would
/// use, with latency and a generated confirmation code, so the UI code is
/// the code a real backend would drive.
class LocalAppointmentRepository implements AppointmentRepository {
  LocalAppointmentRepository({
    this.bookingLatency = const Duration(milliseconds: 400),
    Random? random,
  }) : _random = random ?? Random();

  final Duration bookingLatency;
  final Random _random;

  static const _key = 'khedma_appointments';

  @override
  Future<List<ServiceAppointment>> listAppointments() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return [
        for (final entry in list)
          ServiceAppointment.fromJson(entry as Map<String, dynamic>),
      ];
    } on FormatException {
      // A corrupted store must not block new bookings.
      await prefs.remove(_key);
      return const [];
    }
  }

  @override
  Future<ServiceAppointment> book(ServiceAppointment appointment) async {
    await Future<void>.delayed(bookingLatency);
    final existing = await listAppointments();
    // One slot is one seat at that office on that day. Without this the app
    // would happily hand out two confirmation codes for the same seat, and
    // the citizen would find out at the door. A cancelled appointment does not
    // hold its seat, so its slot can be booked again.
    if (slotIsTaken(
      existing,
      officeId: appointment.officeId,
      day: appointment.day,
      slot: appointment.timeSlot,
    )) {
      throw const SlotAlreadyBookedException();
    }
    final booked = appointment.copyWith(
      confirmationCode: () => _generateCode(existing),
      bookedAt: () => DateTime.now(),
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode([booked.toJson(), for (final a in existing) a.toJson()]),
    );
    return booked;
  }

  @override
  Future<ServiceAppointment?> cancel(
    String confirmationCode, {
    String? reason,
  }) async {
    final appointments = await listAppointments();
    final index = appointments.indexWhere(
      (a) => a.confirmationCode == confirmationCode,
    );
    if (index == -1) return null;
    final cancelled = appointments[index].copyWith(
      cancelledAt: () => DateTime.now(),
      cancellationReason: () => reason,
    );
    final updated = [...appointments];
    updated[index] = cancelled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode([for (final a in updated) a.toJson()]),
    );
    return cancelled;
  }

  /// Six-digit confirmation code, shown at the office door.
  ///
  /// Unique within the store: the code is the only handle [cancel] has, so a
  /// repeated code would cancel whichever appointment happens to be found
  /// first, which may not be the citizen's own.
  String _generateCode(List<ServiceAppointment> existing) {
    final taken = {
      for (final a in existing)
        if (a.confirmationCode != null) a.confirmationCode!,
    };
    for (var attempt = 0; attempt < 32; attempt++) {
      final code = (_random.nextInt(900000) + 100000).toString();
      if (!taken.contains(code)) return code;
    }
    throw StateError('Could not generate an unused confirmation code');
  }
}
