import 'package:flutter/material.dart';
import 'package:khedma/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format/app_date_format.dart';
import '../../catalog/data/providers.dart';
import '../../catalog/domain/gov_service.dart';
import '../data/providers.dart';
import '../domain/service_application.dart';
import 'application_detail_screen.dart';
import 'application_screen.dart';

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
        data: (applications) {
          final drafts = ref.watch(draftsProvider).valueOrNull ?? const [];
          if (applications.isEmpty && drafts.isEmpty) {
            return const _NoApplications();
          }
          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              // A draft is work the citizen already did. It belongs on the
              // screen they open to follow up, not only on the service they
              // started it from.
              if (drafts.isNotEmpty) ...[
                _SectionHeader(label: l10n.draftsLabel),
                for (final draft in drafts)
                  _DraftRow(
                    draft: draft,
                    service: _findService(catalog, draft.serviceId),
                  ),
              ],
              for (final application in applications)
                _ApplicationCard(
                  application: application,
                  service: _findService(catalog, application.serviceId),
                ),
            ],
          );
        },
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

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(label, style: Theme.of(context).textTheme.titleSmall),
    );
  }
}

/// A saved draft, with the one action that makes sense on it.
class _DraftRow extends ConsumerWidget {
  const _DraftRow({required this.draft, this.service});

  final ServiceApplication draft;
  final GovService? service;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final name = service?.localizedName(locale) ?? draft.serviceId;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(draft.fullName),
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FilledButton(
                onPressed: service == null
                    ? null
                    : () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                ApplicationScreen(service: service!),
                          ),
                        );
                        // Submitting clears the draft, so both lists are stale
                        // when the citizen comes back.
                        ref.invalidate(draftsProvider);
                        ref.invalidate(submissionsProvider);
                      },
                child: Text(l10n.continueDraft),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Empty tracking list.
///
/// "Nothing here yet" is a dead end on a screen the citizen reached by tapping
/// a tracking icon: it should say what to do instead, and the way back to the
/// catalogue is the only useful action on it.
class _NoApplications extends StatelessWidget {
  const _NoApplications();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.assignment_outlined,
              size: 48,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.noApplicationsYet,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            FilledButton.tonal(
              onPressed: () => Navigator.of(context).maybePop(),
              child: Text(l10n.browseServices),
            ),
          ],
        ),
      ),
    );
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
        : formatDate(application.submittedAt!, locale.languageCode);
    void open() => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            ApplicationDetailScreen(application: application, service: service),
      ),
    );

    return Semantics(
      button: true,
      label:
          '$name. ${l10n.referenceNumberLabel}: '
          '${application.referenceNumber ?? '-'}. ${l10n.statusUnderReview}',
      onTap: open,
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: InkWell(
          // The card announces itself as one labeled button above; the inner
          // tap target must not add a second, unlabeled node.
          excludeFromSemantics: true,
          onTap: open,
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
        ),
      ),
    );
  }
}
