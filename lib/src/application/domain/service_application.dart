/// A citizen's application for a government service.
///
/// Applications are drafts until submitted; a submitted one gets a
/// reference number the citizen uses for follow-up.
enum ApplicationStatus { draft, submitted }

final class ServiceApplication {
  const ServiceApplication({
    required this.serviceId,
    required this.fullName,
    required this.nationalId,
    required this.phone,
    required this.status,
    this.referenceNumber,
  });

  final String serviceId;
  final String fullName;
  final String nationalId;
  final String phone;
  final ApplicationStatus status;
  final String? referenceNumber;

  /// Egyptian national ID: 14 digits.
  static final nationalIdPattern = RegExp(r'^\d{14}$');

  /// Egyptian mobile number: 11 digits starting with 01.
  static final phonePattern = RegExp(r'^01\d{9}$');

  ServiceApplication copyWith({
    String? fullName,
    String? nationalId,
    String? phone,
    ApplicationStatus? status,
    String? Function()? referenceNumber,
  }) {
    return ServiceApplication(
      serviceId: serviceId,
      fullName: fullName ?? this.fullName,
      nationalId: nationalId ?? this.nationalId,
      phone: phone ?? this.phone,
      status: status ?? this.status,
      referenceNumber: referenceNumber != null
          ? referenceNumber()
          : this.referenceNumber,
    );
  }

  Map<String, dynamic> toJson() => {
    'serviceId': serviceId,
    'fullName': fullName,
    'nationalId': nationalId,
    'phone': phone,
    'status': status.name,
    if (referenceNumber != null) 'referenceNumber': referenceNumber,
  };

  factory ServiceApplication.fromJson(Map<String, dynamic> json) {
    return ServiceApplication(
      serviceId: json['serviceId'] as String,
      fullName: json['fullName'] as String? ?? '',
      nationalId: json['nationalId'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      status: ApplicationStatus.values.byName(json['status'] as String),
      referenceNumber: json['referenceNumber'] as String?,
    );
  }
}
