import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khedma/l10n/app_localizations.dart';

import '../../application/data/providers.dart';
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
    final hasFilters =
        ref.watch(searchQueryProvider).isNotEmpty ||
        ref.watch(selectedCategoryProvider) != null;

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
          const _RecentServices(),
          const _SearchField(),
          const _CategoryFilters(),
          Expanded(
            child: catalog.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text('$error')),
              data: (services) => services.isEmpty
                  ? _EmptyResults(hasFilters: hasFilters)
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

/// The services the citizen opened recently, as a row of chips.
///
/// Hidden until there is something to show: an empty strip above the search
/// field would be noise on a first visit.
class _RecentServices extends ConsumerWidget {
  const _RecentServices();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ids = ref.watch(recentServiceIdsProvider).valueOrNull ?? const [];
    final catalog = ref.watch(catalogProvider).valueOrNull ?? const [];
    final recent = [
      for (final id in ids)
        for (final service in catalog)
          if (service.id == id) service,
    ];
    if (recent.isEmpty) return const SizedBox.shrink();
    final locale = Localizations.localeOf(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.recentlyViewed, style: theme.textTheme.labelLarge),
          const SizedBox(height: 4),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final service in recent)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ActionChip(
                      label: Text(service.localizedName(locale)),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ServiceDetailScreen(service: service),
                        ),
                      ),
                    ),
                  ),
              ],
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

/// The search field, with its text owned by the widget and its value mirrored
/// into a provider. The controller is what lets "clear filters" empty the box:
/// a field driven only by `onChanged` has no way to be cleared from outside.
class _SearchField extends ConsumerStatefulWidget {
  const _SearchField();

  @override
  ConsumerState<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends ConsumerState<_SearchField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen<String>(searchQueryProvider, (previous, next) {
      if (next.isEmpty && _controller.text.isNotEmpty) {
        _controller.clear();
      }
    });
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Semantics(
        textField: true,
        label: l10n.searchHint,
        child: TextField(
          controller: _controller,
          decoration: InputDecoration(
            hintText: l10n.searchHint,
            prefixIcon: Icon(Icons.search, semanticLabel: l10n.searchHint),
            border: const OutlineInputBorder(),
          ),
          onChanged: (value) =>
              ref.read(searchQueryProvider.notifier).state = value,
        ),
      ),
    );
  }
}

/// What the catalogue shows when nothing matches.
///
/// A bare "no results" leaves a citizen guessing whether the app is broken or
/// their filters are too narrow, so the empty state says which and offers the
/// way out: one button that clears the search and the category together.
class _EmptyResults extends ConsumerWidget {
  const _EmptyResults({required this.hasFilters});

  final bool hasFilters;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: 48, color: theme.colorScheme.outline),
            const SizedBox(height: 12),
            Text(
              l10n.noResults,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (hasFilters) ...[
              const SizedBox(height: 8),
              Text(
                l10n.noResultsHint,
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  ref.read(searchQueryProvider.notifier).state = '';
                  ref.read(selectedCategoryProvider.notifier).state = null;
                },
                child: Text(l10n.clearFilters),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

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

class _ServiceCard extends ConsumerWidget {
  const _ServiceCard({required this.service});

  final GovService service;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final name = service.localizedName(locale);
    final fee = formatFee(service, l10n);
    final time = l10n.daysCount(service.processingDays);
    // A citizen who started this application should be able to see that from
    // the list, not by opening the service and finding out.
    final hasDraft =
        ref
            .watch(draftsProvider)
            .valueOrNull
            ?.any((draft) => draft.serviceId == service.id) ??
        false;

    // The whole card announces itself as one actionable item with the
    // service name, fee and duration, so a screen reader user hears
    // everything in one stop instead of walking the rows.
    Future<void> openService() async {
      // Remembering the visit is what makes the "recently viewed" row useful
      // on the next visit.
      await ref.read(recentServicesStoreProvider).record(service.id);
      ref.invalidate(recentServiceIdsProvider);
      if (!context.mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ServiceDetailScreen(service: service),
        ),
      );
    }

    return Semantics(
      button: true,
      label:
          '$name. ${l10n.feeLabel}: $fee. '
          '${l10n.processingTimeLabel}: $time. '
          '${hasDraft ? '${l10n.draftBadge}. ' : ''}'
          '${l10n.openServiceHint}',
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
                  if (hasDraft) ...[
                    const SizedBox(height: 4),
                    Chip(
                      label: Text(l10n.draftBadge),
                      visualDensity: VisualDensity.compact,
                      avatar: const Icon(Icons.edit_note, size: 18),
                    ),
                  ],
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
