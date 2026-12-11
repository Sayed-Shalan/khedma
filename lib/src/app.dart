import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khedma/l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'catalog/presentation/catalog_screen.dart';
import 'core/l10n/locale_controller.dart';

/// Khedma is Arabic-first: Arabic is the default locale and English the
/// secondary one, so RTL is the baseline layout, not an adaptation.
class KhedmaApp extends ConsumerWidget {
  const KhedmaApp({super.key, this.localeOverride});

  /// Pins the language for a test. Null means "use the citizen's stored
  /// choice, or the device's if they have not chosen".
  final Locale? localeOverride;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chosen = ref.watch(localeControllerProvider);
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      locale: localeOverride ?? chosen,
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // Arabic is the fallback for anything that is not English: the app
      // assumes an Arabic-speaking user unless they asked for English.
      localeResolutionCallback: (deviceLocale, supported) {
        if (deviceLocale?.languageCode == 'en') return const Locale('en');
        return const Locale('ar');
      },
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00695C)),
        useMaterial3: true,
      ),
      home: const CatalogScreen(),
    );
  }
}
