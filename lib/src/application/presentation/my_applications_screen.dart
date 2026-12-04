import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:khedma/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../catalog/data/providers.dart';
import '../../catalog/domain/gov_service.dart';
import '../data/providers.dart';
import '../domain/service_application.dart';

/// Loads the citizen's submitted applications.
final submissionsProvider = FutureProvider<List<ServiceApplication>>((ref) {
  return ref.watch(applicationRepositoryProvider).listSubmissions();
});

/// Tracking screen: every submitted application with its reference number
/// and where it stands. Citizens follow up with the reference number, so it
/// is the most prominent element on each row.
class MyApplicationsScreen extends ConsumerWidget {
  const MyApplicationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final submissions = ref.watch(submissionsProvider);
    final catalog = ref.watch(catalogProvider).valueOrNull ?? const [];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.myApplicationsTitle)),
      body: submissions.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('$error')),
        data: (applications) => applications.isEmpty
            ? Center(child: Text(l10n.noApplicationsYet))
            : ListView.builder(
                itemCount: applications.length,
                itemBuilder: (context, index) => _ApplicationCard(
                  application: applications[index],
                  service: _findService(catalog, applications[index].serviceId),
                ),
              ),
      ),
    );
  }

  GovService? _findService(List<GovService> catalog, String serviceId) {
    for (final service in catalog) {
      if (service.id == serviceId) return service;
    }
    return null;
  }
}

class _ApplicationCard extends StatelessWidget {
  const _ApplicationCard({required this.application, this.service});

  final ServiceApplication application;
  final GovService? service;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final name = service?.localizedName(locale) ?? application.serviceId;
    final submitted = application.submittedAt == null
        ? null
        : DateFormat.yMMMd(
            locale.languageCode,
          ).format(application.submittedAt!.toLocal());
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              '${l10n.referenceNumberLabel}: '
              '${application.referenceNumber ?? '-'}',
              style: theme.textTheme.bodyLarge?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            if (submitted != null) ...[
              const SizedBox(height: 4),
              Text(
                '${l10n.submittedOnLabel}: $submitted',
                style: theme.textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 8),
            Chip(
              label: Text(l10n.statusUnderReview),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
      ),
    );
  }
}
