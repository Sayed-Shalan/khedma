/// An appointment at a government office, booked for a service.
///
/// The citizen shows up with the confirmation code; [day] is date-only
/// (time-of-day lives in [timeSlot]).
final class ServiceAppointment {
  const ServiceAppointment({
    required this.serviceId,
    required this.officeId,
    required this.day,
    required this.timeSlot,
    this.confirmationCode,
    this.bookedAt,
    this.cancelledAt,
  });

  final String serviceId;

  /// Stable office identifier (cairo / giza / alexandria); the UI localizes
  /// the display name so stored data survives a language switch.
  final String officeId;
  final DateTime day;

  /// Start of the slot, HH:mm (government offices run 09:00-14:00).
  final String timeSlot;
  final String? confirmationCode;
  final DateTime? bookedAt;

  /// When the citizen cancelled; null while the appointment stands.
  final DateTime? cancelledAt;

  bool get isCancelled => cancelledAt != null;

  static const officeIds = ['cairo', 'giza', 'alexandria'];
  static const timeSlots = ['09:00', '10:00', '11:00', '12:00', '13:00'];

  ServiceAppointment copyWith({
    String? Function()? confirmationCode,
    DateTime? Function()? bookedAt,
    DateTime? Function()? cancelledAt,
  }) {
    return ServiceAppointment(
      serviceId: serviceId,
      officeId: officeId,
      day: day,
      timeSlot: timeSlot,
      confirmationCode: confirmationCode != null
          ? confirmationCode()
          : this.confirmationCode,
      bookedAt: bookedAt != null ? bookedAt() : this.bookedAt,
      cancelledAt: cancelledAt != null ? cancelledAt() : this.cancelledAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'serviceId': serviceId,
    'officeId': officeId,
    'day': day.toIso8601String(),
    'timeSlot': timeSlot,
    if (confirmationCode != null) 'confirmationCode': confirmationCode,
    if (bookedAt != null) 'bookedAt': bookedAt!.toIso8601String(),
    if (cancelledAt != null) 'cancelledAt': cancelledAt!.toIso8601String(),
  };

  factory ServiceAppointment.fromJson(Map<String, dynamic> json) {
    return ServiceAppointment(
      serviceId: json['serviceId'] as String,
      officeId: json['officeId'] as String,
      day: DateTime.parse(json['day'] as String),
      timeSlot: json['timeSlot'] as String,
      confirmationCode: json['confirmationCode'] as String?,
      bookedAt: json['bookedAt'] == null
          ? null
          : DateTime.parse(json['bookedAt'] as String),
      cancelledAt: json['cancelledAt'] == null
          ? null
          : DateTime.parse(json['cancelledAt'] as String),
    );
  }
}
