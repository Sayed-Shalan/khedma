import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/gov_service.dart';
import '../domain/service_repository.dart';
import 'fake_service_repository.dart';

final serviceRepositoryProvider = Provider<ServiceRepository>((ref) {
  return FakeServiceRepository();
});

/// The current search query typed by the user.
final searchQueryProvider = StateProvider<String>((ref) => '');

/// The catalog as displayed: searched, or full when the query is empty.
final catalogProvider = FutureProvider<List<GovService>>((ref) {
  final query = ref.watch(searchQueryProvider);
  final repository = ref.watch(serviceRepositoryProvider);
  return repository.search(query);
});
