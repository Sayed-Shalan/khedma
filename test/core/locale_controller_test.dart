import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khedma/src/core/l10n/locale_controller.dart';
import 'package:khedma/src/core/prefs/prefs_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  ProviderContainer makeContainer() {
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('with nothing stored, the device decides', () {
    expect(makeContainer().read(localeControllerProvider), isNull);
  });

  test(
    'a stored choice is read on the first build, with no async hop',
    () async {
      await prefs.setString(LocaleController.prefsKey, 'en');

      expect(
        makeContainer().read(localeControllerProvider),
        const Locale('en'),
      );
    },
  );

  test('choosing a language persists it and updates the app', () async {
    final subject = makeContainer();

    await subject
        .read(localeControllerProvider.notifier)
        .setLocale(const Locale('en'));

    expect(subject.read(localeControllerProvider), const Locale('en'));
    expect(prefs.getString(LocaleController.prefsKey), 'en');
  });

  test('returning to the device default clears the stored choice', () async {
    await prefs.setString(LocaleController.prefsKey, 'ar');
    final subject = makeContainer();

    await subject.read(localeControllerProvider.notifier).setLocale(null);

    expect(subject.read(localeControllerProvider), isNull);
    expect(prefs.containsKey(LocaleController.prefsKey), isFalse);
  });

  test('an unknown stored value falls back to the device default', () async {
    await prefs.setString(LocaleController.prefsKey, 'fr');

    expect(makeContainer().read(localeControllerProvider), isNull);
  });
}
