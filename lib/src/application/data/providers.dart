import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/application_repository.dart';
import '../domain/service_application.dart';
import 'local_application_repository.dart';

final applicationRepositoryProvider = Provider<ApplicationRepository>((ref) {
  return LocalApplicationRepository();
});

/// The saved draft for one service, or null when there is none.
///
/// The draft exists so a citizen can leave and come back; this is what lets
/// the screen where they start tell them they already started.
final draftProvider = FutureProvider.family<ServiceApplication?, String>((
  ref,
  serviceId,
) {
  return ref.watch(applicationRepositoryProvider).loadDraft(serviceId);
});

/// Every saved draft, for the screens that mark where the citizen left off.
final draftsProvider = FutureProvider<List<ServiceApplication>>((ref) {
  return ref.watch(applicationRepositoryProvider).listDrafts();
});
