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
    this.submittedAt,
  });

  final String serviceId;
  final String fullName;
  final String nationalId;
  final String phone;
  final ApplicationStatus status;
  final String? referenceNumber;

  /// When the application was submitted; null while it is a draft.
  final DateTime? submittedAt;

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
    DateTime? Function()? submittedAt,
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
      submittedAt: submittedAt != null ? submittedAt() : this.submittedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'serviceId': serviceId,
    'fullName': fullName,
    'nationalId': nationalId,
    'phone': phone,
    'status': status.name,
    if (referenceNumber != null) 'referenceNumber': referenceNumber,
    if (submittedAt != null) 'submittedAt': submittedAt!.toIso8601String(),
  };

  factory ServiceApplication.fromJson(Map<String, dynamic> json) {
    return ServiceApplication(
      serviceId: json['serviceId'] as String,
      fullName: json['fullName'] as String? ?? '',
      nationalId: json['nationalId'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      status: ApplicationStatus.values.byName(json['status'] as String),
      referenceNumber: json['referenceNumber'] as String?,
      submittedAt: json['submittedAt'] == null
          ? null
          : DateTime.parse(json['submittedAt'] as String),
    );
  }
}
