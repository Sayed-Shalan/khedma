import 'package:flutter/material.dart';
import 'package:khedma/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/presentation/my_applications_screen.dart';
import '../../appointments/presentation/my_appointments_screen.dart';
import '../data/providers.dart';
import '../domain/gov_service.dart';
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
