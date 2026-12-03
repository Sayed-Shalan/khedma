import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/application_repository.dart';
import 'local_application_repository.dart';

final applicationRepositoryProvider = Provider<ApplicationRepository>((ref) {
  return LocalApplicationRepository();
});
