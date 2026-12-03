import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/application_repository.dart';
import '../domain/service_application.dart';

/// Stores drafts on-device and simulates submission.
///
/// The submission path sits behind the same interface a remote
/// implementation would use, with latency and a generated reference number,
/// so the UI code is the code a real backend would drive.
class LocalApplicationRepository implements ApplicationRepository {
  LocalApplicationRepository({
    this.submissionLatency = const Duration(milliseconds: 400),
  });

  final Duration submissionLatency;

  static String _draftKey(String serviceId) => 'khedma_draft_$serviceId';

  @override
  Future<ServiceApplication?> loadDraft(String serviceId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_draftKey(serviceId));
    if (raw == null) return null;
    try {
      return ServiceApplication.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } on FormatException {
      // A corrupted draft must not block a fresh application.
      await prefs.remove(_draftKey(serviceId));
      return null;
    }
  }

  @override
  Future<void> saveDraft(ServiceApplication draft) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _draftKey(draft.serviceId),
      jsonEncode(draft.toJson()),
    );
  }

  @override
  Future<ServiceApplication> submit(ServiceApplication application) async {
    await Future<void>.delayed(submissionLatency);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_draftKey(application.serviceId));
    final submitted = application.copyWith(
      status: ApplicationStatus.submitted,
      referenceNumber: () => _generateReference(),
    );
    return submitted;
  }

  /// Reference numbers are date-based and random-tailed, matching the
  /// shape citizens see on real Egyptian government receipts.
  String _generateReference() {
    final now = DateTime.now();
    final date =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
    final tail = (100000 + (now.microsecondsSinceEpoch % 900000)).toString();
    return '$date-$tail';
  }
}
