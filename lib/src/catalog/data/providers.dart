import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/gov_service.dart';
import '../domain/service_category.dart';
import '../domain/service_repository.dart';
import 'fake_service_repository.dart';
import 'recent_services_store.dart';

final serviceRepositoryProvider = Provider<ServiceRepository>((ref) {
  return FakeServiceRepository();
});

/// The current search query typed by the user.
final searchQueryProvider = StateProvider<String>((ref) => '');

/// The category chip in force, or null for every category.
final selectedCategoryProvider = StateProvider<ServiceCategory?>((ref) => null);

/// The catalog as displayed: searched, then narrowed to the chosen category.
///
/// Filtering happens here rather than in the repository because the two
/// filters compose in the UI: a citizen who searched for a service and then
/// taps a category expects the intersection, and the repository knows nothing
/// about chips.
final catalogProvider = FutureProvider<List<GovService>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  final category = ref.watch(selectedCategoryProvider);
  final repository = ref.watch(serviceRepositoryProvider);
  final services = await repository.search(query);
  if (category == null) return services;
  return services
      .where((service) => service.category == category.key)
      .toList(growable: false);
});

final recentServicesStoreProvider = Provider<RecentServicesStore>((ref) {
  return RecentServicesStore();
});

/// The services the citizen opened most recently, newest first.
final recentServiceIdsProvider = FutureProvider<List<String>>((ref) {
  return ref.watch(recentServicesStoreProvider).read();
});
