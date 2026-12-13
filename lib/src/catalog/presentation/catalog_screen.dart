import 'package:flutter/material.dart';
import 'package:khedma/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/presentation/my_applications_screen.dart';
import '../../core/l10n/locale_controller.dart';
import '../../appointments/presentation/my_appointments_screen.dart';
import '../data/providers.dart';
import '../domain/gov_service.dart';
import '../domain/service_category.dart';
import 'money_format.dart';
import 'service_detail_screen.dart';

class CatalogScreen extends ConsumerWidget {
  const CatalogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final catalog = ref.watch(catalogProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.catalogTitle),
        actions: [
          const _LanguageMenu(),
          IconButton(
            icon: const Icon(Icons.event_available_outlined),
            tooltip: l10n.myAppointmentsTitle,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => const MyAppointmentsScreen(),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.assignment_outlined),
            tooltip: l10n.myApplicationsTitle,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => const MyApplicationsScreen(),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Semantics(
              textField: true,
              label: l10n.searchHint,
              child: TextField(
                decoration: InputDecoration(
                  hintText: l10n.searchHint,
                  prefixIcon: Icon(
                    Icons.search,
                    semanticLabel: l10n.searchHint,
                  ),
                  border: const OutlineInputBorder(),
                ),
                onChanged: (value) =>
                    ref.read(searchQueryProvider.notifier).state = value,
              ),
            ),
          ),
          const _CategoryFilters(),
          Expanded(
            child: catalog.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text('$error')),
              data: (services) => services.isEmpty
                  ? Center(child: Text(l10n.noResults))
                  : ListView.builder(
                      itemCount: services.length,
                      itemBuilder: (context, index) =>
                          _ServiceCard(service: services[index]),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The language switch. Khedma is Arabic-first, so this is a choice between
/// two first-class languages, not a translation toggle: both render the whole
/// shell in their own direction.
///
/// A null-valued `PopupMenuItem` never fires `onSelected` (popups treat null as
/// "dismissed"), so "follow the device" travels through a sentinel value.
class _LanguageMenu extends ConsumerWidget {
  const _LanguageMenu();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return PopupMenuButton<_LanguageChoice>(
      icon: const Icon(Icons.language),
      tooltip: l10n.languageMenuLabel,
      onSelected: (choice) {
        final locale = switch (choice) {
          _LanguageChoice.system => null,
          _LanguageChoice.arabic => const Locale('ar'),
          _LanguageChoice.english => const Locale('en'),
        };
        ref.read(localeControllerProvider.notifier).setLocale(locale);
      },
      itemBuilder: (context) => [
        PopupMenuItem<_LanguageChoice>(
          value: _LanguageChoice.system,
          child: Text(l10n.languageSystem),
        ),
        PopupMenuItem<_LanguageChoice>(
          value: _LanguageChoice.arabic,
          child: Text(l10n.languageArabic),
        ),
        PopupMenuItem<_LanguageChoice>(
          value: _LanguageChoice.english,
          child: Text(l10n.languageEnglish),
        ),
      ],
    );
  }
}

enum _LanguageChoice { system, arabic, english }

/// Category chips: "All" plus one per known category.
///
/// A horizontally scrolling row rather than a menu, because a citizen scanning
/// the catalogue should see the available groupings without opening anything.
/// Each chip is a real `FilterChip`, so its selected state is announced and its
/// tap target meets the minimum size on its own.
class _CategoryFilters extends ConsumerWidget {
  const _CategoryFilters();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selected = ref.watch(selectedCategoryProvider);
    final notifier = ref.read(selectedCategoryProvider.notifier);

    String labelFor(ServiceCategory category) => switch (category) {
      ServiceCategory.civilStatus => l10n.categoryCivilStatus,
      ServiceCategory.health => l10n.categoryHealth,
      ServiceCategory.traffic => l10n.categoryTraffic,
      ServiceCategory.business => l10n.categoryBusiness,
      ServiceCategory.realEstate => l10n.categoryRealEstate,
      ServiceCategory.social => l10n.categorySocial,
    };

    // The row sizes to its content instead of a fixed height: a chip at 2x
    // text is taller than one at 1x, and a fixed box would clip it rather than
    // let the row grow. Scrolling is horizontal, so the row still cannot widen
    // the screen.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: FilterChip(
              label: Text(l10n.categoryAll),
              selected: selected == null,
              onSelected: (_) => notifier.state = null,
            ),
          ),
          for (final category in ServiceCategory.values)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: FilterChip(
                label: Text(labelFor(category)),
                selected: selected == category,
                onSelected: (isSelected) =>
                    notifier.state = isSelected ? category : null,
              ),
            ),
        ],
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.service});

  final GovService service;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final name = service.localizedName(locale);
    final fee = formatFee(service, l10n);
    final time = l10n.daysCount(service.processingDays);

    // The whole card announces itself as one actionable item with the
    // service name, fee and duration, so a screen reader user hears
    // everything in one stop instead of walking the rows.
    void openService() => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ServiceDetailScreen(service: service),
      ),
    );

    return Semantics(
      button: true,
      label:
          '$name. ${l10n.feeLabel}: $fee. '
          '${l10n.processingTimeLabel}: $time. ${l10n.openServiceHint}',
      onTap: openService,
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: InkWell(
          // The InkWell's own semantics node would duplicate the labeled
          // card node as an unlabeled tap target.
          excludeFromSemantics: true,
          onTap: openService,
          // 48dp minimum touch target, kept generous on purpose.
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ExcludeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: Text('${l10n.feeLabel}: $fee')),
                      Expanded(
                        child: Text('${l10n.processingTimeLabel}: $time'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
