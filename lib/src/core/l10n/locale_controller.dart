import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../prefs/prefs_providers.dart';

/// The language the citizen picked, or null when they have not picked one and
/// the device decides.
///
/// The stored choice is read synchronously in [build], because
/// [SharedPreferences] has already been loaded before the first frame. An
/// async read here would render the app in the wrong language for a moment and
/// then flip it, which is worse than a slower start.
class LocaleController extends Notifier<Locale?> {
  /// Shared with the rest of the app's preferences: one store, one key space.
  static const prefsKey = 'khedma_locale';

  @override
  Locale? build() {
    final stored = ref.read(sharedPreferencesProvider).getString(prefsKey);
    return switch (stored) {
      'ar' => const Locale('ar'),
      'en' => const Locale('en'),
      _ => null,
    };
  }

  /// Persists the choice, then updates the UI. Passing null clears the stored
  /// value so the app follows the device again.
  Future<void> setLocale(Locale? locale) async {
    final prefs = ref.read(sharedPreferencesProvider);
    if (locale == null) {
      await prefs.remove(prefsKey);
    } else {
      await prefs.setString(prefsKey, locale.languageCode);
    }
    state = locale;
  }
}

final localeControllerProvider = NotifierProvider<LocaleController, Locale?>(
  LocaleController.new,
);
