import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The app's preferences store.
///
/// `main()` awaits `SharedPreferences.getInstance()` once and overrides this,
/// so anything that reads a stored setting can do it synchronously on the
/// first frame. Tests override it with an instance built from
/// `SharedPreferences.setMockInitialValues`, which keeps them off the platform
/// channel.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw StateError(
    'sharedPreferencesProvider must be overridden in main() or in tests',
  ),
);
